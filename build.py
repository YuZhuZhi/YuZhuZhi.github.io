#!/usr/bin/env -S uv run
# /// script
# requires-python = ">=3.10"
# ///

"""
Tufted Blog Template 构建脚本

这是一个跨平台的构建脚本，用于将 Typst (.typ) 文件编译为 HTML 和 PDF，
并复制静态资源到输出目录。

支持增量编译：只重新编译修改后的文件，加快构建速度。

用法:
    uv run build.py build       # 完整构建 (HTML + 演示文稿 + PDF + 资源)
    uv run build.py html        # 仅构建 HTML 文件
    uv run build.py slides      # 仅构建 Touying 幻灯片 (HTML 演示文稿)
    uv run build.py pdf         # 仅构建 PDF 文件
    uv run build.py export-pdf content/Blog/example/index.typ --from-line 20
    uv run build.py assets      # 仅复制静态资源
    uv run build.py clean       # 清理生成的文件
    uv run build.py preview     # 启动本地预览服务器（默认端口 8000）
    uv run build.py preview -p 3000  # 使用自定义端口
    uv run build.py watch       # 本机预览并自动增量构建
    uv run build.py --help      # 显示帮助信息

包含 Touying 包导入的 .typ 文件会被导出为自包含的 HTML 演示文稿（impress.js
幻灯片），而不是普通网页，详见 touying-exporter/README.md。

增量编译选项:
    --force, -f                 # 强制完整重建，忽略增量检查

预览服务器选项:
    --port, -p PORT             # 指定服务器端口号（默认: 8000）

也可以直接使用 Python 运行:
    python build.py build
    python build.py build --force
    python build.py preview -p 3000
"""

import argparse
import base64
import binascii
import hashlib
import html
import io
import keyword
import json
import logging
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import textwrap
import threading
import time
import tokenize
from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from datetime import datetime, timezone
from hashlib import sha256
from html import escape
from html.parser import HTMLParser
from pathlib import Path, PureWindowsPath
from stat import S_ISREG
from typing import Literal, TypedDict
from urllib.parse import quote, urljoin, urlsplit

# Windows 控制台默认可能是 GBK/cp936，打印 ✅/⚠️ 等 emoji 会直接抛
# UnicodeEncodeError，使脚本在编译完成后、复制资源前崩溃，留下过期的 _site 资源。
# 这里只替换无法编码的字符，不改变控制台编码，避免中文显示变成乱码。
try:
    sys.stdout.reconfigure(errors="replace")
    sys.stderr.reconfigure(errors="replace")
except Exception:
    pass

# ============================================================================
# 配置
# ============================================================================

CONTENT_DIR = Path("content")  # 源文件目录
SITE_DIR = Path("_site")  # 输出目录
ASSETS_DIR = Path("assets")  # 静态资源目录
CONFIG_FILE = Path("config.typ")  # 全局配置文件
ARTICLE_PDF_DIR = Path("pdf")
FONT_DIR = Path("fonts")
SLIDE_TEMPLATE_FILE = Path("touying-exporter/template.html.j2")
TAG_CACHE_DIR = Path("target/tufted-tags")
BUILD_CACHE_DIR = Path("target/tufted-build")  # 依赖记录与产物清单
MATHML_MIN_TYPST_VERSION = (0, 15, 0)
PREVIEW_HOST = "127.0.0.1"  # 预览服务器只在本机可访问


@dataclass
class BuildStats:
    """构建统计信息"""

    success: int = 0
    skipped: int = 0
    failed: int = 0

    def format_summary(self) -> str:
        """格式化统计摘要"""
        parts = []
        if self.success > 0:
            parts.append(f"编译: {self.success}")
        if self.skipped > 0:
            parts.append(f"跳过: {self.skipped}")
        if self.failed > 0:
            parts.append(f"失败: {self.failed}")
        return ", ".join(parts) if parts else "无文件需要处理"

    @property
    def has_failures(self) -> bool:
        """是否存在失败"""
        return self.failed > 0


class HTMLMetadataParser(HTMLParser):
    """
    从 HTML 文件中提取元数据的解析器。

    解析以下元数据：
    - lang: 从 <html lang="..."> 属性获取
    - title: 从 <title> 标签获取
    - description: 从 <meta name="description" content="..."> 获取
    - link: 从 <link rel="canonical" href="..."> 获取
    - date: 从 <meta name="date" content="..."> 获取
    """

    def __init__(self):
        super().__init__()
        self.metadata = {"title": ""}
        self._in_title = False

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]):
        attrs_dict = {k: v for k, v in attrs if v}

        match tag:
            case "html":
                self.metadata["lang"] = attrs_dict.get("lang", "")
            case "title":
                self._in_title = True
            case "meta":
                name = attrs_dict.get("name", "")
                if name in {"description", "date", "article-tags", "tag-index"}:
                    self.metadata[name] = attrs_dict.get("content", "")
            case "link":
                if attrs_dict.get("rel") == "canonical":
                    self.metadata["link"] = attrs_dict.get("href", "")

    def handle_endtag(self, tag: str):
        if tag == "title":
            self._in_title = False

    def handle_data(self, data: str):
        if self._in_title:
            self.metadata["title"] += data


