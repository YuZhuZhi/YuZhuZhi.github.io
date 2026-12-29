#import "../../../index.typ": template, tufted
#show: template.with(
  tags: ("计算机图形学", "光线追踪"),
  title: "光线追踪（四）——运动模糊与纹理映射",
  description: "为射线加入时间维度，用快门区间模拟运动模糊；再从纹理抽象、三维棋盘到球面 UV 与图像纹理，建立表面颜色映射。",
)

#set math.equation(numbering: "(1)")

= 光线追踪（四）——运动模糊与纹理映射

#tufted.full-width[
  #image("../header.jpg") 
  _Illustrated by #link("https://www.pixiv.net/users/13772078")[夜蓝星炫]（Pixiv），#link("https://www.pixiv.net/artworks/97420493")[Source]_
]

假设在一个白球上画一个黑点，再让这个球从摄像机前面滚过去。若按照前面几篇所介绍的方法，将球心的坐标依次改动一些，每改动一次便画一幅图像，那么将所得的许多幅图像连续播放，倒也可以看到一个球在运动。可是单独拿出其中任何一幅图像来，球的轮廓同它停在这里时的轮廓却没有什么区别。

另外，若仍将同一种漫反射材质赋给整个球面，那么即便已经画出了运动的球，最初想画在上面的那个黑点却还无从画起。这两件事倒有一点相似。原先当作常量的球心与反照率，现在一个要随时间改变，另一个要随表面位置改变。以下仍参考 #link("https://raytracing.github.io/books/RayTracingTheNextWeek.html")[《Ray Tracing: The Next Week》]，先让球动起来。

配套 Rust 程序位于 `src/bin/chapter4.rs`。本篇四幅结果均由该程序以 $1280 times 720$ 分辨率、每像素 $48$ 个样本生成。

= 一、运动模糊

== 1. 从瞬时成像到快门时间积分

事实上，刚才我们是在不同的图像之间改变球心的位置，而在计算同一幅图像的所有像素时，所用的却始终是同一个球心。实际拍照时，从快门打开到快门关闭总要经过一段时间。若在这一段时间内球已经移动了相当长的一段距离，原先正对着白球的某个像素，在快门尚未关闭时就可能已经对着后面的背景了。

也就是说，即便只考虑这*一个*像素，所得的颜色也与快门开启的整段时间有关。设这段时间为 $[t_0,t_1]$，暂且略去像素内部的空间采样，并假定快门开启期间各时刻的权重相同，则有
$
  L_("avg")=frac(1,t_1-t_0) integral_(t_0)^(t_1) L(t) upright(d)t.
$ <eq-temporal-average>

蒙特卡洛方法不需要显式求这个积分：对每条摄像机射线独立采样 $T_k in upright(U)(t_0,t_1)$，再取平均
$
  hat(L)_N=frac(1,N)sum_(k=1)^N L(T_k).
$

#tufted.theorem[均匀快门采样的无偏性][
  若 $T$ 在 $[t_0,t_1]$ 上均匀分布，且 $L(t)$ 可积，则 $hat(L)_N$ 是式 @eq-temporal-average 的无偏估计，即 $E[hat(L)_N]=L_("avg")$。
]

#tufted.proof[
  均匀分布的概率密度为 $p(t)=1/(t_1-t_0)$，因此
  $
    E[L(T)]=integral_(t_0)^(t_1)L(t)p(t)upright(d)t=L_("avg").
  $
  样本均值的期望等于各样本期望的平均，故结论成立。
]

#figure(
  image("images/motion-time.png"),
  caption: [快门区间内的不同射线样本观察到不同物体位置],
) <fig-motion-time>

== 2. 带时间的射线与摄像机

这里还有一点很容易被忽略。假设球的旁边放了一面镜子，从摄像机出发的一条射线直接遇到了球，另一条射线则先遇到镜子，经反射以后才遇到球。对于同一时刻的场景，直接看到的球同镜子里所看到的球，显然应当处在相互对应的位置上。

因此在忽略光传播时间的情况下，一旦在摄像机处为某条路径选定了时刻，其后即便经过许多次反射、折射，所考察的仍然是*这一时刻*的场景。若每产生一条散射射线便重新抽取一次时间，连同一条光路所经过的各个物体都可能分别来自不同的时刻。

#tufted.definition[时空射线][
  带时间的射线由起点 $bold(O)$、方向 $bold(d)$ 和采样时刻 $tau$ 构成。其空间参数仍为
  $
    bold(r)(s;tau)=bold(O)+s bold(d), quad s>=0,
  $
  但场景求交必须在时刻 $tau$ 的几何状态下进行。$s$ 是沿射线的位置参数，$tau$ 是快门时间，两者不能混用。
]

Rust 中保留原来的双参数构造器，使旧代码默认在 $tau=0$ 渲染；需要运动模糊时再显式指定时间：