def get_typst_version() -> tuple[int, ...] | None:
    """
    获取当前 Typst CLI 的语义化版本号。

    返回:
        tuple[int, int, int] | None: 版本号，获取失败时返回 None
    """
    try:
        result = subprocess.run(
            ["typst", "--version"],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
    except (FileNotFoundError, OSError):
        return None

    if result.returncode != 0:
        return None

    match = re.search(r"typst (\d+)\.(\d+)\.(\d+)", result.stdout)
    if match is None:
        return None

    return tuple(int(component) for component in match.groups())


def warn_if_typst_version_is_outdated() -> None:
    """
    对低于 MathML 支持基线的 Typst 版本输出提示。
    """
    version = get_typst_version()
    if version is None or version >= MATHML_MIN_TYPST_VERSION:
        return

    current = ".".join(str(component) for component in version)
    required = ".".join(str(component) for component in MATHML_MIN_TYPST_VERSION)
    print(
        f"  ⚠️ 检测到 Typst {current}。HTML 导出的原生 MathML 公式支持需要 Typst {required}+，建议升级 Typst 版本。"
    )


# ============================================================================
# 增量编译辅助函数
# ============================================================================


def get_file_mtime(path: Path) -> float:
    """
    获取文件的修改时间戳。

    参数:
        path: 文件路径

    返回:
        float: 修改时间戳，文件不存在返回 0
    """
    try:
        return path.stat().st_mtime
    except (OSError, FileNotFoundError):
        return 0.0


def deps_file(output: Path) -> Path:
    """返回 Typst 为某个产物记录依赖的 JSON 文件路径。"""
    key = sha256(output.as_posix().encode("utf-8")).hexdigest()
    return BUILD_CACHE_DIR / "deps" / (key + ".json")


def deps_args(output: Path) -> list[str]:
    """让 Typst 在编译时写出该产物实际读取的全部文件。"""
    deps_file(output).parent.mkdir(parents=True, exist_ok=True)
    return ["--deps", str(deps_file(output)), "--deps-format", "json"]


def needs_rebuild(
    source: Path, target: Path, extra_deps: list[Path] | None = None
) -> bool:
    """
    判断是否需要重新构建。

    依赖由 Typst 在上一次编译时通过 `--deps` 记录，包含页面实际读取的所有文件：
    导入的模板（包括父目录的 index.typ）、图片、参考文献、语法定义、数据文件等。

    当以下任一条件满足时需要重建：
    1. 目标文件或其依赖记录不存在
    2. 源文件或任何记录的依赖比目标文件新，或已被删除
    3. 任何额外依赖文件比目标文件新

    参数:
        source: 源文件路径
        target: 目标文件路径
        extra_deps: 额外的依赖文件列表（如 build.py 和标签数据）

    返回:
        bool: 是否需要重新构建
    """
    if not target.exists():
        return True

    try:
        inputs = json.loads(deps_file(target).read_text(encoding="utf-8"))["inputs"]
    except (OSError, ValueError, KeyError, TypeError):
        return True

    target_mtime = get_file_mtime(target)
    for dep in [source, *map(Path, inputs)]:
        if not dep.exists() or get_file_mtime(dep) > target_mtime:
            return True

    return any(get_file_mtime(dep) > target_mtime for dep in extra_deps or [])


# ============================================================================
# 辅助函数
# ============================================================================


def find_typ_files() -> list[Path]:
    """
    查找 content/ 目录下所有 .typ 文件，排除路径中包含以下划线开头的目录的文件。

    返回:
        list[Path]: .typ 文件路径列表
    """
    typ_files = []
    for typ_file in CONTENT_DIR.rglob("*.typ"):
        # 检查路径中是否有以下划线开头的目录
        parts = typ_file.relative_to(CONTENT_DIR).parts
        if not any(part.startswith("_") for part in parts):
            typ_files.append(typ_file)
    return typ_files


# 操作系统自动生成的文件：不作为网站资源发布，也不触发自动构建
IGNORED_FILE_NAMES = {".DS_Store", "Thumbs.db", "desktop.ini"}


def is_ignored_file(path: Path) -> bool:
    """判断是否为系统自动生成的文件（含 macOS 的 `._*` 附属文件）。"""
    return path.name in IGNORED_FILE_NAMES or path.name.startswith("._")


def find_content_assets() -> list[Path]:
    """
    查找 content/ 目录下需要原样复制的非 .typ 文件（如图片），
    排除路径中包含以下划线开头的目录或文件。

    返回:
        list[Path]: 资源文件路径列表
    """
    return [
        item
        for item in CONTENT_DIR.rglob("*")
        if item.is_file()
        and item.suffix != ".typ"
        and not is_ignored_file(item)
        and not any(
            part.startswith("_") for part in item.relative_to(CONTENT_DIR).parts
        )
    ]


def get_source_output_path(typ_file: Path) -> Path:
    """返回页面源文件的产物路径：文件名含 PDF 的编译为 PDF，其余为 HTML。"""
    kind = "pdf" if "pdf" in typ_file.stem.lower() else "html"
    return get_file_output_path(typ_file, kind)


def get_file_output_path(typ_file: Path, type: Literal["pdf", "html"]) -> Path:
    """
    获取 .typ 文件的输出路径。

    参数:
        typ_file: .typ 文件路径 (相对于 content/)

    返回:
        Path: 文件输出路径 (在 _site/ 目录下)
    """
    relative_path = typ_file.relative_to(CONTENT_DIR)
    return SITE_DIR / relative_path.with_suffix(f".{type}")


def get_html_route(output: Path) -> str:
    """Return the unescaped site path, keeping .html on standalone pages."""
    relative = output.relative_to(SITE_DIR).as_posix()
    return "/" + (
        relative.removesuffix("index.html") if output.name == "index.html" else relative
    )


# HTML 导出时可忽略的警告：每个页面都会出现的实验特性提示，以及字体缺失
# （网页字体由浏览器按 `fonts` 参数加载，本地是否安装不影响 HTML 输出）
HTML_IGNORED_WARNINGS = (
    "warning: html export is under active development",
    "warning: unknown font family",
)

# 本次构建中已经显示过的诊断信息（消息与位置），避免同一问题在多个页面中重复显示
reported_diagnostics: set[str] = set()


def split_diagnostics(stderr: str) -> list[str]:
    """把 typst 的输出拆分为单条诊断信息，每条以 `error:` 或 `warning:` 开头。"""
    diagnostics: list[str] = []
    for line in stderr.strip().splitlines():
        if line.startswith(("error:", "warning:")) or not diagnostics:
            diagnostics.append(line)
        else:
            diagnostics[-1] += "\n" + line
    return [diagnostic.rstrip() for diagnostic in diagnostics]


def run_typst_command(args: list[str]) -> tuple[bool, list[str]]:
    """
    运行 typst 命令。可在多个线程中同时调用，因此不直接打印输出。

    参数:
        args: typst 命令参数列表

    返回:
        tuple[bool, list[str]]: 命令是否成功执行，以及需要显示的错误和警告
    """
    try:
        result = subprocess.run(
            ["typst"] + args,
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=False,
        )
    except FileNotFoundError:
        return False, [
            (
                "未找到 typst 命令。请确保已安装 Typst 并添加到 PATH 环境变量中。\n"
                "📝 安装说明: https://typst.app/open-source/#download"
            )
        ]
    except (OSError, UnicodeError) as e:
        return False, [f"执行 typst 命令时出错: {e}"]

    diagnostics = split_diagnostics(result.stderr)
    if "--format" in args and args[args.index("--format") + 1] == "html":
        diagnostics = [
            diagnostic
            for diagnostic in diagnostics
            if not diagnostic.startswith(HTML_IGNORED_WARNINGS)
        ]
    return result.returncode == 0, diagnostics


def run_typst_jobs(jobs: list[list[str]]) -> list[bool]:
    """
    并行运行多个 typst 命令，并按提交顺序输出错误和警告。
    已在本次构建中显示过的信息不再重复显示。

    参数:
        jobs: typst 命令参数列表，每项的最后两个参数为源文件和输出路径

    返回:
        list[bool]: 每个命令是否成功执行
    """
    if not jobs:
        return []
    with ThreadPoolExecutor(max_workers=min(8, os.cpu_count() or 1)) as executor:
        results = list(executor.map(run_typst_command, jobs))

    for args, (ok, diagnostics) in zip(jobs, results, strict=True):
        # 按“消息 + 出错位置”去重：父级 index.typ 中的错误会以不同的导入路径
        # 出现在每个子页面中，只需显示一次
        new = []
        for diagnostic in diagnostics:
            key = "\n".join(diagnostic.splitlines()[:2])
            if key not in reported_diagnostics:
                reported_diagnostics.add(key)
                new.append(diagnostic)
        if not ok:
            print(f"  ❌ {args[-2]} 编译失败" + ("" if new else "（错误同上）"))
        elif new:
            print(f"  ⚠️ {args[-2]}")
        for diagnostic in new:
            print(textwrap.indent(diagnostic, "    "))
    return [ok for ok, _ in results]


# ============================================================================
# 构建命令
# ============================================================================


def get_page_path(typ_file: Path) -> str:
    """
    获取 .typ 文件对应的页面路径，作为 typst 的 `page-path` 输入。

    该值决定页面的规范链接（canonical URL），网页与演示文稿必须一致地使用它。

    参数:
        typ_file: .typ 文件路径

    返回:
        str: 站点内的页面路径，如 "Blog/hello"；首页返回空字符串
    """
    try:
        rel_path = typ_file.relative_to(CONTENT_DIR)
    except ValueError:
        return ""

    if rel_path.name == "index.typ":
        # index.typ 使用所在目录名作为路径
        # content/Blog/index.typ -> "Blog"
        # content/index.typ -> "" (Homepage)
        page_path = rel_path.parent.as_posix()
        return "" if page_path == "." else page_path

    # 普通页面使用文件名作为路径
    # content/about.typ -> "about"
    return rel_path.with_suffix("").as_posix()


def get_font_args(ignore_system_fonts: bool = False) -> list[str]:
    """
    构建 typst 的字体参数。

    - `assets/` 一直作为字体目录，与既有构建保持一致；
    - `fonts/` 存放随仓库分发的中文字体（见 fonts/README.md）。CI 上没有任何
      中文字体，若不在构建时提供，TeX/Typst 会把中日韩字形画成空心方框；
    - `ignore_system_fonts=True` 时忽略系统字体，只使用随仓库分发的字体。
      幻灯片导出使用它，使同一份演示文稿在任何机器（本地 Windows 或 CI 的
      Linux）上都得到相同的分页与字形。

    参数:
        ignore_system_fonts: 是否忽略系统字体

    返回:
        list[str]: 要追加到 typst 命令中的字体参数
    """
    args = ["--font-path", str(ASSETS_DIR)]

    if FONT_DIR.exists():
        args += ["--font-path", str(FONT_DIR)]

    if ignore_system_fonts:
        args.append("--ignore-system-fonts")

    return args


# ============================================================================
# 幻灯片（Touying）导出
#
# 上游 touying-exporter 是一个 Python 包：它调用 typst 把演示文稿逐页导出为
# SVG，再用 impress.js 模板打包成单个 HTML 文件。本脚本不引入该依赖，而是
# 直接用命令行 typst 完成同样的事情：
#   1. `typst compile --format svg` 配合 `{p}` 输出模式得到每一页；
#   2. `typst eval`（旧版本回退到 `typst query`）读取 <pdfpc-file> 演讲者备注；
#   3. 用内置的 touying-exporter/template.html.j2 渲染 HTML。
# 好处是只用项目本来就需要的 typst 二进制，不会出现 typst-py 与本机 typst
# 版本不一致的问题。
# ============================================================================

# 源文件中的构建指令：`// build: slides` 强制导出演示文稿，`// build: page`
# 强制按普通网页编译，用于覆盖基于包导入的自动判定。
BUILD_DIRECTIVE_PATTERN = re.compile(r"^[ \t]*//[ \t]*build[ \t]*:[ \t]*(\w+)[ \t]*$", re.MULTILINE)

# 匹配 `#import "@preview/touying:0.6.1": *` 这类包导入；包名含 touying 即视为
# Touying 系主题（例如 modern-sysu-touying）。
TOUYING_IMPORT_PATTERN = re.compile(r"""#import[ \t]+["']@[^"'\s]*touying[^"'\s]*["']""")

# 上游模板中唯一的两处动态内容：幻灯片列表循环。
SLIDE_LOOP_PATTERN = re.compile(
    r"[ \t]*\{%[ \t]*for page_no in page_iter[ \t]*%\}.*?\{%[ \t]*endfor[ \t]*%\}",
    re.DOTALL,
)

# Typst 导出的 SVG 顶层尺寸，改为跟随容器，由 impress.js 负责缩放。
SLIDE_SVG_SIZE_PATTERN = re.compile(r'width="[0-9.]+pt" height="[0-9.]+pt"')

# Typst 把位图以 data URI 内嵌进 SVG（一篇 24 页的演示文稿因此接近 10 MB）。
# 导出时把图片提取成独立文件：HTML 只剩约十分之一，图片可被浏览器并行加载与
# 缓存，页面顶部的 impress.js 也就能在文档尚未下载完时尽快执行。
SLIDE_EMBEDDED_IMAGE_PATTERN = re.compile(
    r'(?P<attr>xlink:href|href)="data:image/(?P<kind>[a-zA-Z0-9.+-]+);base64,(?P<data>[^"]*)"'
)
SLIDE_IMAGE_DIR_NAME = "images"
SLIDE_IMAGE_FILE_PREFIX = "embed-"
SLIDE_IMAGE_EXTENSIONS = {
    "png": "png",
    "jpeg": "jpg",
    "jpg": "jpg",
    "gif": "gif",
    "webp": "webp",
    "bmp": "bmp",
    "tiff": "tiff",
    "svg+xml": "svg",
    "svg": "svg",
    "avif": "avif",
}

# 演示文稿左上角的返回链接样式。impress.js 会用 pointer-events 控制整页的交互，
# 因此这里必须显式打开 pointer-events，否则链接点不动。
DECK_BACK_LINK_CSS = (
    "      /* 返回列表页入口，见 touying-exporter/README.md */\n"
    "      a.deck-back-link {\n"
    "          position: fixed;\n"
    "          left: 12px;\n"
    "          top: 12px;\n"
    "          z-index: 20;\n"
    "          pointer-events: auto;\n"
    "          padding: 6px 12px;\n"
    "          border-radius: 6px;\n"
    "          background: rgba(0, 0, 0, 0.45);\n"
    "          color: rgb(255, 255, 255);\n"
    "          font: 14px/1.4 sans-serif;\n"
    "          text-decoration: none;\n"
    "          opacity: 0.4;\n"
    "          transition: opacity 0.2s;\n"
    "      }\n"
    "      a.deck-back-link:hover { opacity: 1 }\n"
    "      html:fullscreen a.deck-back-link { display: none }\n"
)

# 上游模板里 impress.js 用 `location.hash = ...` 记录当前页，每次翻页都会新增一条
# 历史记录；于是浏览器的「后退」只能退回上一张幻灯片，很难离开演示文稿。
# 改成 `location.replace`，URL 仍然显示当前页，但不再堆积历史记录。
DECK_HASH_ASSIGNMENT = 't.location.hash=e="#/"+n.target.id'
DECK_HASH_REPLACEMENT = 'e="#/"+n.target.id,t.location.replace(e)'

HEADER_LINKS_PATTERN = re.compile(r"header-links\s*:\s*\((.*?)\)\s*,", re.DOTALL)
HEADER_LINK_ENTRY_PATTERN = re.compile(r'"([^"]*)"\s*:\s*"([^"]*)"')


def read_typ_source(typ_file: Path) -> str:
    """
    读取 .typ 源文件内容，读取失败时返回空字符串。
    """
    try:
        return typ_file.read_text(encoding="utf-8")
    except OSError:
        return ""


def strip_raw_blocks(source: str) -> str:
    """
    移除 ```` ``` ```` 围栏代码块的内容（含围栏行本身）。

    幻灯片判定只应看到真实的包导入语句：讲解 Touying 的文章在示例代码里出现
    `#import "@preview/touying:..."` 时，该页面仍然是普通网页。
    """
    kept_lines = []
    in_fence = False
    for line in source.splitlines():
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        if not in_fence:
            kept_lines.append(line)
    return "\n".join(kept_lines)


def get_build_directive(source: str) -> str | None:
    """
    读取源文件中的 `// build: <目标>` 指令，未声明时返回 None。
    """
    match = BUILD_DIRECTIVE_PATTERN.search(strip_raw_blocks(source))
    return None if match is None else match.group(1).lower()


def is_slide_source(typ_file: Path) -> bool:
    """
    判断 .typ 文件是否应导出为 HTML 演示文稿而不是普通网页。

    判定顺序:
        1. `// build: slides` 强制导出，`// build: page` 强制不导出；
        2. 源文件导入了名字含 `touying` 的 Typst 包。

    参数:
        typ_file: .typ 文件路径

    返回:
        bool: 是否应作为幻灯片导出
    """
    source = read_typ_source(typ_file)

    directive = get_build_directive(source)
    if directive == "slides":
        return True
    if directive == "page":
        return False

    return TOUYING_IMPORT_PATTERN.search(strip_raw_blocks(source)) is not None


def get_slide_files() -> list[Path]:
    """
    查找 content/ 下需要导出为 HTML 演示文稿的 .typ 文件。

    与网页构建保持一致：文件名中包含 "pdf" 的文件只编译为 PDF。

    返回:
        list[Path]: 演示文稿源文件路径列表
    """
    return [
        typ_file
        for typ_file in find_typ_files()
        if "pdf" not in typ_file.stem.lower() and is_slide_source(typ_file)
    ]


def get_slide_title(typ_file: Path) -> str:
    """
    由页面路径推出演示文稿的 <title>。

    上游模板把标题硬编码为 "Touying"，这里改用页面名，使其与网站目录结构
    （以及 RSS/Sitemap 中显示的名称）一致：
    `content/Slides/第一讲/index.typ` -> "第一讲"。

    参数:
        typ_file: .typ 文件路径

    返回:
        str: 演示文稿标题
    """
    try:
        rel_path = typ_file.relative_to(CONTENT_DIR)
    except ValueError:
        return typ_file.stem

    if rel_path.name == "index.typ" and rel_path.parent.name not in {"", "."}:
        return rel_path.parent.name
    return rel_path.stem


def resize_svg_page(svg: str) -> tuple[str, int]:
    """
    把 Typst 导出的 SVG 尺寸改为跟随容器，便于 impress.js 缩放。

    参数:
        svg: 单页 SVG 文本

    返回:
        tuple[str, int]: (处理后的 SVG, 成功替换的尺寸属性个数)
    """
    return SLIDE_SVG_SIZE_PATTERN.subn('width="100%" height="100%"', svg)


def read_svg_pages(pages_dir: Path) -> list[str]:
    """
    读取 Typst 以 `{p}` 模式导出的多页 SVG，按页码排序。

    参数:
        pages_dir: 存放 page-{p}.svg 的目录

    返回:
        list[str]: 按页码升序排列的 SVG 文本列表
    """
    page_files: list[tuple[int, Path]] = []
    for page_file in pages_dir.glob("page-*.svg"):
        match = re.fullmatch(r"page-(\d+)\.svg", page_file.name)
        if match is not None:
            page_files.append((int(match.group(1)), page_file))
    page_files.sort(key=lambda item: item[0])

    pages = []
    for page_no, page_file in page_files:
        svg, size_count = resize_svg_page(page_file.read_text(encoding="utf-8"))
        if size_count == 0:
            print(
                f"  ⚠️ 第 {page_no} 页 SVG 未找到 `width=\"…pt\" height=\"…pt\"`，"
                "可能无法自适应缩放。"
            )
        pages.append(svg)
    return pages


def query_slide_notes(typ_file: Path) -> dict[int, str]:
    """
    读取 Touying 演示文稿的演讲者备注。

    Touying 把备注写在 <pdfpc-file> 元数据中，键 `idx` 是 0 起始的物理页码。
    Typst 0.15 起 `typst query` 被标记为废弃，官方推荐 `typst eval`，因此这里
    优先使用 eval，失败时回退到 query 以兼容旧版本 Typst。

    参数:
        typ_file: .typ 文件路径

    返回:
        dict[int, str]: 页码 -> 备注文本；无备注或因故无法读取时返回空字典
    """
    # 必须与幻灯片本身使用相同的字体设置，否则分页可能与导出的页面不一致
    common_args = ["--root", ".", *get_font_args(ignore_system_fonts=True)]
    commands = [
        [
            "eval",
            "query(<pdfpc-file>).map(it => it.value)",
            *common_args,
            "--in",
            str(typ_file),
        ],
        [
            "query",
            *common_args,
            str(typ_file),
            "<pdfpc-file>",
            "--field",
            "value",
        ],
    ]

    for command in commands:
        try:
            result = subprocess.run(
                ["typst"] + command, capture_output=True, text=True, encoding="utf-8"
            )
        except (FileNotFoundError, OSError):
            return {}

        if result.returncode != 0 or not result.stdout.strip():
            continue

        try:
            values = json.loads(result.stdout)
        except json.JSONDecodeError:
            continue

        # 没有 <pdfpc-file> 标签时 query 返回空列表，说明该演示文稿没有备注
        if not isinstance(values, list) or not values:
            return {}

        pdfpc = values[0]
        if not isinstance(pdfpc, dict):
            return {}

        notes = {}
        for page in pdfpc.get("pages", []):
            if not isinstance(page, dict):
                continue
            page_no, note = page.get("idx"), page.get("note")
            if isinstance(page_no, int) and isinstance(note, str):
                notes[page_no] = note
        return notes

    print("  ⚠️ 读取 <pdfpc-file> 演讲者备注失败，本次导出不包含备注。")
    return {}


def extract_embedded_images(pages: list[str], images_dir: Path) -> list[str]:
    """
    把 SVG 中内嵌的 base64 位图提取为独立文件。

    Typst 的 SVG 导出会把位图以 data URI 内嵌，一篇含插图的演示文稿会因此膨胀
    到接近 10 MB，浏览器必须收完整个文档才会执行末尾的 `impress().init()`。
    提取成独立文件后：

    - HTML 体积降到约十分之一，初始化脚本能更早执行；
    - 多页复用的同一张图片只写出一份，并由浏览器缓存与并行加载。

    参数:
        pages: 各页 SVG 文本
        images_dir: 存放提取图片的目录

    返回:
        list[str]: 已经替换为相对路径的各页 SVG 文本
    """
    # 清理上次构建遗留的内嵌图片，避免演示文稿改动后留下孤儿文件
    if images_dir.is_dir():
        for stale in images_dir.glob(f"{SLIDE_IMAGE_FILE_PREFIX}*"):
            if stale.is_file():
                stale.unlink()

    written: dict[str, str] = {}
    result = []

    for page in pages:
        def replace(match: re.Match[str], written: dict[str, str] = written) -> str:
            kind = match.group("kind").lower()
            try:
                data = base64.b64decode(match.group("data"), validate=True)
            except (binascii.Error, ValueError):
                # 不是合法的 base64 就保持原样，交给浏览器处理
                return match.group(0)

            digest = hashlib.sha256(data).hexdigest()
            file_name = written.get(digest)
            if file_name is None:
                extension = SLIDE_IMAGE_EXTENSIONS.get(kind, kind if kind.isalnum() else "bin")
                file_name = f"{SLIDE_IMAGE_FILE_PREFIX}{digest[:16]}.{extension}"
                images_dir.mkdir(parents=True, exist_ok=True)
                (images_dir / file_name).write_bytes(data)
                written[digest] = file_name

            return f'{match.group("attr")}="{SLIDE_IMAGE_DIR_NAME}/{file_name}"'

        result.append(SLIDE_EMBEDDED_IMAGE_PATTERN.sub(replace, page))

    return result


def replace_once(text: str, old: str, new: str) -> str:
    """
    替换文本且要求 old 恰好出现一次。

    内置模板来自上游仓库，结构变化时立刻报错，避免静默产出错误的演示文稿。

    参数:
        text: 原文本
        old: 待替换的子串
        new: 替换后的子串

    返回:
        str: 替换结果
    """
    count = text.count(old)
    if count != 1:
        raise ValueError(f"内置模板结构已变化: 期望 1 处 {old!r}，实际 {count} 处")
    return text.replace(old, new, 1)


def get_site_lang() -> str:
    """
    读取站点语言（config.typ 中的 `lang: "zh"`）。

    演示文稿是网站的一部分，用站点语言声明 `<html lang>` 比上游模板硬编码的
    "en" 更准确。解析失败时回退到 "zh"。

    返回:
        str: 语言代码
    """
    try:
        content = CONFIG_FILE.read_text(encoding="utf-8")
    except OSError:
        return "zh"

    content = re.sub(r"//.*", "", content)
    match = re.search(r'^\s*lang\s*:\s*"([^"]*)"', content, re.MULTILINE)
    return match.group(1) if match is not None else "zh"


def get_header_links() -> dict[str, str]:
    """
    读取 config.typ 中顶部导航的 URL -> 显示名称映射。

    用于给演示文稿的返回链接取与导航栏一致的名称（例如 `/Notes/` -> `札记`）。

    返回:
        dict[str, str]: 页面路径 -> 显示名称
    """
    try:
        content = CONFIG_FILE.read_text(encoding="utf-8")
    except OSError:
        return {}

    content = re.sub(r"//.*", "", content)
    match = HEADER_LINKS_PATTERN.search(content)
    if match is None:
        return {}

    return {url: label for url, label in HEADER_LINK_ENTRY_PATTERN.findall(match.group(1))}


def get_deck_back_link(typ_file: Path) -> tuple[str, str]:
    """
    计算演示文稿「返回」链接的目标与文字。

    目标优先取页面上级目录里真实存在的列表页（`content/<父目录>/index.typ`），
    没有则回退到站点首页；文字取 config.typ 中 header-links 的显示名称。

    参数:
        typ_file: 演示文稿源文件路径

    返回:
        tuple[str, str]: (链接地址, 显示文字)
    """
    header_links = get_header_links()
    parent = Path(get_page_path(typ_file)).parent
    parent_path = parent.as_posix()

    if parent_path not in {"", "."} and (CONTENT_DIR / parent_path / "index.typ").exists():
        url = f"/{parent_path}/"
        return url, header_links.get(url, parent.name)

    return "/", header_links.get("/", "返回首页")


def render_slide_template(
    template: str,
    pages: list[str],
    notes: dict[int, str],
    title: str,
    lang: str,
    back_link: tuple[str, str],
) -> str:
    """
    把内置的 touying-exporter 模板渲染成完整的 HTML 演示文稿。

    上游模板是 Jinja2 模板，但动态内容只有「幻灯片列表」和「演讲者备注」两处，
    这里用等价的字符串替换完成渲染，从而让构建脚本只依赖标准库。

    参数:
        template: 模板原文
        pages: 按页码升序排列的 SVG 文本列表
        notes: 页码 -> 备注文本
        title: 演示文稿标题
        lang: 演示文稿的语言代码
        back_link: (链接地址, 显示文字)，指向进入演示文稿之前的列表页

    返回:
        str: 完整的 HTML 文档
    """
    steps = []
    for page_no, page in enumerate(pages):
        step_lines = [
            '    <div class="step slide">',
            f"      {page.strip()}",
        ]
        if note := notes.get(page_no):
            # 备注按纯文本插入，避免其中的 <、& 被当作标记解析
            step_lines.append(
                '      <div class="notes"><div style="white-space: pre-wrap;">'
                + html.escape(note)
                + "</div></div>"
            )
        step_lines.append("    </div>")
        steps.append("\n".join(step_lines))

    document = SLIDE_LOOP_PATTERN.sub("\n".join(steps), template)
    # {raw} 块只用于保护其后的压缩版 impress.js，替换模板标记后不再需要
    document = document.replace("{% raw %}", "").replace("{% endraw %}", "")
    if "{%" in document:
        raise ValueError("内置模板中仍有未处理的模板标记，请检查 template.html.j2")

    # 上游模板的提示条是「impress.js 初始化之前一直显示」，也就是整个文档下载完
    # 之前都会显示黄色提示条。改成默认隐藏，只有浏览器确实不支持时才显示。
    document = replace_once(
        document,
        "      .impress-supported .fallback-message {\n          display: none;\n      }\n",
        "      .fallback-message {\n"
        "          display: none;\n"
        "      }\n"
        "      .impress-not-supported .fallback-message {\n"
        "          display: block;\n"
        "      }\n",
    )
    # 配合上面的样式：先摘掉标记里的 impress-not-supported（它只服务于无
    # JavaScript 的场景），浏览器确实不支持时紧随其后的 impress.js 会加回来。
    document = replace_once(
        document,
        '<div class="fallback-message">\n'
        "    <p>Your browser <b>doesn't support the features required</b> by impress.js, so you are presented with a simplified version of this presentation.</p>\n"
        "    <p>For the best experience please use the latest <b>Chrome</b>, <b>Safari</b> or <b>Firefox</b> browser.</p>\n"
        "</div>",
        '<div class="fallback-message">\n'
        "    <p>Your browser <b>doesn't support the features required</b> by impress.js, so you are presented with a simplified version of this presentation.</p>\n"
        "    <p>For the best experience please use the latest <b>Chrome</b>, <b>Safari</b> or <b>Firefox</b> browser.</p>\n"
        "</div>\n"
        "<script>\n"
        '    document.body.classList.remove("impress-not-supported");\n'
        "</script>",
    )

    # 模板中的标题与作者是上游示例值，替换为本站信息
    document = replace_once(
        document, "<title>Touying</title>", f"<title>{html.escape(title)}</title>"
    )
    document = replace_once(
        document, '<meta name="description" content="Simple example touying slide show" />', ""
    )
    document = replace_once(document, '<meta name="author" content="OrangeX4" />', "")
    document = replace_once(document, '<html lang="en">', f'<html lang="{html.escape(lang)}">')

    # 返回列表页的链接与「后退键不再退回上一张幻灯片」
    back_url, back_label = back_link
    document = replace_once(
        document,
        "    </style>\n    \n</head>",
        DECK_BACK_LINK_CSS + "    </style>\n    \n</head>",
    )
    document = replace_once(
        document,
        '<body class="impress-not-supported">',
        '<body class="impress-not-supported">\n'
        f'<a class="deck-back-link" href="{html.escape(back_url, quote=True)}">'
        f"{html.escape(back_label)}</a>",
    )
    document = replace_once(document, DECK_HASH_ASSIGNMENT, DECK_HASH_REPLACEMENT)
    return document


def export_slide_deck(typ_file: Path, output_path: Path) -> bool:
    """
    把单个 .typ 文件导出为自包含的 HTML 演示文稿。

    参数:
        typ_file: .typ 文件路径
        output_path: 输出的 .html 文件路径

    返回:
        bool: 是否导出成功
    """
    try:
        template = SLIDE_TEMPLATE_FILE.read_text(encoding="utf-8")
    except OSError as e:
        print(f"  ❌ 无法读取内置幻灯片模板 {SLIDE_TEMPLATE_FILE}: {e}")
        return False

    with tempfile.TemporaryDirectory(prefix="touying-slides-") as temp_dir:
        pages_dir = Path(temp_dir) / "pages"
        pages_dir.mkdir()
        output_path.parent.mkdir(parents=True, exist_ok=True)

        compile_args = [
            "compile",
            "--root",
            ".",
            *get_font_args(ignore_system_fonts=True),
            "--format",
            "svg",
            "--input",
            f"page-path={get_page_path(typ_file)}",
            *deps_args(output_path),
            str(typ_file),
            str(pages_dir / "page-{p}.svg"),
        ]
        if not run_typst_jobs([compile_args])[0]:
            return False

        pages = read_svg_pages(pages_dir)
        if not pages:
            print(f"  ❌ 未导出任何幻灯片页面: {typ_file}")
            return False

        # 图片相对 HTML 引用，因此必须在生成 HTML 之前提取到输出目录
        pages = extract_embedded_images(pages, output_path.parent / SLIDE_IMAGE_DIR_NAME)

        try:
            document = render_slide_template(
                template,
                pages,
                query_slide_notes(typ_file),
                get_slide_title(typ_file),
                get_site_lang(),
                get_deck_back_link(typ_file),
            )
            # 幻灯片不经过网站的 Typst HTML 模板，单独补齐规范链接。
            site_url = re.search(
                r'^\s*website-url\s*:\s*"([^"]+)"',
                CONFIG_FILE.read_text(encoding="utf-8"),
                re.MULTILINE,
            )
            if site_url is not None:
                canonical = site_url.group(1).rstrip("/") + quote(get_html_route(output_path), safe="/")
                document = replace_once(
                    document, "\n</head>",
                    f'\n<link rel="canonical" href="{html.escape(canonical, quote=True)}">\n</head>',
                )
        except ValueError as e:
            print(f"  ❌ 渲染幻灯片失败: {e}")
            return False

        output_path.write_text(document, encoding="utf-8")

    return True


# ============================================================================
# 构建命令
# ============================================================================


def _compile_files(
    files: list[Path],
    force: bool,
    common_deps: list[Path],
    get_output_path_func,
    build_args_func,
    *,
    output_needs_refresh: Callable[[Path], bool] | None = None,
) -> BuildStats:
    """
    通用文件编译函数，减少重复代码。

    参数:
        files: 要编译的文件列表
        force: 是否强制重建
        common_deps: 公共依赖列表
        get_output_path_func: 获取输出路径的函数
        build_args_func: 构建编译参数的函数
        output_needs_refresh: 可选的产物刷新条件，用于检查标签链接等构建数据

    返回:
        BuildStats: 构建统计信息
    """
    stats = BuildStats()
    jobs = []

    for typ_file in files:
        output_path = get_output_path_func(typ_file)

        # 增量编译检查
        if (
            not force
            and not needs_rebuild(typ_file, output_path, common_deps)
            and not (output_needs_refresh and output_needs_refresh(output_path))
        ):
            stats.skipped += 1
            continue

        output_path.parent.mkdir(parents=True, exist_ok=True)

        jobs.append(build_args_func(typ_file, output_path))

    # 页面之间互不依赖，可以并行编译
    for ok in run_typst_jobs(jobs):
        if ok:
            stats.success += 1
        else:
            stats.failed += 1

    return stats


# Treat literal settings as hints. Skip comments, raw examples and string literals.
TAG_INDEX_HINT = re.compile(
    r"(?<!`)(?P<ticks>`+)(?!`)[\s\S]*?(?<!`)(?P=ticks)(?!`)"
    r"|/\*[\s\S]*?\*/|//[^\n]*"
    r'|(?<![\w-])tag-index\s*:\s*"(?P<scope>[^"\\]*)"(?=\s*[,\)])'
    r'|"(?:\\.|[^"\\])*"'
)
TAG_ID = re.compile(r"[\w-]+(?:/[\w-]+)*")


def valid_tag_scope(scope: str) -> bool:
    return (
        scope.startswith("/")
        and scope.endswith("/")
        and not any(part in {".", ".."} for part in scope.split("/"))
        and "\\" not in scope
        and "//" not in scope
        and not PureWindowsPath(scope.strip("/")).drive
    )


def save_tag_data(path: Path, data: object) -> Path:
    encoded = json.dumps(data, ensure_ascii=False, sort_keys=True).encode("utf-8")
    if not path.exists() or path.read_bytes() != encoded:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(encoded)
    return path


def tag_page_data(output: Path, data: object) -> Path:
    key = sha256(output.as_posix().encode("utf-8")).hexdigest()
    return save_tag_data(TAG_CACHE_DIR / "pages" / (key + ".json"), data)


@dataclass
class TaggedPost:
    path: str
    title: str
    date: str
    tags: list[dict[str, str]]

    @property
    def url(self) -> str:
        return quote(self.path, safe="/")


class TagGroup(TypedDict):
    id: str
    name: str
    url: str
    posts: list[dict[str, str]]


def group_tags(posts: list[TaggedPost], scope: str) -> list[TagGroup]:
    """Group each article once per label, reusing the date order for every archive."""
    groups: dict[str, TagGroup] = {}
    for post in posts:
        if not post.path.startswith(scope):
            continue
        entry = {"title": post.title, "date": post.date, "url": post.url}
        for tag in post.tags:
            key, name = tag["key"], tag["name"]
            if key not in groups:
                slug = tag["id"]
                if not TAG_ID.fullmatch(slug):
                    raise ValueError(f"Invalid tag archive ID: {slug}")
                groups[key] = {
                    "id": slug,
                    "name": name,
                    "url": quote(f"{scope}tags/{slug}/", safe="/"),
                    "posts": [],
                }
            group = groups[key]
            group["name"] = min(name, group["name"])
            group["posts"].append(entry)
    return [groups[key] for key in sorted(groups)]


def html_compile_args(
    source: Path, output: Path, scope_file: Path, *inputs: str
) -> list[str]:
    route = get_html_route(output)
    return [
        "compile",
        "--root",
        ".",
        *get_font_args(),
        "--features",
        "html",
        "--format",
        "html",
        "--input",
        f"page-path={quote(route, safe='/')}",
        "--input",
        f"tag-page-path={route}",
        "--input",
        f"tag-scopes=/{scope_file.as_posix()}",
        *[arg for value in inputs for arg in ("--input", value)],
        *deps_args(output),
        str(source),
        str(output),
    ]


def build_html(force: bool = False) -> bool:
    """Compile articles first, then render indexes and archives from their metadata."""
    SITE_DIR.mkdir(parents=True, exist_ok=True)
    outputs = {
        source: get_file_output_path(source, "html")
        for source in find_typ_files()
        if "pdf" not in source.stem.lower() and not is_slide_source(source)
    }
    try:
        known_path = TAG_CACHE_DIR / "indexes.json"
        have_known_indexes = known_path.exists()
        known = (
            json.loads(known_path.read_text(encoding="utf-8"))
            if have_known_indexes
            else {}
        )
        hints = {}
        for source, output in outputs.items():
            candidates = {
                match["scope"]
                for match in TAG_INDEX_HINT.finditer(source.read_text(encoding="utf-8"))
                if match["scope"] and valid_tag_scope(match["scope"])
            }
            hint = known.get(source.as_posix())
            if len(candidates) == 1 and (
                not have_known_indexes
                or get_file_mtime(source) > get_file_mtime(output)
            ):
                hint = candidates.pop()
            if hint and valid_tag_scope(hint):
                hints[source] = hint
        initial_scopes = sorted(set(hints.values()))
        scope_file = save_tag_data(TAG_CACHE_DIR / "scopes.json", initial_scopes)
        # 页面依赖由 Typst 记录，这里只需额外追踪构建脚本本身
        common_deps = [Path(__file__)]
        compiled = set()

        def article_args(source: Path, output: Path) -> list[str]:
            compiled.add(source)
            return html_compile_args(source, output, scope_file)

        scope_mtime = get_file_mtime(scope_file)

        def refresh_article_links(output: Path) -> bool:
            return scope_mtime > get_file_mtime(output) and bool(
                parse_html_metadata(output).get("article-tags")
            )

        print("正在构建 HTML 文件...")
        stats = _compile_files(
            [source for source in outputs if source not in hints],
            force,
            common_deps,
            outputs.__getitem__,
            article_args,
            output_needs_refresh=refresh_article_links,
        )
        print(f"✅ HTML 构建完成。{stats.format_summary()}")
        if stats.has_failures:
            return False
        metadata = {
            source: parse_html_metadata(output)
            for source, output in outputs.items()
            if source not in hints
        }
        return build_tags(
            outputs,
            hints,
            metadata,
            compiled,
            initial_scopes,
            scope_file,
            common_deps,
            force,
        )
    except (OSError, ValueError) as error:
        print(f"❌ 标签构建失败: {error}")
        return False


def build_tags(
    outputs: dict[Path, Path],
    hints: dict[Path, str],
    metadata: dict[Path, dict[str, str]],
    compiled: set[Path],
    initial_scopes: list[str],
    scope_file: Path,
    common_deps: list[Path],
    force: bool,
) -> bool:
    manifest = TAG_CACHE_DIR / "pages.json"
    previous = (
        set(json.loads(manifest.read_text(encoding="utf-8")))
        if manifest.exists()
        else set()
    )
    jobs = []

    def schedule(
        source: Path,
        output: Path,
        deps: list[Path],
        *inputs: str,
        force_page: bool = False,
    ) -> bool:
        if not force_page and not needs_rebuild(source, output, common_deps + deps):
            return False
        output.parent.mkdir(parents=True, exist_ok=True)
        jobs.append(html_compile_args(source, output, scope_file, *inputs))
        return True

    def run_jobs() -> bool:
        results = run_typst_jobs(jobs)
        jobs.clear()
        return all(results)

    def verified_indexes() -> dict[Path, str]:
        indexes = {
            source: scope
            for source, meta in metadata.items()
            if (scope := meta.get("tag-index"))
        }
        if any(not valid_tag_scope(scope) for scope in indexes.values()):
            raise ValueError("tag-index must be a site-root directory, e.g. /Blog/")
        if len(indexes) != len(set(indexes.values())):
            raise ValueError("Each tag-index directory must have only one index page")
        return indexes

    # Confirm hints before publishing archives. Only an incorrect hint or dynamic
    # configuration needs a second iteration.
    rendered = set()
    compiled_count = 0
    for _ in range(3):
        indexes = verified_indexes() | {
            source: scope for source, scope in hints.items() if source not in metadata
        }
        scopes = sorted(set(indexes.values()))
        save_tag_data(scope_file, scopes)
        posts = []
        for source, meta in metadata.items():
            tags = json.loads(meta.get("article-tags") or "[]")
            if tags and source not in indexes:
                posts.append(
                    TaggedPost(
                        get_html_route(outputs[source]),
                        meta.get("title", ""),
                        meta.get("date", ""),
                        tags,
                    )
                )
        posts.sort(key=lambda post: (post.date, post.url), reverse=True)
        groups = {scope: group_tags(posts, scope) for scope in scopes}
        navigation = {
            scope: [
                {
                    "id": group["id"],
                    "name": group["name"],
                    "url": group["url"],
                    "count": len(group["posts"]),
                }
                for group in groups[scope]
            ]
            for scope in scopes
        }
        nav_files = {}
        for source, scope in indexes.items():
            output = outputs[source]
            nav = tag_page_data(output, {"scope": scope, "items": navigation[scope]})
            nav_files[source] = nav
            if schedule(
                source,
                output,
                [nav],
                f"tag-navigation=/{nav.as_posix()}",
                force_page=(source not in rendered and (force or source in compiled)),
            ):
                rendered.add(source)
        compiled_count += len(jobs)
        if not run_jobs():
            return False
        for source in indexes:
            metadata[source] = parse_html_metadata(outputs[source])
        if verified_indexes() == indexes:
            break
    else:
        raise ValueError("Tag index configuration changed during rendering")

    # Apply authoritative scopes to articles affected by a speculative scope.
    if scopes != initial_scopes:
        for source, meta in metadata.items():
            if meta.get("article-tags") and source not in indexes:
                schedule(source, outputs[source], [scope_file], force_page=True)

    protected = set(outputs.values())
    planned = set()
    for source, scope in indexes.items():
        nav = nav_files[source]
        index_url = quote(get_html_route(outputs[source]), safe="/")
        for group in groups[scope]:
            destination = (
                SITE_DIR / scope.strip("/") / "tags" / group["id"] / "index.html"
            )
            relative = destination.relative_to(SITE_DIR)
            static = CONTENT_DIR / relative
            static_asset = (
                relative.parts[0] == "assets"
                and (ASSETS_DIR.joinpath(*relative.parts[1:])).is_file()
            )
            if (
                destination in protected
                or static.is_file()
                or static_asset
                or destination.as_posix() in planned
                or (destination.exists() and destination.as_posix() not in previous)
            ):
                raise ValueError(
                    f"Tag archive would overwrite an existing page: {destination}"
                )
            planned.add(destination.as_posix())
            state = tag_page_data(
                destination, {"scope": scope, "group": group, "index-url": index_url}
            )
            schedule(
                source,
                destination,
                [nav, state],
                f"tag-navigation=/{nav.as_posix()}",
                f"tag-archive=/{state.as_posix()}",
                force_page=force,
            )
    if jobs:
        save_tag_data(manifest, sorted(previous | planned))
        compiled_count += len(jobs)
        if not run_jobs():
            return False
    removed = 0
    for old in sorted(previous - planned):
        path = Path(old)
        if (
            path in protected
            or not path.is_relative_to(SITE_DIR)
            or ".." in path.parts
            or path == SITE_DIR
        ):
            continue
        relative = path.relative_to(SITE_DIR)
        if (CONTENT_DIR / relative).is_file() or (
            relative.parts[0] == "assets"
            and ASSETS_DIR.joinpath(*relative.parts[1:]).is_file()
        ):
            continue
        if path.exists():
            path.unlink()
            removed += 1
        parent = path.parent
        while parent != SITE_DIR and parent.exists() and not any(parent.iterdir()):
            parent.rmdir()
            parent = parent.parent
    save_tag_data(manifest, sorted(planned))
    save_tag_data(
        TAG_CACHE_DIR / "indexes.json",
        {source.as_posix(): scope for source, scope in indexes.items()},
    )
    if compiled_count or removed:
        print(
            f"✅ 标签聚合完成: {len(indexes)} 个索引，{len(planned)} 个标签页，"
            f"编译: {compiled_count}，清理: {removed}"
        )
    return True


def build_pdf(force: bool = False) -> bool:
    """
    编译文件名包含 "PDF" 的 .typ 文件为 PDF。

    参数:
        force: 是否强制重建所有文件
    """
    SITE_DIR.mkdir(parents=True, exist_ok=True)

    typ_files = find_typ_files()
    pdf_files = [f for f in typ_files if "pdf" in f.stem.lower()]

    if not pdf_files:
        return True

    print("正在构建 PDF 文件...")

    def build_pdf_args(typ_file: Path, output_path: Path) -> list[str]:
        """构建 PDF 编译参数"""
        return [
            "compile",
            "--root",
            ".",
            *get_font_args(),
            *deps_args(output_path),
            str(typ_file),
            str(output_path),
        ]

    stats = _compile_files(
        pdf_files,
        force,
        [Path(__file__)],
        lambda typ_file: get_file_output_path(typ_file, "pdf"),
        build_pdf_args,
    )

    print(f"✅ PDF 构建完成。{stats.format_summary()}")
    return not stats.has_failures


_PDF_SETUP_RE = re.compile(r"^#(?:import|let|set|show)\b")
_SITE_SHOW_RE = re.compile(
    r"^#show:\s*(?:template|home-template|butterfly-template)(?:\.with\b|\s|$)"
)
_SITE_IMPORT_RE = re.compile(r'^#import\s+"([^"]+)"\s*:\s*(.+)$')
_HTML_RULE_RE = re.compile(r"^(\s*)#html\.hr\(\)(\s*)$")
_HTML_BREAK_RE = re.compile(r"^\s*#html\.br\(\)\s*$")
_HTML_ELEMENT_RE = re.compile(r"(?<![\w.])(#?)html\.elem\(")
_TYPST_LABEL_RE = re.compile(r"<([^<>\s]+)>")
_LABELED_HEADING_RE = re.compile(r"^\s*=+\s+(.+?)\s+<([^<>\s]+)>\s*$", re.MULTILINE)


def _typst_statement_end(lines: list[str], start: int) -> int:
    """Find the end of a top-level Typst setup statement, including multiline calls."""
    depth = 0
    quote = False
    escaped = False
    for index in range(start, len(lines)):
        line = lines[index]
        position = 0
        while position < len(line):
            char = line[position]
            if quote:
                if escaped:
                    escaped = False
                elif char == "\\":
                    escaped = True
                elif char == '"':
                    quote = False
            elif line[position : position + 2] == "//":
                break
            elif char == '"':
                quote = True
            elif char in "([{":
                depth += 1
            elif char in ")]}":
                depth -= 1
            position += 1
        if depth <= 0 and not quote:
            return index + 1
    raise ValueError(f"第 {start + 1} 行开始的 Typst 设置语句没有闭合")


def _pdf_setup_statement(statement: str, source: Path) -> str:
    """Remove the website template and replace imports of its HTML entry point."""
    if _SITE_SHOW_RE.match(statement):
        return ""

    match = _SITE_IMPORT_RE.match(statement.strip())
    if match is None:
        return statement

    imported_path, names_text = match.groups()
    root = Path(__file__).parent.resolve()
    if imported_path.startswith("/"):
        imported = (root / imported_path.lstrip("/")).resolve()
    else:
        imported = (source.parent / imported_path).resolve()
    site_index = (
        imported.name == "index.typ"
        and imported != source
        and imported.is_relative_to(root / CONTENT_DIR)
        and source.is_relative_to(imported.parent)
    )
    if not site_index and imported != (root / "config.typ").resolve():
        return statement

    names = {name.strip() for name in names_text.split(",")}
    supported = {"template", "home-template", "butterfly-template", "tufted", "overline", "underline"}
    unknown = names - supported
    if unknown:
        raise ValueError(f"站点入口导入了尚未支持的名称：{', '.join(sorted(unknown))}")

    replacement = []
    if "tufted" in names:
        replacement.append('#import "/tufted-lib/tufted.typ" as tufted\n')
    for name in ("overline", "underline"):
        if name in names:
            replacement.append(f"#let {name} = math.{name}\n")
    return "".join(replacement)


def _pdf_body_html_elements(body: str) -> str:
    """Retain the contents of HTML-only wrappers such as image grids."""
    while match := _HTML_ELEMENT_RE.search(body):
        depth = 1
        quoted = False
        escaped = False
        position = match.end()
        while position < len(body) and depth:
            char = body[position]
            if quoted:
                if escaped:
                    escaped = False
                elif char == "\\":
                    escaped = True
                elif char == '"':
                    quoted = False
            elif char == '"':
                quoted = True
            elif char == "(":
                depth += 1
            elif char == ")":
                depth -= 1
            position += 1
        if depth or body[position:].lstrip()[:1] != "[":
            raise ValueError("PDF 暂不支持不带正文内容块的 html.elem 调用")
        body = body[:match.start()] + match.group(1) + body[position:]
    return body


def _replace_refs_to_omitted_labels(omitted: str, body: str) -> str:
    """Show the label name when its target was cut from a partial PDF."""
    omitted_labels = set(_TYPST_LABEL_RE.findall(omitted))
    included_labels = set(_TYPST_LABEL_RE.findall(body))
    heading_text = {label: title for title, label in _LABELED_HEADING_RE.findall(omitted)}
    for label in sorted(omitted_labels - included_labels, key=len, reverse=True):
        reference = re.compile(r"(?<!@)@" + re.escape(label) + r"(?![\w-])")
        body = reference.sub(lambda _: heading_text.get(label, label), body)
    return body


def prepare_article_pdf_source(source: Path, from_line: int) -> str:
    """Keep setup definitions before from_line and retain the body from that line."""
    lines = source.read_text(encoding="utf-8-sig").splitlines(keepends=True)
    if not 1 <= from_line <= len(lines):
        raise ValueError(f"起始行必须在 1 到 {len(lines)} 之间")

    setup = []
    index = 0
    while index < from_line - 1:
        if _PDF_SETUP_RE.match(lines[index]):
            end = _typst_statement_end(lines, index)
            if end > from_line - 1:
                raise ValueError("起始行位于多行设置语句内部，请选择完整正文的起始行")
            setup.append(_pdf_setup_statement("".join(lines[index:end]), source))
            index = end
        else:
            index += 1

    body = []
    index = from_line - 1
    while index < len(lines):
        if _PDF_SETUP_RE.match(lines[index]):
            end = _typst_statement_end(lines, index)
            body.append(_pdf_setup_statement("".join(lines[index:end]), source))
            index = end
        else:
            line = lines[index]
            rule = _HTML_RULE_RE.match(line)
            if rule:
                body.append(f'{rule.group(1)}#line(length: 100%, stroke: rgb("#d6cfc4")){rule.group(2)}')
            elif _HTML_BREAK_RE.match(line):
                body.append("\n")
            else:
                body.append(line)
            index += 1

    pdf_body = _pdf_body_html_elements("".join(body))
    if from_line > 1:
        pdf_body = _replace_refs_to_omitted_labels("".join(lines[:from_line - 1]), pdf_body)

    return (
        '#import "/tufted-lib/pdf.typ": pdf-article\n'
        + "".join(setup)
        + "\n#show: pdf-article\n\n"
        + pdf_body
    )


def export_article_pdf(file_name: str, from_line: int = 1, output_name: str | None = None) -> bool:
    """Compile one website article as an A4 PDF without site chrome."""
    root = Path(__file__).parent.resolve()
    source = Path(file_name).resolve()
    if not source.is_relative_to(root / CONTENT_DIR) or not source.is_file() or source.suffix.lower() != ".typ":
        print("  ❌ 请指定项目内现有的 .typ 文件")
        return False

    try:
        prepared = prepare_article_pdf_source(source, from_line)
    except (OSError, ValueError) as error:
        print(f"  ❌ 无法准备 PDF 正文：{error}")
        return False

    if output_name is None:
        relative = source.relative_to(root / CONTENT_DIR)
        stem = source.stem if from_line == 1 else f"{source.stem}-from-line-{from_line}"
        output = (root / ARTICLE_PDF_DIR / relative.parent / f"{stem}.pdf").resolve()
    else:
        output = Path(output_name).resolve()
    if output.suffix.lower() != ".pdf" or output == source:
        print("  ❌ 输出路径必须是不同于源文件的 .pdf 文件")
        return False

    output.parent.mkdir(parents=True, exist_ok=True)
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w", encoding="utf-8", suffix=".typ", prefix=".article-pdf-",
            dir=source.parent, delete=False,
        ) as handle:
            handle.write(prepared)
            temporary = Path(handle.name)
        compiled = run_typst_jobs([[
            "compile", "--root", str(root), *get_font_args(),
            str(temporary), str(output),
        ]])[0]
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)

    if compiled:
        print(f"✅ PDF 已导出：{output}")
    return compiled