```rust
pub struct Ray {
    pub origin: Point3,
    pub direction: Vec3,
    pub time: f64,
}

impl Ray {
    pub const fn new(origin: Point3, direction: Vec3) -> Self {
        Self::with_time(origin, direction, 0.0)
    }

    pub const fn with_time(origin: Point3, direction: Vec3, time: f64) -> Self {
        Self { origin, direction, time }
    }
}
```

摄像机保存 `shutter_open` 与 `shutter_close`。生成射线时，除像素抖动和孔径圆盘采样外，再增加一次时间采样：

```rust
let time = if self.shutter_open == self.shutter_close {
    self.shutter_open
} else {
    rng.range(self.shutter_open, self.shutter_close)
};
Ray::with_time(origin, direction, time)
```

#tufted.remark[反弹射线不能重新抽时间][
  一条路径代表同一光学事件在同一场景时刻的传播。材质散射生成后继射线时必须复制 `incoming.time`；若每次反弹重新抽取时间，单条路径会在运动场景的多个状态之间跳跃，得到没有物理意义的几何组合。
]

== 3. 线性运动球体

令球心在 $t_0$ 时为 $bold(C)_0$、在 $t_1$ 时为 $bold(C)_1$。最简单的运动模型是线性插值：
$
  bold(C)(t)=bold(C)_0+frac(t-t_0,t_1-t_0)(bold(C)_1-bold(C)_0).
$ <eq-moving-center>
射线—球体求交的二次方程完全不变，只需把固定球心替换为 $bold(C)(tau)$。也就是说，时间维度被封装在“查询当前球心”这一步中。

```rust
pub fn center(&self, time: f64) -> Point3 {
    self.center0
        + ((time - self.time0) / (self.time1 - self.time0))
            * (self.center1 - self.center0)
}

let center = self.center(ray.time);
let oc = ray.origin - center;
```

运动图元仍要进入 BVH。节点包围盒必须覆盖整个快门区间；对于线性运动球，只需合并两个端点球的 AABB：
$
  B_("motion")=op("hull")(B(t_0),B(t_1)).
$

#tufted.proposition[线性运动球的端点并盒覆盖整段运动][
  半径固定、球心按式 @eq-moving-center 线性运动时，端点 AABB 的最小公共 AABB 包含任意 $t in [t_0,t_1]$ 时刻的球体。
]

#tufted.proof[
  球心的每个坐标都是两个端点坐标的凸组合，因此位于对应端点坐标的闭区间内。向三个方向各扩张固定半径后，任意时刻球体的坐标范围仍包含于端点盒逐分量合并得到的范围。
]

== 4. 静止快门与运动模糊对照

下面两幅图使用完全相同的五个线性运动球。第一幅把快门固定在 $t=0.5$，所有样本观察同一个瞬间，因此轮廓清晰：

#figure(
  image("images/ch4-motion-static.png"),
  caption: [固定快门时刻得到的瞬时画面],
) <fig-motion-static>

第二幅在 $[0,1]$ 内均匀采样。每个像素累计了物体沿轨迹处于不同位置时的贡献，于是运动方向被拉成连续的模糊带：

#figure(
  image("images/ch4-motion-blur.png"),
  caption: [在完整快门区间采样得到的运动模糊],
) <fig-motion-blur>

运动模糊并不是对最终二维图片做滤镜。遮挡、阴影、反射和材质查询都发生在各自采样时刻；这正是把时间放进射线而不是在渲染后处理的价值。

= 二、纹理映射

现在暂且让球停下来，单独考虑球面上的那个黑点。若在这里再放一个很小的黑球，远远看过去大概也能得到一个黑点。只是视线经过黑点附近时，连同球相交的位置以及该处的法向量都跟着改变了。我们原来仅仅想将表面的一小部分涂黑，实在没有必要为此改变整个求交的过程。

事实上，求交时已经算出了射线打在球面的什么地方。因而原先直接写在材质中的那个颜色，现在完全可以写成一个以交点位置为自变量、以颜色为函数值的函数。若这个函数在各处的取值都相同，便又回到了先前所用的纯色材质。

== 1. 把颜色提升为纹理函数

固定反照率可以写成常函数 $bold(T)(u,v,bold(p))=bold(c)$。更一般地，纹理是一个查询：
$
  bold(T):[0,1]^2 times bb(R)^3 arrow [0,1]^3,
  quad (u,v,bold(p)) mapsto bold(c).
$ <eq-texture-interface>
保留 $(u,v)$ 与三维位置 $bold(p)$ 两组输入，可以同时表达表面纹理和空间纹理。

#tufted.definition[空间纹理与表面纹理][
  空间纹理直接以三维点 $bold(p)$ 为输入，仿佛整个空间已经被颜色函数填充；表面纹理先把物体表面映射到二维坐标 $(u,v)$，再查询二维图像或函数。
]

一个三维棋盘纹理可令
$
  q(bold(p))=floor(x/s)+floor(y/s)+floor(z/s),
$
根据 $q$ 的奇偶选择两种颜色。这里必须使用向下取整而非向零截断，否则原点两侧的格子会不对称。