def build_slides(force: bool = False) -> bool:
    """
    把 content/ 下使用 Touying 的 .typ 文件导出为 HTML 演示文稿。

    输出路径与普通网页一致（`content/Slides/第一讲/index.typ` ->
    `_site/Slides/第一讲/index.html`），因此演示文稿会进入 Sitemap，也可以
    被其他页面直接链接。

    参数:
        force: 是否强制重建所有文件
    """
    slide_files = get_slide_files()

    if not slide_files:
        return True

    SITE_DIR.mkdir(parents=True, exist_ok=True)
    print("正在构建 Touying 演示文稿...")

    # 公共依赖（config.typ 等）；内置模板与字体更新后所有演示文稿也需要重新生成
    extra_deps = [CONFIG_FILE, Path(__file__)]
    if SLIDE_TEMPLATE_FILE.exists():
        extra_deps = extra_deps + [SLIDE_TEMPLATE_FILE]
    if FONT_DIR.exists():
        extra_deps = extra_deps + [fontfile for fontfile in FONT_DIR.rglob("*") if fontfile.is_file()]

    stats = BuildStats()
    for source in slide_files:
        output = get_file_output_path(source, "html")
        if not force and not needs_rebuild(source, output, extra_deps):
            stats.skipped += 1
        elif export_slide_deck(source, output):
            stats.success += 1
        else:
            stats.failed += 1
            deps_file(output).unlink(missing_ok=True)

    print(f"✅ 演示文稿构建完成。{stats.format_summary()}")
    return not stats.has_failures


def copy_assets(force: bool = False) -> bool:
    """
    同步静态资源到 _site/assets/。

    只复制新增或修改过的文件，并删除 assets/ 中已不存在的文件。
    不再整个删除后重新复制，避免预览刷新时短暂缺失 CSS 和脚本。

    参数:
        force: 是否强制复制所有文件
    """
    if not ASSETS_DIR.exists():
        print(f"  ⚠ 静态资源目录 {ASSETS_DIR} 不存在。")
        return True

    target_dir = SITE_DIR / "assets"
    try:
        expected = set()
        for item in ASSETS_DIR.rglob("*"):
            if not item.is_file() or is_ignored_file(item):
                continue
            target = target_dir / item.relative_to(ASSETS_DIR)
            expected.add(target)
            if (
                force
                or not target.exists()
                or get_file_mtime(item) != get_file_mtime(target)
                or item.stat().st_size != target.stat().st_size
            ):
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(item, target)

        # 删除已从 assets/ 移除的文件，保留由 content/assets/ 复制来的内容资源
        if target_dir.exists():
            for path in sorted(target_dir.rglob("*"), reverse=True):
                if path.is_dir():
                    if not any(path.iterdir()):
                        path.rmdir()
                elif (
                    path not in expected
                    and not (CONTENT_DIR / path.relative_to(SITE_DIR)).is_file()
                ):
                    path.unlink()
        return True
    except OSError as e:
        print(f"  ❌ 复制静态资源失败: {e}")
        return False