```rust
let x = (point.x / scale).floor() as i64;
let y = (point.y / scale).floor() as i64;
let z = (point.z / scale).floor() as i64;
if (x + y + z).rem_euclid(2) == 0 { even } else { odd }
```

#figure(
  image("images/ch4-checker-texture.png"),
  caption: [三维棋盘纹理同时作用于小球和大球地面],
) <fig-checker-texture>

棋盘线条在两个不同球面上连续弯曲，说明颜色来自同一个三维函数，而不是分别贴上的二维图片。

== 2. 球面 UV 坐标

图像纹理需要把单位球面点 $bold(p)=(x,y,z)$ 转成二维坐标。按照本系列采用的球面朝向，定义
$
  phi &= op("atan2")(-z,x)+pi, \
  theta &= arccos(-y), \
  u &= frac(phi,2pi), quad v=frac(theta,pi).
$ <eq-sphere-uv>
于是 $u,v in [0,1]$。$u$ 沿纬线方向绕球一周，$v$ 从南极走向北极。

#figure(
  image("images/sphere-uv.png"),
  caption: [球面经纬参数展开为单位正方形 UV 域],
) <fig-sphere-uv>

#tufted.remark[接缝与极点不可避免][
  球面不能无撕裂地展平为矩形：$u=0$ 与 $u=1$ 表示同一条接缝，而极点附近许多不同的 $u$ 会汇聚到同一点。纹理绘制时应把接缝放在不显眼处，并在极点附近避免过密细节。
]

== 3. 从 UV 到图像像素

设纹理图宽高为 $W,H$。最近邻采样先把 UV 限制在单位区间，再把坐标换成整数像素：
$
  i &= min(floor(u W),W-1), \
  j &= min(floor((1-v)H),H-1).
$ <eq-uv-pixel>
式中翻转 $v$，是因为数学纹理坐标通常向上增长，而图像数组的行号通常从顶部向下增长。

```rust
let u = u.clamp(0.0, 1.0);
let v = 1.0 - v.clamp(0.0, 1.0);
let i = ((u * width as f64) as usize).min(width - 1);
let j = ((v * height as f64) as usize).min(height - 1);
pixels[j * width + i]
```

配套程序不引入图像依赖，而是先用 Rust 生成一幅 $1440 times 720$ 的 PPM 经纬测试图，再由 `ImageTexture::load_ppm` 读回像素。源纹理如下：

#figure(
  image("images/ch4-uv-grid-source.png"),
  caption: [Rust 生成并重新读取的二维 UV 经纬测试纹理],
) <fig-uv-grid-source>

映射到球面后，粗黑线标出主要经纬区块，细白线帮助观察极点压缩、球面弯曲和接缝位置：

#figure(
  image("images/ch4-uv-image.png"),
  caption: [使用球面 UV 坐标查询图像纹理的结果],
) <fig-uv-image>

当一小块纹理被放得很大时，取最近的像素就会使原来一个像素所对应的颜色占去一整块地方，因而很容易看出一个个小方块的边界。联想到第一篇中我们曾经在白色与蓝色之间作过一次线性插值，这里亦可以在相邻两个像素的颜色之间作同样的事情。

只不过现在有两个方向。取出 $(i,j)$ 附近的四个像素，先沿 $u$ 方向分别在上下两行中各作一次插值，得到两个颜色，再沿 $v$ 方向对这两个颜色作一次插值，便得到了所谓的*双线性插值*。这里的“双”是指分别对两个变量而言，实际所作的一维线性插值倒有三次。

= 三、球移动时，纹理也跟着移动吗？

假设将一幅三维的黑白棋盘固定在世界坐标系中，直接以交点 $bold(p)$ 去查询颜色。那么，当球向前移动一格以后，原先白色的那一点很可能就变成了黑色。这样看起来倒像是球从一片固定的花纹中穿了过去。我们最初所说的“在球上画一个黑点”，却还包含了一个没有说出来的要求，即无论球移到哪里，这个黑点始终应当附着在球面上的同一处。

对于只作平移的球，从交点坐标中减去 `ray.time` 时刻的球心坐标，再除以半径，便得到了相对于球心的单位方向。由此求出的 $(u,v)$ 不随这次平移改变。若球还要像开头所说的那样滚动，则须再把方向变换回球自身的坐标系。只移动球心并没有描述它的转动。

因此命中记录中同时保留三维位置、法向量与二维纹理坐标，材质只管查询纹理。由 $(u,v)$ 换算到图像下标时还要留意边界，以及图像的行号是否与 $v$ 反向增加。

同样，考察某一条路径时，球心只取一个时刻的值，沿途各次反射均沿用它。可是在构造 BVH 时，还不知道以后会抽到哪一个时刻，故包围盒须覆盖整个快门区间。旧程序中未指定时间的射线默认取 $0$，本系列 Rust 程序的渲染输出至少为 $1280 times 720$。

现在若将快门的起止时刻取成同一个值，运动模糊就消失了，球面上的花纹却仍然存在。反之，将纹理函数取成常量，得到的便是一个仍会产生运动模糊的纯色球。