def highlight_python(source: str) -> str:
    """Highlight Python with the standard tokenizer while preserving all whitespace."""
    lines = source.splitlines(keepends=True)
    offsets = [0]
    for line in lines:
        offsets.append(offsets[-1] + len(line))

    def position_offset(position: tuple[int, int]) -> int:
        row, column = position
        return offsets[min(row - 1, len(lines))] + column

    fragments = []
    cursor = 0
    definition = False
    try:
        tokens = tokenize.generate_tokens(io.StringIO(source).readline)
        for token in tokens:
            start = position_offset(token.start)
            end = position_offset(token.end)
            if start < cursor or end > len(source):
                continue
            fragments.append(html.escape(source[cursor:start]))
            kind = None
            if token.type == tokenize.COMMENT:
                kind = "comment"
            elif token.type == tokenize.STRING:
                kind = "string"
            elif token.type == tokenize.NUMBER:
                kind = "number"
            elif token.type == tokenize.NAME:
                if definition:
                    kind = "function" if definition == "def" else "class"
                    definition = False
                elif keyword.iskeyword(token.string):
                    kind = "keyword"
                    if token.string in {"def", "class"}:
                        definition = token.string
                elif token.string in {"self", "cls"}:
                    kind = "variable"
            elif token.type == tokenize.OP and token.string == "@":
                kind = "keyword"
            value = html.escape(source[start:end])
            fragments.append(f'<span class="tok-{kind}">{value}</span>' if kind else value)
            cursor = end
    except (tokenize.TokenError, IndentationError):
        pass
    fragments.append(html.escape(source[cursor:]))
    return "".join(fragments)


def render_python_viewer(source_file: Path, output_dir: Path) -> None:
    """Publish a code viewer at the original .py URL and keep a raw download."""
    with tokenize.open(source_file) as stream:
        source = stream.read()
    name = source_file.name
    safe_name = html.escape(name, quote=True)
    relative = source_file.relative_to(CONTENT_DIR)
    page_dir = source_file.parent
    while page_dir != CONTENT_DIR and not (page_dir / "index.typ").exists():
        page_dir = page_dir.parent
    parent_url = "/" + "/".join(page_dir.relative_to(CONTENT_DIR).parts) + "/"
    line_count = source.count("\n") + 1
    numbers = "".join(f"<span>{number}</span>" for number in range(1, line_count + 1))
    markup = f'''<!doctype html>
<html lang="zh-CN" data-theme="dark">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="color-scheme" content="dark">
  <title>{safe_name} — 代码预览</title>
  <link rel="stylesheet" href="/assets/code-file.css">
</head>
<body>
  <header class="titlebar">
    <a class="back" href="{html.escape(parent_url, quote=True)}" aria-label="返回所在目录">←</a>
    <span class="title">{safe_name}</span>
    <div class="actions">
      <button id="copy" type="button">复制代码</button>
      <a href="raw/{safe_name}" download="{safe_name}">下载源文件</a>
    </div>
  </header>
  <main>
    <div class="tab" aria-current="page"><span class="python-icon">Py</span>{safe_name}</div>
    <div class="breadcrumbs">{html.escape(str(relative).replace(os.sep, " / "))}</div>
    <div class="editor" aria-label="{safe_name} 代码，共 {line_count} 行">
      <div class="line-numbers" aria-hidden="true">{numbers}</div>
      <pre><code id="source">{highlight_python(source)}</code></pre>
    </div>
  </main>
  <footer>Python · UTF-8 · {line_count} 行</footer>
  <script src="/assets/code-file.js" defer></script>
</body>
</html>
'''
    output_dir.mkdir(parents=True, exist_ok=True)
    (output_dir / "index.html").write_text(markup, encoding="utf-8")
    raw_dir = output_dir / "raw"
    raw_dir.mkdir(exist_ok=True)
    shutil.copy2(source_file, raw_dir / name)


def copy_content_assets(force: bool = False) -> bool:
    """
    复制 content 目录下的非 .typ 文件（如图片）到输出目录。
    支持增量复制：只复制修改过的文件。

    参数:
        force: 是否强制复制所有文件
    """
    SITE_DIR.mkdir(parents=True, exist_ok=True)

    if not CONTENT_DIR.exists():
        print(f"  ⚠ 内容目录 {CONTENT_DIR} 不存在，跳过。")
        return True

    try:
        copy_count = 0
        skip_count = 0

        for item in find_content_assets():
            target_path = SITE_DIR / item.relative_to(CONTENT_DIR)

            if item.suffix.lower() == ".py":
                viewer_path = target_path / "index.html"
                if target_path.is_file():
                    target_path.unlink()  # Previous builds copied Python as plain text.
                if (
                    not force
                    and viewer_path.exists()
                    and (target_path / "raw" / item.name).is_file()
                    and get_file_mtime(item) <= get_file_mtime(viewer_path)
                    and get_file_mtime(Path(__file__)) <= get_file_mtime(viewer_path)
                ):
                    skip_count += 1
                    continue
                render_python_viewer(item, target_path)
                copy_count += 1
                continue

            # 增量复制检查
            if (
                not force
                and target_path.exists()
                and get_file_mtime(item) <= get_file_mtime(target_path)
            ):
                skip_count += 1
                continue

            # 创建目标目录
            target_path.parent.mkdir(parents=True, exist_ok=True)

            # 复制文件
            shutil.copy2(item, target_path)
            copy_count += 1

        return True
    except OSError as e:
        print(f"  ❌ 复制内容资源文件失败: {e}")
        return False


def clean() -> bool:
    """
    清理网站产物和标签构建缓存。
    """
    print("正在清理生成的文件...")

    try:
        if SITE_DIR.exists():
            for item in SITE_DIR.iterdir():
                if item.is_dir():
                    shutil.rmtree(item)
                else:
                    item.unlink()
            print(f"  ✅ 已清理 {SITE_DIR}/ 目录。")
        else:
            print(f"  输出目录 {SITE_DIR} 不存在。")

        for cache_dir in (TAG_CACHE_DIR, BUILD_CACHE_DIR):
            if cache_dir.exists():
                shutil.rmtree(cache_dir)
                print(f"  ✅ 已清理 {cache_dir}/ 目录。")
        return True
    except OSError as e:
        print(f"  ❌ 清理失败: {e}")
        return False


def preview(port: int = 8000, open_browser_flag: bool = True) -> bool:
    """
    启动本地预览服务器。

    首先尝试使用 uvx livereload（支持实时刷新），
    如果失败则回退到 Python 内置的 http.server。

    参数:
        port: 服务器端口号，默认为 8000
        open_browser_flag: 是否自动打开浏览器，默认为 True
    """
    import webbrowser

    if not SITE_DIR.exists():
        print(f"  ⚠ 输出目录 {SITE_DIR} 不存在，请先运行 build 命令。")
        return False

    print("正在启动本地预览服务器（按 Ctrl+C 停止）...")
    print()

    if open_browser_flag:

        def open_browser():
            time.sleep(1.5)  # 等待服务器启动
            url = f"http://localhost:{port}"
            print(f"  🚀 正在打开浏览器: {url}")
            webbrowser.open(url)

        # 在后台线程中打开浏览器
        threading.Thread(target=open_browser, daemon=True).start()

    # 首先尝试 uvx livereload
    try:
        result = subprocess.run(
            [
                "uvx",
                "livereload",
                str(SITE_DIR),
                "--host",
                PREVIEW_HOST,
                "-p",
                str(port),
            ],
            check=False,
        )
        if result.returncode in (0, -signal.SIGINT, 128 + signal.SIGINT):
            return True
        print("  livereload 已退出，尝试 Python http.server...")
    except FileNotFoundError:
        print("  未找到 uv，尝试 Python http.server...")
    except KeyboardInterrupt:
        print("\n服务器已停止。")
        return True

    # 回退到 Python http.server
    try:
        print("使用 Python 内置 http.server...")
        result = subprocess.run(
            [
                sys.executable,
                "-m",
                "http.server",
                str(port),
                "--bind",
                PREVIEW_HOST,
                "--directory",
                str(SITE_DIR),
            ],
            check=False,
        )
        return result.returncode == 0
    except KeyboardInterrupt:
        print("\n服务器已停止。")
        return True
    except OSError as e:
        print(f"  ❌ 启动服务器失败: {e}")
        return False


def parse_html_metadata(html_path: Path) -> dict[str, str]:
    """
    解析 HTML 文件并返回元数据解析器实例。

    参数:
        html_path (Path): HTML 文件路径

    返回:
        HTMLMetadataParser: 包含解析结果的解析器实例
    """
    parser = HTMLMetadataParser()
    parser.feed(html_path.read_text(encoding="utf-8"))
    return parser.metadata


def get_site_url() -> str | None:
    """
    从生成的首页 HTML 文件中解析站点 URL。

    功能:
        从 _site/index.html 的 <link rel="canonical" href="..."> 提取 site-url。

    返回:
        str: 站点的根 URL（如 "https://example.com"），末尾不带斜杠。
            如果未配置或解析失败则返回 None。
    """
    index_html = SITE_DIR / "index.html"
    parser = parse_html_metadata(index_html)

    if parser.get("link"):
        return parser["link"].rstrip("/")

    return None


def get_feed_dirs() -> set[str]:
    """
    从 config.typ 配置文件中解析 RSS Feed 订阅源的配置信息。

    功能:
        解析 config.typ 中的 feed 配置块，提取目录列表。

    返回:
        set[str]: 要包含的文章目录列表，默认为空集合
    """
    if not CONFIG_FILE.exists():
        return set()

    try:
        content = CONFIG_FILE.read_text(encoding="utf-8")

        # 移除注释
        content = re.sub(r"//.*", "", content)
        content = re.sub(r"/\*[\s\S]*?\*/", "", content)

        match = re.search(r"feed-dir\s*:\s*\((.*?)\)", content, re.DOTALL)
        if match:
            return {
                c.strip("/")
                for c in re.findall(r'"([^"]*)"', match.group(1))
                if c and c.strip("/")
            }
    except (OSError, UnicodeError) as e:
        print(f"⚠️ 解析 feed-dir 失败: {e}")

    return set()


def extract_post_metadata(index_html: Path) -> tuple[str, str, str, datetime | None]:
    """
    从生成的 HTML 文件中提取文章的元数据信息。

    功能:
        提取文章元数据：
        1. 标题 (title): 从 <title> 标签提取
        2. 描述 (description): 从 <meta name="description"> 提取
        3. 链接 (link): 从 <link rel="canonical" href="..."> 提取
        4. 日期 (date): 依次尝试从以下来源获取：
            - HTML 中的 <meta name="date" content="...">
            - 文件夹名中的 YYYY-MM-DD 格式日期

    参数:
        index_html (Path): 文章的 index.html 文件路径

    返回:
        tuple[str, str, str, datetime | None]: 包含四个元素的元组：
            - str: 文章标题
            - str: 文章描述（可能为空字符串）
            - str: 文章链接（完整 URL）
            - datetime | None: 文章日期（带 UTC 时区），无法获取时为 None
    """
    parser = parse_html_metadata(index_html)

    title = parser["title"].strip()
    description = parser.get("description", "").strip()
    link = parser.get("link", "")
    date_obj = None

    # 尝试从 <meta name="date"> 解析日期
    if parser.get("date"):
        try:
            date_obj = datetime.strptime(parser["date"].split("T")[0], "%Y-%m-%d")
            date_obj = date_obj.replace(tzinfo=timezone.utc)
        except ValueError as e:
            print(f"⚠️ 文章 {index_html} 的日期无效，将尝试目录名日期: {e}")

    # 如果没找到日期，尝试从文件夹名提取 (YYYY-MM-DD)
    if not date_obj:
        date_match = re.search(r"(\d{4}-\d{2}-\d{2})", index_html.parent.name)
        if date_match:
            try:
                date_obj = datetime.strptime(date_match.group(1), "%Y-%m-%d")
                date_obj = date_obj.replace(tzinfo=timezone.utc)
            except ValueError:
                pass

    return title, description, link, date_obj


@dataclass
class FeedHTMLNode:
    tag: str
    attrs: list[tuple[str, str | None]] = field(default_factory=list)
    children: list["FeedHTMLNode | str"] = field(default_factory=list)


class FeedHTMLParser(HTMLParser):
    """Parse compiler-generated, explicitly closed HTML without browser execution."""

    VOID_TAGS = frozenset(
        {
            "area",
            "base",
            "br",
            "col",
            "embed",
            "hr",
            "img",
            "input",
            "link",
            "meta",
            "param",
            "source",
            "track",
            "wbr",
        }
    )
    OMIT_TAGS = frozenset({"script", "button", "iframe", "object", "embed"})
    OMIT_ATTRS = frozenset(
        {"hidden", "inert", "loading", "decoding", "srcset", "sizes"}
    )
    TEXT_STYLES = frozenset({"color", "font-weight", "font-style", "text-decoration"})

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = FeedHTMLNode("")
        self.stack = [self.root]
        self.article_section = None

    def handle_starttag(self, tag, attrs):
        # Preserve SVG's case-sensitive element and attribute names.
        source = self.get_starttag_text() or ""
        match = re.match(r"<([^\s/>]+)", source)
        original_tag = match.group(1) if match else tag
        names = re.findall(r"([^\s=/>]+)\s*=", source)
        spelling = {name.lower(): name for name in names}
        node = FeedHTMLNode(
            original_tag, [(spelling.get(name, name), value) for name, value in attrs]
        )
        self.stack[-1].children.append(node)
        if tag == "section" and self.stack[-1].tag == "article":
            self.article_section = self.article_section or node
        if tag not in self.VOID_TAGS:
            self.stack.append(node)

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in self.VOID_TAGS:
            self.handle_endtag(tag)

    def handle_endtag(self, tag):
        for index in range(len(self.stack) - 1, 0, -1):
            if self.stack[index].tag.lower() == tag:
                del self.stack[index:]
                break

    def handle_data(self, data):
        self.stack[-1].children.append(data)


def extract_post_content(index_html: Path, article_url: str) -> str:
    """Extract article HTML for readers without site CSS/JS; append margin notes.

    Input is trusted Typst output, not arbitrary untrusted HTML. MathML and SVG
    remain inline: rendering support depends on the reader. Fragment links point
    back to the original article, avoiding ID collisions between feed entries.
    """
    parser = FeedHTMLParser()
    parser.feed(index_html.read_text(encoding="utf-8"))
    notes = []
    manual_note_number = 0

    def standalone_manual_note(node):
        if not isinstance(node, FeedHTMLNode) or node.tag != "p":
            return None
        note = None
        for child in node.children:
            if isinstance(child, str) and not child.strip():
                continue
            if not isinstance(child, FeedHTMLNode):
                return None
            classes = dict(child.attrs).get("class", "").split()
            if "sidenote-anchor" in classes:
                continue
            if "sidenote-manual" in classes and note is None:
                note = child
                continue
            return None
        return note

    def render(node, in_note=False, in_svg=False):
        nonlocal manual_note_number
        if isinstance(node, str):
            return escape(node, quote=False)
        if note := standalone_manual_note(node):
            return (
                "<blockquote>"
                + "".join(render(child, True) for child in note.children)
                + "</blockquote>"
            )
        in_svg = in_svg or node.tag == "svg"
        attrs = dict(node.attrs)
        classes = attrs.get("class", "").split()
        if (
            node.tag in parser.OMIT_TAGS
            or (node.tag == "style" and not in_svg)
            or ("sidenote-anchor" in classes)
        ):
            return ""
        if (
            "marginnote" in classes
            and "sidenote-caption" not in classes
            and not in_note
        ):
            is_footnote = "sidenote-footnote" in classes
            if is_footnote:
                notes.append(f"<div>{render(node, True)}</div>")
                # Its existing numbered reference is already in the paragraph.
                return ""
            manual_note_number += 1
            number = manual_note_number
            notes.append(
                f'<div id="rss-note-{number}"><strong>[*{number}]</strong> '
                f"{render(node, True)}</div>"
            )
            return f'<sup><a href="#rss-note-{number}">[*{number}]</a></sup>'
        tag = "figcaption" if "sidenote-caption" in classes else node.tag
        output_attrs = []
        for name, value in node.attrs:
            if (
                name.lower().startswith("on")
                or (name == "class" and not in_svg)
                or name in parser.OMIT_ATTRS
            ):
                continue
            if name == "style" and not in_svg:
                # Preserve text emphasis and syntax colors, not website positioning.
                # Feed readers lack the site CSS, so Typst text colors become plain colors.
                declarations = []
                for declaration in (value or "").split(";"):
                    prop, _, prop_value = declaration.partition(":")
                    prop = prop.strip().lower()
                    if prop == "--typst-color":
                        prop = "color"
                    if prop in parser.TEXT_STYLES:
                        declarations.append(f"{prop}: {prop_value.strip()}")
                value = "; ".join(declarations)
                if not value:
                    continue
            if name in {"href", "src", "poster", "xlink:href"} and value:
                # SVG fragment references must remain local to the inline graphic.
                if not (
                    in_svg and name in {"href", "xlink:href"} and value.startswith("#")
                ):
                    value = urljoin(article_url, value)
                embedded_image = name == "src" and value.startswith(
                    (
                        "data:image/png;",
                        "data:image/jpeg;",
                        "data:image/webp;",
                        "data:image/gif;",
                    )
                )
                if not embedded_image and urlsplit(value).scheme.lower() not in {
                    "",
                    "http",
                    "https",
                    "mailto",
                    "tel",
                }:
                    continue
            output_attrs.append(
                name if value is None else f'{name}="{escape(value, quote=True)}"'
            )
        opening = (
            "<" + tag + (" " + " ".join(output_attrs) if output_attrs else "") + ">"
        )
        if tag in parser.VOID_TAGS:
            return opening
        children = node.children
        if tag == "figure":
            children = []
            for child in node.children:
                if isinstance(child, FeedHTMLNode) and child.tag == "p":
                    content = [
                        part
                        for part in child.children
                        if not isinstance(part, str) or part.strip()
                    ]
                    if (
                        len(content) == 1
                        and isinstance(content[0], FeedHTMLNode)
                        and "sidenote-caption"
                        in dict(content[0].attrs).get("class", "").split()
                    ):
                        child = content[0]
                children.append(child)
        return (
            opening
            + "".join(render(child, in_note, in_svg) for child in children)
            + f"</{tag}>"
        )

    section = parser.article_section
    if section is None:
        return ""
    body = "".join(render(child) for child in section.children)
    return body + ("<hr>" + "".join(notes) if notes else "")


def collect_posts(dirs: set[str], site_url: str) -> list[dict]:
    """
    从指定的目录中收集所有文章的元数据。

    功能:
        遍历 _site 目录下指定目录中的所有子目录，提取每个文章的元数据信息。
        只处理目录（每个目录代表一篇文章），跳过普通文件。
        如果无法确定文章日期，则跳过该文章并输出警告。

    参数:
        dirs (set[str]): 要扫描的目录名称集合（如 {"Blog", "Docs"}）
        site_url (str): 站点的根 URL（如 "https://example.com"）

    返回:
        list[dict]: 文章数据字典列表，每个字典包含以下键：
            - title (str): 文章标题
            - description (str): 文章描述
            - dir (str): 文章所属分类（即目录名）
            - link (str): 文章的完整 URL
            - date (datetime): 文章日期对象（带时区）
            - content (str): 适合订阅阅读的正文 HTML
    """
    posts = []

    for d in dirs:
        dir_path = SITE_DIR / d

        for item in dir_path.iterdir():
            if not item.is_dir():
                continue

            index_html = item / "index.html"
            if not index_html.exists():
                continue

            title, description, link, date_obj = extract_post_metadata(index_html)
            link = link or site_url.rstrip("/") + quote(
                get_html_route(index_html), safe="/"
            )

            if not date_obj:
                print(f"⚠️ 无法确定文章 '{item.name}' 的日期，已跳过。")
                continue

            posts.append(
                {
                    "title": title,
                    "description": description,
                    "dir": d,
                    "link": link,
                    "date": date_obj,
                    "content": extract_post_content(index_html, link),
                }
            )

    return posts


def build_rss_xml(posts: list[dict], config: dict) -> str:
    """
    构建符合 RSS 2.0 规范的 XML 内容字符串。

    功能:
        使用 Python 标准库 xml.etree.ElementTree 根据文章数据和站点配置生成完整的 RSS Feed XML。
        保留 description 摘要，并用 content:encoded 输出正文 HTML。

    参数:
        posts (list[dict]): 文章数据列表，每个字典应包含:
            - title: 标题
            - description: 描述（可选）
            - link: 文章链接
            - date: datetime 对象
            - dir: 分类名称 (即路径名)
        config (dict): 站点配置字典，应包含:
            - site_url: 站点根 URL
            - site_title: 站点标题
            - site_description: 站点描述
            - lang: 语言代码（如 "zh", "en"）

    返回:
        str: 完整的 RSS 2.0 XML 字符串，包含 XML 声明和所有必要的命名空间。
    """
    import xml.etree.ElementTree as ET
    from email.utils import format_datetime

    # 注册 atom 命名空间前缀
    ATOM_NS = "http://www.w3.org/2005/Atom"
    ET.register_namespace("atom", ATOM_NS)
    CONTENT_NS = "http://purl.org/rss/1.0/modules/content/"
    ET.register_namespace("content", CONTENT_NS)

    # 创建 RSS 根元素（命名空间声明由 register_namespace 自动处理）
    rss = ET.Element("rss", version="2.0")

    # Channel 元数据
    channel = ET.SubElement(rss, "channel")
    ET.SubElement(channel, "title").text = config["site_title"]
    ET.SubElement(channel, "link").text = config["site_url"]
    ET.SubElement(channel, "description").text = config["site_description"]
    ET.SubElement(channel, "language").text = config["lang"]
    ET.SubElement(channel, "lastBuildDate").text = format_datetime(
        datetime.now(timezone.utc)
    )

    # 添加 atom:link 自链接
    atom_link = ET.SubElement(channel, f"{{{ATOM_NS}}}link")
    atom_link.set("href", f"{config['site_url']}/feed.xml")
    atom_link.set("rel", "self")
    atom_link.set("type", "application/rss+xml")

    # 添加文章条目
    for post in posts:
        item = ET.SubElement(channel, "item")

        ET.SubElement(item, "title").text = post["title"]
        ET.SubElement(item, "link").text = post["link"]
        ET.SubElement(item, "guid", isPermaLink="true").text = post["link"]
        ET.SubElement(item, "pubDate").text = format_datetime(post["date"])
        ET.SubElement(item, "category").text = post["dir"]

        # 仅在有描述时添加
        if des := post["description"]:
            ET.SubElement(item, "description").text = des
        if content := post.get("content"):
            ET.SubElement(item, f"{{{CONTENT_NS}}}encoded").text = content

    # 生成 XML 字符串
    ET.indent(rss, space="  ")
    xml_str = ET.tostring(rss, encoding="unicode", xml_declaration=False)

    return f'<?xml version="1.0" encoding="UTF-8"?>\n{xml_str}'


def generate_rss(site_url: str) -> bool:
    """
    生成网站的 RSS 订阅源文件。

    功能:
        完整的 RSS Feed 生成流程：
        1. 从 config.typ 读取目标目录（分类）
        2. 收集指定目录下的所有文章元数据
        3. 按日期排序
        4. 构建 RSS XML 并写入文件

    返回:
        bool: 生成是否成功。在以下情况返回 True：
            - 成功生成 RSS 文件
            - 未配置分类目录（删除旧 Feed）
            - 未找到任何文章（生成空 Feed）
        仅在发生异常时返回 False。
    """
    rss_file = SITE_DIR / "feed.xml"
    dirs = get_feed_dirs()

    if not dirs:
        rss_file.unlink(missing_ok=True)
        print("⚠️ 跳过 RSS 订阅源生成: 未配置任何目录。")
        return True

    # 检查是否至少有一个目录存在
    existing = {d for d in dirs if (SITE_DIR / d).is_dir()}
    missing = dirs - existing

    for d in missing:
        print(f"⚠️ 警告: 配置的目录 '{d}' 不存在。")

    # 收集文章
    posts = collect_posts(existing, site_url)

    if not posts:
        print("⚠️ 未找到任何文章，RSS 订阅源为空。")

    # 按日期降序排序
    posts = sorted(posts, key=lambda x: x["date"], reverse=True)

    # 获取配置信息
    index_html = SITE_DIR / "index.html"
    parser = parse_html_metadata(index_html)

    lang = parser["lang"]
    site_title = parser["title"].strip()
    site_description = parser.get("description", "").strip()

    config = {
        "site_url": site_url,
        "site_title": site_title,
        "site_description": site_description,
        "lang": lang,
    }

    # 构建 RSS XML
    try:
        rss_content = build_rss_xml(posts, config)
        rss_file.write_text(rss_content, encoding="utf-8")
        print(f"✅ RSS 订阅源生成成功: {rss_file} ({len(posts)} 篇文章)")
        return True
    except ValueError as e:
        print("❌ 错误: RSS 订阅源生成失败")
        print(f"   原因: {e}")
        print("   解决: 请检查文章的 date 设置，以及 config.typ 中的网站标题和描述")
        return False
    except OSError as e:
        print("❌ 错误: 生成 RSS 订阅源时出错")
        print(f"   异常: {type(e).__name__}: {e}")
        return False


# sitemap 的 lastmod 接受 W3C 日期格式，这里只使用页面中的 YYYY-MM-DD 日期
SITEMAP_DATE = re.compile(r"\d{4}-\d{2}-\d{2}")


def generate_sitemap(site_url: str) -> bool:
    """
    使用 Python 标准库 xml.etree.ElementTree 生成 sitemap.xml。
    """
    import xml.etree.ElementTree as ET

    sitemap_path = SITE_DIR / "sitemap.xml"
    sitemap_ns = "http://www.sitemaps.org/schemas/sitemap/0.9"

    # 注册默认命名空间
    ET.register_namespace("", sitemap_ns)

    # 创建根元素
    urlset = ET.Element("urlset", xmlns=sitemap_ns)

    # 遍历 _site 目录，网址与页面的 canonical 保持一致
    for file_path in sorted(SITE_DIR.rglob("*.html")):
        full_url = site_url + quote(get_html_route(file_path), safe="/")

        # 创建 url 元素
        url_elem = ET.SubElement(urlset, "url")
        ET.SubElement(url_elem, "loc").text = full_url

        # lastmod 使用页面的 date 元数据。产物的修改时间只是构建时间（CI 中每次都会变），
        # 对搜索引擎没有意义；没有日期的页面不写 lastmod（该字段是可选的）
        date = parse_html_metadata(file_path).get("date", "")
        if SITEMAP_DATE.fullmatch(date):
            ET.SubElement(url_elem, "lastmod").text = date

    # 生成 XML 字符串
    ET.indent(urlset, space="  ")
    xml_str = ET.tostring(urlset, encoding="unicode", xml_declaration=False)
    sitemap_content = f'<?xml version="1.0" encoding="UTF-8"?>\n{xml_str}'

    try:
        sitemap_path.write_text(sitemap_content, encoding="utf-8")
        print(f"✅ Sitemap 构建完成: 包含 {len(urlset)} 个页面")
        return True
    except (OSError, UnicodeError) as e:
        print(f"❌ Sitemap 构建失败: {e}")
        return False


def generate_search_index() -> bool:
    """
    扫描已生成的 HTML，写入体积较小的客户端搜索索引。

    索引只包含页面标题、描述、链接和各级标题文本，不写入正文，
    避免静态站点首次搜索时下载大量文章内容。
    """
    entries = []
    seen_links = set()

    for html_path in sorted(SITE_DIR.rglob("*.html")):
        if html_path.name == "404.html":
            continue

        metadata = parse_html_metadata(html_path)
        title = metadata.get("title", "").strip()
        link = metadata.get("link", "").strip()
        if not title or not link or link in seen_links:
            continue

        try:
            content = html_path.read_text(encoding="utf-8")
        except OSError:
            continue

        headings = []
        for match in re.finditer(r"<h[1-3]\b[^>]*>(.*?)</h[1-3]>", content, re.I | re.S):
            text = re.sub(r"<[^>]+>", "", match.group(1))
            text = html.unescape(text)
            text = re.sub(r"\s+", " ", text).strip()
            if text and text not in headings:
                headings.append(text)

        entries.append(
            {
                "title": title,
                "url": link,
                "description": metadata.get("description", "").strip(),
                "headings": headings,
            }
        )
        seen_links.add(link)

    search_path = SITE_DIR / "search-index.json"
    try:
        search_path.write_text(
            json.dumps(entries, ensure_ascii=False, separators=(",", ":")),
            encoding="utf-8",
        )
        print(f"✅ 搜索索引构建完成: {search_path} ({len(entries)} 个页面)")
        return True
    except Exception as exc:
        print(f"❌ 搜索索引构建失败: {exc}")
        return False


def generate_robots_txt(site_url: str) -> bool:
    """
    Generate robots.txt pointing to the sitemap.
    """
    robots_content = f"""User-agent: *
Allow: /

Sitemap: {site_url}/sitemap.xml
"""

    try:
        (SITE_DIR / "robots.txt").write_text(robots_content, encoding="utf-8")
        return True
    except (OSError, UnicodeError) as e:
        print(f"❌ 生成 robots.txt 失败: {e}")
        return False


def prune_stale_outputs() -> bool:
    """
    删除源文件已不存在的页面和资源产物。

    上次构建的产物记录在清单中；本次不再对应任何源文件的条目会被删除，
    连同其依赖记录和清空后的目录。不在清单中的文件（如手动放入 _site/ 的文件）不受影响。
    """
    manifest = BUILD_CACHE_DIR / "outputs.json"
    expected = {get_source_output_path(source) for source in find_typ_files()}
    for item in find_content_assets():
        target = SITE_DIR / item.relative_to(CONTENT_DIR)
        if item.suffix.lower() == ".py":
            expected.update((target / "index.html", target / "raw" / item.name))
        else:
            expected.add(target)

    try:
        previous = (
            {Path(path) for path in json.loads(manifest.read_text(encoding="utf-8"))}
            if manifest.exists()
            else set()
        )
        removed = 0
        for path in sorted(previous - expected):
            if not path.is_relative_to(SITE_DIR) or ".." in path.parts:
                continue
            deps_file(path).unlink(missing_ok=True)
            if path.is_file():
                path.unlink()
                removed += 1
            parent = path.parent
            while parent != SITE_DIR and parent.is_dir() and not any(parent.iterdir()):
                parent.rmdir()
                parent = parent.parent
        save_tag_data(manifest, sorted(path.as_posix() for path in expected))
        if removed:
            print(f"🧹 已清理 {removed} 个过期产物。")
        return True
    except (OSError, ValueError) as e:
        print(f"❌ 清理过期产物失败: {e}")
        return False


def build(force: bool = False) -> bool:
    """
    完整构建：HTML + 演示文稿 + PDF + 资源。

    参数:
        force: 是否强制重建所有文件
    """
    print("-" * 60)
    if force:
        clean()
        print("🛠️ 开始完整构建...")
    else:
        print("🚀 开始增量构建...")
    print("-" * 60)

    # 确保输出目录存在
    SITE_DIR.mkdir(parents=True, exist_ok=True)
    reported_diagnostics.clear()

    results = []

    print()
    results.append(build_html(force))
    results.append(build_slides(force))
    results.append(build_pdf(force))
    print()

    results.append(copy_assets(force))
    results.append(copy_content_assets(force))
    results.append(prune_stale_outputs())
    results.append(generate_search_index())

    if site_url := get_site_url():
        results.append(generate_sitemap(site_url))
        results.append(generate_robots_txt(site_url))
        results.append(generate_rss(site_url))
    else:
        # 未配置 website-url 时删除之前生成的文件，但保留 content/ 中同名的手动文件
        for name in ("feed.xml", "sitemap.xml", "robots.txt"):
            if not (CONTENT_DIR / name).is_file():
                (SITE_DIR / name).unlink(missing_ok=True)

    print("-" * 60)
    if all(results):
        print("✅ 所有构建任务完成！")
        print(f"  📂 输出目录: {SITE_DIR.absolute()}")
    else:
        print("⚠ 构建完成，但有部分任务失败。")
    print("-" * 60)

    return all(results)


# ============================================================================
# 监听与命令行接口
# ============================================================================


def watch_snapshot() -> dict[Path, tuple[int, int]]:
    """Record the mtime and size of site inputs without scanning build outputs."""
    files = [CONFIG_FILE]
    for directory in (CONTENT_DIR, ASSETS_DIR, FONT_DIR, Path("tufted-lib"), SLIDE_TEMPLATE_FILE.parent):
        files.extend(directory.rglob("*"))

    snapshot = {}
    for path in files:
        try:
            info = path.stat()
        except FileNotFoundError:
            # An editor may replace a file between listing and statting it.
            continue
        if S_ISREG(info.st_mode) and not is_ignored_file(path):
            snapshot[path] = (info.st_mtime_ns, info.st_size)
    return snapshot


def watch(port: int = 8000, open_browser_flag: bool = True) -> bool:
    """Build once, then rebuild on input changes while preview is running."""
    stop = threading.Event()
    snapshot = watch_snapshot()

    def rebuild() -> None:
        try:
            build()
        except Exception:
            logging.getLogger(__name__).exception("❌ 自动构建失败")

    def watch_changes() -> None:
        nonlocal snapshot
        pending = False
        while not stop.wait(0.25):
            try:
                current = watch_snapshot()
            except OSError as error:
                print(f"⚠ 无法扫描构建输入: {error}")
                continue
            if current != snapshot:
                snapshot = current
                pending = True
            elif pending:
                pending = False
                rebuild()

    rebuild()
    print("👀 正在监听 content/、assets/、fonts/、touying-exporter/、tufted-lib/ 和 config.typ（按 Ctrl+C 停止）")
    worker = threading.Thread(target=watch_changes)
    worker.start()
    try:
        return preview(port, open_browser_flag)
    finally:
        stop.set()
        worker.join()


def create_parser() -> argparse.ArgumentParser:
    """
    创建命令行参数解析器。
    """
    parser = argparse.ArgumentParser(
        prog="build.py",
        description="Tufted Blog Template 构建脚本 - 将 content 中的 Typst 文件编译为 HTML、演示文稿和 PDF",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
构建脚本默认只重新编译修改过的文件，可使用 -f/--force 选项强制完整重建：
    uv run build.py build --force
    或 python build.py build -f

使用 preview 命令启动本地预览服务器：
    uv run build.py preview
    或 python build.py preview -p 3000  # 使用自定义端口

更多信息请参阅 README.md
""",
    )

    subparsers = parser.add_subparsers(
        dest="command", title="可用命令", metavar="<command>"
    )

    build_parser = subparsers.add_parser("build", help="完整构建 (HTML + 演示文稿 + PDF + 资源)")
    build_parser.add_argument("-f", "--force", action="store_true", help="强制完整重建")

    html_parser = subparsers.add_parser("html", help="仅构建 HTML 文件")
    html_parser.add_argument("-f", "--force", action="store_true", help="强制完整重建")

    slides_parser = subparsers.add_parser(
        "slides", help="仅构建 Touying 幻灯片 (导出为 HTML 演示文稿)"
    )
    slides_parser.add_argument("-f", "--force", action="store_true", help="强制完整重建")

    pdf_parser = subparsers.add_parser("pdf", help="仅构建 PDF 文件")
    pdf_parser.add_argument("-f", "--force", action="store_true", help="强制完整重建")

    article_pdf_parser = subparsers.add_parser(
        "export-pdf", help="将指定的站点文章导出为仅含正文的 A4 PDF"
    )
    article_pdf_parser.add_argument("file", help="要导出的 .typ 文件")
    article_pdf_parser.add_argument(
        "--from-line", type=int, default=1,
        help="从源文件的指定行开始导出正文（行号从 1 开始）",
    )
    article_pdf_parser.add_argument(
        "-o", "--output", help="PDF 输出路径；默认位于项目根目录的 pdf/ 对应目录",
    )

    subparsers.add_parser("assets", help="仅复制静态资源和 content/ 中的资源文件")
    subparsers.add_parser("clean", help="清理生成的文件")

    for command, help_text in (
        ("preview", "启动本地预览服务器"),
        ("watch", "启动本地预览服务器并监听源文件变化"),
    ):
        serve_parser = subparsers.add_parser(command, help=help_text)
        serve_parser.add_argument(
            "-p", "--port", type=int, default=8000, help="服务器端口号（默认: 8000）"
        )
        serve_parser.add_argument(
            "--no-open",
            action="store_false",
            dest="open_browser",
            help="不自动打开浏览器",
        )

    return parser


if __name__ == "__main__":
    parser = create_parser()
    args = parser.parse_args()

    if args.command is None:
        parser.print_help()
        sys.exit(0)

    # 确保在项目根目录运行
    script_dir = Path(__file__).parent.absolute()
    os.chdir(script_dir)

    if args.command in {"build", "html", "pdf", "watch", "slides", "export-pdf"}:
        warn_if_typst_version_is_outdated()

    # 获取 force 参数
    force = getattr(args, "force", False)

    # 使用 match-case 执行对应的命令
    match args.command:
        case "build":
            success = build(force)
        case "html":
            success = build_html(force) and generate_search_index()
        case "slides":
            success = build_slides(force)
        case "export-pdf":
            success = export_article_pdf(args.file, args.from_line, args.output)
        case "pdf":
            success = build_pdf(force)
        case "assets":
            success = copy_assets(force) and copy_content_assets(force)
        case "clean":
            success = clean()
        case "preview":
            success = preview(args.port, args.open_browser)
        case "watch":
            success = watch(args.port, args.open_browser)
        case _:
            print(f"❌ 未知命令: {args.command}")
            success = False

    sys.exit(0 if success else 1)
