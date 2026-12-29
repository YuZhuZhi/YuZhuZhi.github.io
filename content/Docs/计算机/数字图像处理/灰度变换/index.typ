#import "../../../../index.typ": template, tufted
#show: template.with(
  tags: ("数字图像处理",),
  title: "灰度变换",
  description: "点运算、比特平面与直方图增强",
)

#set math.mat(delim: "[", row-gap: 5pt, column-gap: 10pt)

= 灰度变换

#tufted.full-width[
  #image("../header.jpg") 
  _Illustrated by #link("https://www.pixiv.net/users/11461045")[GAloDos]（Pixiv），#link("https://www.pixiv.net/artworks/145975157")[Source]_
]

一幅 8 位灰度图像中的像素可以取到 256 种不同的灰度。当然，可以取到这么多种灰度，并不意味着这幅图像中果真出现了这么多种灰度。例如对一张曝光不甚合适的照片，若其中最暗处的灰度为 100，最亮处的灰度也只有 120，那么用来表现整幅照片明暗变化的，至多只有其中的 21 个数。

现在我们将灰度为 100 的地方全部改为 0，灰度为 120 的地方全部改为 255，其余的按照原先的比例分布在二者之间。这样，原先相差 1 的两个灰度，经过变换以后便相差了约 13，因而原本不太容易分辨的部分也就比较容易看清了。

将上述对应关系记为 $T$，输入、输出灰度分别记为 $r,s$，则有
$
  s = T(r).
$
仔细想来，上面虽然将最暗与最亮两处的灰度差由 20 增加到了 255，整幅图像中不同的灰度却仍然至多只有 21 种。这一点由上式就能直接看出来。同一个 $r$ 代入同一个函数 $T$，无论代入多少次，所得的 $s$ 显然都是相同的。

还有一点也值得注意。这里所使用的 $T$ 是由 100 和 120 两个数决定的，而这两个数又是看过了整幅图像以后才知道的。也就是说，变换一旦确定，计算某一点的输出只需知道这一点的灰度，至于怎样确定这个变换，则可能要用到图像中所有的像素。#cite(<dip-book>)

若无特别说明，本章以 $L$ 个灰度级的单通道图像为对象。8 位图像有 $L=256$，整数灰度属于 ${0,1,dots,255}$；推导幂函数和对数函数时常先令 $r in [0,1]$，计算结束后再量化。这个归一化约定可以把公式与具体位深分开。

#html.hr()
= 一、基本灰度变换

== 1. 图像反转与对数变换

#tufted.definition[点灰度变换][设输入图像为 $f(x,y)$，函数 $T$ 把输入灰度域映射到输出灰度域。若
$
  g(x,y)=T(f(x,y)),
$
则称 $T$ 为点灰度变换。输出坐标 $(x,y)$ 的值只依赖输入的同一坐标，因此它不改变图像尺寸，也不直接利用邻域结构。]

图像反转把灰度轴的两端互换：
$
  s=L-1-r.
$
黑色变白、白色变黑，中灰度围绕灰度轴中点对称。它适合观察暗背景上的浅色细节，例如某些底片、显微图像或文档图像；但它不是“提高对比度”的通用方法，因为任意两灰度间的距离并未改变。

对数变换写成
$
  s=c log(1+r).
$
加 1 是为了让 $r=0$ 时有定义。对数曲线在暗部斜率大、亮部斜率小，因此扩展低灰度差异、压缩高灰度动态范围。若输入归一化到 $[0,1]$，取 $c=1/log 2$ 可使输出仍落在 $[0,1]$；若直接处理 $[0,L-1]$，取 $c=(L-1)/log L$。选择哪个常数取决于输入范围，而不是取决于“想提亮多少”。傅里叶频谱幅值常横跨多个数量级，显示时常用 `log1p`，但该显示变换不应覆盖待逆变换的原始频谱。

对 8 位图像，点变换只有 256 种输入。先建立长度为 256 的查找表，再用 `cv2.LUT` 一次映射全部像素，既能清楚表达公式，也避免在 Python 中逐像素循环。#cite(<opencv-lut>)

```python
import cv2
import numpy as np

gray = cv2.imread("input.png", cv2.IMREAD_GRAYSCALE)
if gray is None:
    raise FileNotFoundError("input.png")

levels = np.arange(256, dtype=np.float32)
negative_lut = (255.0 - levels).astype(np.uint8)
log_lut = 255.0 * np.log1p(levels) / np.log(256.0)
log_lut = np.round(log_lut).astype(np.uint8)

negative = cv2.LUT(gray, negative_lut)
log_image = cv2.LUT(gray, log_lut)
```

== 2. 伽马变换

#tufted.definition[伽马变换][对归一化灰度 $r in [0,1]$，伽马变换定义为
$
  s=c r^gamma,
$
其中 $gamma>0$ 控制曲线形状，$c>0$ 控制整体尺度。保持输出在 $[0,1]$ 时通常取 $c=1$。]

取 $gamma=1/2$，上式就是我们所熟悉的开平方。将 $0.01,0.04$ 分别开平方得到 $0.1,0.2$，二者之差由 $0.03$ 增大到了 $0.1$。然而将 $0.81,1$ 代入同一个式子，所得的差却由 $0.19$ 减小到了 $0.1$（这里取比例系数为 1）。

这便是 $0<gamma<1$ 时曲线处在 $s=r$ 上方所伴随的一个现象。图像固然整体变亮了，但为了将暗部的灰度拉开，亮部的一些灰度也就挤得更加紧密了。$gamma>1$ 时曲线在直线下方，图像趋暗，$gamma=1$ 时则回到原先的恒等变换。

#figure(
  image("images/transform-curves.png", width: 74%, alt: "反相、对数和不同伽马参数的灰度映射曲线"),
  caption: [同一输入灰度在不同变换下落到不同输出位置；曲线的局部斜率决定相邻灰度被扩展还是压缩。]
)

成像设备、显示设备和文件编码可能已经包含非线性传递函数。因此，“对数组做一次 $r^gamma$”与严格的颜色管理不是一回事。若任务涉及物理光强、合成或定量测量，应先确认数据是否为线性光；本节只讨论作为图像增强工具的幂律映射。

```python
def gamma_transform(gray: np.ndarray, gamma: float) -> np.ndarray:
    if gamma <= 0:
        raise ValueError("gamma must be positive")

    levels = np.arange(256, dtype=np.float32) / 255.0
    table = np.round(255.0 * np.power(levels, gamma))
    return cv2.LUT(gray, table.astype(np.uint8))

brighter = gamma_transform(gray, 0.55)
darker = gamma_transform(gray, 1.8)
```

== 3. 线性灰度变换

全局线性变换 $s=a r+b$ 能改变增益和偏置，但一次直线很难同时控制暗部、中间调和亮部。分段线性变换允许在若干控制点间使用不同斜率。最常用的对比度拉伸选择 $(r_(1),s_(1))$ 与 $(r_(2),s_(2))$：压缩两端区间，拉伸包含主要信息的中间区间。

#tufted.definition[分段线性灰度变换][给定按输入灰度递增的控制点 $(r_(0),s_(0)),dots,(r_(n),s_(n))$，在 $r_(i)<=r<=r_(i+1)$ 上用相邻控制点确定的直线插值 $s$。若输出控制点也单调不减，则变换保持灰度次序，不会把原先较暗的像素映射得比原先较亮的像素更亮。]

灰度级分层则突出指定区间 $[a,b]$。一种做法把区间内灰度设为高值、区间外设为低值，得到类似掩膜的结果；另一种只提升区间内像素、保留区间外原灰度，从而在突出目标的同时保留背景。两者目的不同，不能只用一个“切片”名称忽略输出规则。

```python
def contrast_stretch(
    gray: np.ndarray,
    r1: int,
    s1: int,
    r2: int,
    s2: int,
) -> np.ndarray:
    if not (0 <= r1 < r2 <= 255):
        raise ValueError("require 0 <= r1 < r2 <= 255")

    x = np.arange(256, dtype=np.float32)
    xp = np.array([0, r1, r2, 255], dtype=np.float32)
    fp = np.array([0, s1, s2, 255], dtype=np.float32)
    table = np.interp(x, xp, fp)
    return cv2.LUT(gray, np.round(table).astype(np.uint8))

stretched = contrast_stretch(gray, 60, 20, 180, 235)

inside = (gray >= 90) & (gray <= 140)
sliced_binary = np.where(inside, 255, 0).astype(np.uint8)
sliced_preserve = gray.copy()
sliced_preserve[inside] = 255
```

== 4. 比特平面分层

比特平面分层不再把灰度视作不可分的整数，而是观察组成它的每一个二进制位。对 $b$ 位无符号灰度，任一像素都能唯一写成
$
  r(x,y)=sum_(k=0)^(b-1) b_(k)(x,y) 2^k,
$
其中 $b_(k)(x,y) in {0,1}$。固定 $k$ 后，由所有 $b_(k)$ 组成的二值图像称为第 $k$ 个比特平面；$k=0$ 是最低有效位，$k=b-1$ 是最高有效位。

#figure(
  image("images/bit-planes.png", width: 82%, alt: "八位灰度矩阵及其若干比特平面"),
  caption: [同一批灰度从高位到低位逐层展开。高位决定较大的亮度台阶，低位只贡献细小数值变化。]
)

提取第 $k$ 平面时，先把整数右移 $k$ 位，再与 1 做按位与；在程序中即写成 `(r >> k) & 1`。
显示时把 0/1 乘 255 只是为了让二值平面肉眼可见，不能把这个显示数组误当作它对原灰度的数值贡献；真正贡献是 $b_(k) 2^k$。

高位平面通常包含主体轮廓和大尺度明暗关系，因为改变高位会造成较大的灰度跳变；低位平面包含细小变化，也更容易混入量化噪声。不过“低位必然是噪声”并不成立：规则纹理、水印或精密测量信息也可能出现在低位。判断某一平面是否有用，应结合成像过程和任务，而不是仅凭位序。下面用一幅真实灰度照片的 8 个比特平面说明这种差异。

#figure(
  image("images/bit-planes-real.png", width: 100%, alt: "真实灰度照片及其八张比特平面的系列图，标注为 a 到 i"),
  caption: [
    以一张真实灰度照片为例，按 $k$ 从高到低逐层展开。面板 (a) 是原图；(b) 到 (i) 依次为第 7 位到第 0 位比特平面（$b_7$ 到 $b_0$），二值平面已按黑白显示（0 为黑、1 为白）。$b_7$ 到 $b_5$ 保留主体轮廓与大尺度明暗，$b_2$ 到 $b_0$ 只剩近乎随机的细微起伏；可见“高位含结构、低位含噪声”只是趋势，究竟哪些位有用取决于图像本身。
  ]
)

```python
planes = []
for bit in range(8):
    plane01 = (gray >> bit) & 1
    planes.append((plane01 * 255).astype(np.uint8))

# 仅用第 7、6、5 位重建近似图像
keep_mask = np.uint8(0b11100000)
reconstructed = cv2.bitwise_and(gray, keep_mask)

# 等价的逐平面重建，使用 uint16 避免中间计算疑义
reconstructed2 = np.zeros_like(gray, dtype=np.uint16)
for bit in (5, 6, 7):
    plane01 = ((gray >> bit) & 1).astype(np.uint16)
    reconstructed2 += plane01 * (1 << bit)
reconstructed2 = reconstructed2.astype(np.uint8)
```

#tufted.theorem[比特平面的精确重建][若保留 $b$ 位灰度图像的全部比特平面，并按权值 $2^k$ 求和，则能够逐像素精确恢复原图；若丢弃最低的 $m$ 位，重建误差满足
$
  0 <= r-r' <= 2^m-1.
$]

上界来自被丢弃部分的最大和 $1+2+dots+2^(m-1)=2^m-1$。因此只保留高位既是一种有损压缩，也是一种可明确估计误差的量化。

#html.hr()
= 二、直方图

前面只用了图像中最小和最大的两个灰度。假如恰好有一个像素全黑、一个像素全白，其余像素仍挤在 100 至 120 之间，照原来的办法作线性拉伸，图像竟一点变化也没有。看来除了知道哪些灰度出现过，还应当知道各自出现了多少次。

== 1. 计数、容器与归一化

#tufted.definition[灰度直方图][设 $M times N$ 图像具有 $L$ 个灰度级。非归一化直方图是序列
$
  h(r_(k))=n_(k), quad k=0,1,dots,L-1,
$
其中 $n_(k)$ 是灰度 $r_(k)$ 在图像中出现的像素数。归一化直方图为
$
  p(r_(k))=n_(k)/(M N),
$
它满足 $p(r_(k))>=0$ 且 $sum_(k) p(r_(k))=1$，可解释为从图像中均匀随机抽取一个像素时取得该灰度的经验概率。]

对于 8 位灰度图，直接取一个长为 256 的数组，以灰度为下标，每遇到一个像素就将相应元素加 1 即可。若只取 128 个等宽的区间，那么 100 和 101 就落在同一格中，再由这幅直方图便无从知道其中各有几个像素了。对于浮点图像还得指明统计范围。试想，若将已归一化到 $[0,1]$ 的数据仍按 `[0, 256)` 等分成 256 格，除了恰好取到 1 的点以外，所有像素竟都挤进了第一格。

```python
hist_cv = cv2.calcHist(
    images=[gray],
    channels=[0],
    mask=None,
    histSize=[256],
    ranges=[0, 256],
)
hist_cv = hist_cv.ravel()

hist_np = np.bincount(gray.ravel(), minlength=256)
probability = hist_np.astype(np.float64) / gray.size

assert hist_np.sum() == gray.size
assert np.isclose(probability.sum(), 1.0)
```

直方图只记录每种灰度出现多少次，不记录它们出现在哪里。把一幅图像的像素任意打乱，直方图完全不变，视觉结构却会消失。因此直方图能描述全局亮暗分布，却不能单独描述形状、边缘和纹理。

== 2. 直方图均衡化

假设将所有像素按灰度从小到大排列，再按它们在队列中所处的位置分配新的灰度，所得的分布自然比较均匀。可是一旦遇到若干灰度相同的像素，就不能随意将它们分开赋值了。下面我们来看看，由灰度的累积分布构造 $T$ 时，这个限制是如何体现出来的。

直方图均衡化不是简单地把最暗值拉到 0、最亮值拉到 $L-1$。它还要利用各灰度出现的频率：像素聚集得越密的灰度区间，应当在输出轴上占据越宽的区间。这样才能把原先挤在一起的常见灰度拉开。

先看连续模型。令归一化输入灰度 $r in [0,1]$ 具有概率密度 $p_(r)(r)$，即 $p_(r)(r) dif r$ 近似表示灰度落入长度为 $dif r$ 的小区间的概率。定义累计分布函数
$
  s=T(r)=integral_(0)^r p_(r)(w) dif w.
$
对一个确定的 $r$，积分累计的是所有“不亮于 $r$”的像素比例。因为密度非负，$r$ 增大时累计值不可能下降，所以 $T$ 单调不减；又有 $T(0)=0$、$T(1)=1$，所以它把输入范围映射回单位区间。更重要的是，$T$ 的局部斜率恰好为 $p_(r)(r)$：输入像素越密集，曲线越陡，相邻输入灰度在输出端就被分得越开；输入像素稀少，曲线越平，相应区间就被压缩。

#tufted.theorem[连续直方图均衡化][若输入灰度具有连续、处处为正的概率密度 $p_(r)$，并令 $s=T(r)$ 为其累计分布函数，则输出灰度 $s$ 在 $[0,1]$ 上服从均匀分布。]

#tufted.proof[由变量替换公式，$T'(r)=p_(r)(r)$。在 $s=T(r)$ 处，
$
  p_(s)(s)=p_(r)(r) abs((dif r)/(dif s))
        =p_(r)(r)/T'(r)=1.
$
因此任意等宽输出区间具有相同概率。]

这样，我们似乎已经得到了一个使灰度均匀分布的变换。可是回到一开始那张至多只有 21 个灰度的照片，无论怎样选取 $T$，又怎么可能使 256 个灰度都出现同样多的次数呢？这里实际上用到了连续分布的假设。若某一个灰度本身就对应着相当多的像素，那么累积分布在这一点处便有一个跳跃，而与这个灰度相应的所有像素又只能一起跳到同一个新的灰度上去。下面将上述积分改写为求和，这一点就表现得更加明显了。

1. 统计每个灰度 $r_(k)$ 的像素数 $n_(k)$，并除以总像素数 $M N$，得到 $p_(k)=n_(k)/(M N)$。
2. 从最低灰度开始累计概率，得到
$
  C_(k)=sum_(j=0)^k p_(j),
$
3. 将单位区间中的累计概率放大到输出灰度轴，并量化到整数：
$
  s_(k)=round((L-1)C_(k)).
$
4. 对所有原值等于 $r_(k)$ 的像素统一赋值 $s_(k)$。由于 $C_(k)$ 单调不减，这张查找表也单调不减，不会颠倒原有灰度次序。

例如，一幅只有 8 个灰度级的图像在 $r_(0),r_(1),r_(2),r_(3)$ 上分别有 $1,1,2,4$ 个像素，其余灰度计数为 0。累计概率依次是 $1/8,2/8,4/8,8/8$。取 $L=8$ 后，四个实际出现的灰度约映射到
$
  round(7/8)=1, quad round(14/8)=2, quad round(28/8)=4, quad round(56/8)=7.
$
出现最频繁的 $r_(3)$ 占了全图一半像素，累计曲线在这里跳得最大，但这四个像素仍必须映到同一个输出灰度。均衡化不能把相同输入灰度拆成多个输出灰度，因此离散输出不可能保证每个箱计数完全相同。

多个相邻输入灰度还可能因舍入落到同一输出灰度，原直方图中的空箱也没有像素可供分配。所以离散结果通常只是“累计分布尽量接近线性”，而不是得到完美平坦的直方图。这不是算法失效，而是有限样本与量化共同造成的限制。

#figure(
  image("images/histogram-equalization.png", width: 78%, alt: "灰度直方图、累计分布与均衡化映射"),
  caption: [累计计数把拥挤的输入灰度区间映射到更宽的输出范围；离散台阶决定实际输出级。]
)

```python
def equalize_histogram(gray: np.ndarray) -> np.ndarray:
    if gray.dtype != np.uint8 or gray.ndim != 2:
        raise TypeError("expected an 8-bit grayscale image")

    hist = np.bincount(gray.ravel(), minlength=256)
    cdf = hist.cumsum()
    nonzero = np.flatnonzero(hist)
    if nonzero.size == 0:
        return gray.copy()

    cdf_min = cdf[nonzero[0]]
    denominator = gray.size - cdf_min
    if denominator == 0:
        return gray.copy()

    table = (cdf - cdf_min) * 255.0 / denominator
    table = np.clip(np.round(table), 0, 255).astype(np.uint8)
    return table[gray]

manual = equalize_histogram(gray)
opencv_result = cv2.equalizeHist(gray)
```

`hist` 中存放的是各个 $n_(k)$，因而累加所得的 `cdf` 暂时还表示像素的个数。这里比原来的式子多减去了一个 `cdf_min`。事实上，图像中实际出现的最小灰度所对应的累计个数已经大于 0，直接按比例换算，它所对应的输出也就大于 0。为了仍将它对应到黑色，我们将这一项减去，相应地，分母也要改为 `gray.size - cdf_min`。

现在若整幅图像只有一个灰度，最大与最小两个灰度根本就是同一个数，当然不可能将它同时对应到 0 与 255。程序中分母为零时直接返回副本，处理的正是这种情形。最后的 `table[gray]` 则恰好就是本文最开始写下来的 $s=T(r)$，只不过同时对所有的像素作了这次代入。

彩色图像不宜分别均衡 B、G、R 三个通道，因为三个不同映射会改变颜色比例；更稳妥的做法是转换到 YCrCb、Lab 等把亮度与色度分开的空间，只处理亮度通道后再转换回来。

== 3. 直方图规定化

均衡化由源图像自身决定映射，目标固定为近似均匀的灰度分布。如果希望医学图像采用某种便于观察的灰度比例，或者希望不同日期拍摄的图像接近同一亮度风格，“尽量均匀”就不是合适目标。直方图规定化，也称直方图匹配，允许直接给出目标直方图，或以一幅参考图像的直方图作为目标。

#tufted.definition[直方图规定化][设源灰度累计分布为 $T(r)$，目标灰度累计分布为 $G(z)$。连续情形下，规定化映射定义为
$
  z=G^(-1)(T(r)).
$
其中 $T$ 由源分布决定，$G$ 由目标分布决定，$G^(-1)$ 表示广义逆。]

公式 $z=G^(-1)(T(r))$ 不能只当作需要记忆的结论，它来自两个连续步骤。

1. 对源灰度做均衡化，令
$
  s=T(r)=integral_(0)^r p_(r)(w) dif w.
$
此时 $s$ 表示源灰度 $r$ 在源图中的累计百分位。例如 $T(r)=0.7$ 表示约 70% 的源像素不亮于 $r$。
2. 在目标分布中寻找具有相同累计百分位的灰度 $z$，要求
$
  G(z)=integral_(0)^z p_(z)(v) dif v=s.
$
若 $G$ 可逆，就有 $z=G^(-1)(s)$。代入 $s=T(r)$，最终得到 $z=G^(-1)(T(r))$。

这实际上是在保持“百分位”而不是保持灰度数值：源图中处于第 70 百分位的灰度，被送到目标分布的第 70 百分位灰度。由此也能验证输出分布。对任意 $z_(0)$，映射后像素满足 $z<=z_(0)$，等价于 $T(r)<=G(z_(0))$；而 $T(r)$ 在连续理想情形下均匀分布，所以该事件概率就是 $G(z_(0))$。输出的累计分布因而正是目标累计分布。

数字图像中必须把上述两个积分改成累计和。完整过程如下。

1. 分别统计源直方图 $n_(k)$ 与目标直方图 $m_(j)$。目标既可以是一组人为给定的计数，也可以来自参考图像；两幅图的像素总数不必相同，因为下一步会归一化。
2. 计算两条归一化累计分布
$
  T_(k)=sum_(i=0)^k n_(i)/N, quad
  G_(j)=sum_(i=0)^j m_(i)/M.
$
这里 $N$、$M$ 分别是源图和参考图的像素数。
3. 对每个源灰度 $r_(k)$，在目标累计数组中寻找累计概率最接近 $T_(k)$ 的位置：
$
  j(k)=arg min_(j) abs(G_(j)-T_(k)).
$
然后令映射表 $H(r_(k))=z_(j(k))$。
4. 用同一映射表替换源图的所有像素，得到输出 $z(x,y)=H(r(x,y))$。

例如某个源灰度的累计概率为 $T_(k)=0.63$，而目标累计数组在相邻两个灰度处分别为 0.48 和 0.70，那么应将它映射到累计概率 0.70 对应的灰度，因为 $abs(0.70-0.63)<abs(0.48-0.63)$。这里比较的是累计概率，不是直接寻找计数相同的直方图箱，也不是把相同下标的灰度彼此对应。

目标累计分布是台阶函数：某些累计值可能跨过而不精确等于 $T_(k)$，平坦区还可能让多个灰度具有同一累计值，因此普通意义下的逆函数通常不存在。实际实现采用上述最近邻规则，相当于离散广义逆。由于 $T_(k)$ 与 $G_(j)$ 都单调不减，得到的匹配位置也应保持单调，较亮的源灰度不会被映到较暗的目标百分位。

```python
def histogram_match(source: np.ndarray, reference: np.ndarray) -> np.ndarray:
    if source.dtype != np.uint8 or reference.dtype != np.uint8:
        raise TypeError("source and reference must be uint8")

    source_hist = np.bincount(source.ravel(), minlength=256)
    target_hist = np.bincount(reference.ravel(), minlength=256)
    source_cdf = np.cumsum(source_hist) / source.size
    target_cdf = np.cumsum(target_hist) / reference.size

    upper = np.searchsorted(target_cdf, source_cdf, side="left")
    upper = np.clip(upper, 0, 255)
    lower = np.maximum(upper - 1, 0)

    upper_error = np.abs(target_cdf[upper] - source_cdf)
    lower_error = np.abs(target_cdf[lower] - source_cdf)
    table = np.where(lower_error <= upper_error, lower, upper)
    return table[source].astype(np.uint8)

reference = cv2.imread("reference.png", cv2.IMREAD_GRAYSCALE)
matched = histogram_match(gray, reference)
```

#figure(
  image("images/histogram-matching-local.png", width: 84%, alt: "累计分布匹配与局部直方图分块处理"),
  caption: [左侧在相同累计概率处连接源灰度与目标灰度；右侧把图像分成局部区域，并在相邻区域映射间平滑过渡。]
)

代码先用 `searchsorted` 找到第一个满足 $G_(j)>=T_(k)$ 的上侧候选 `upper`，再把它与前一个下侧候选 `lower` 比较，选择累计误差较小者。这正对应离散公式中的 $arg min$，而不是一个与推导无关的编程技巧。最后 `table[source]` 将源灰度统一替换为对应目标灰度。

匹配仍受离散性限制：源图像像素数、目标箱概率和单调映射共同决定可达到的近似程度。一个源灰度箱中的像素不能拆开送往多个目标箱，所以输出直方图只是尽量接近目标。它也只匹配一维灰度分布，不会把参考图中的物体、边缘和空间结构复制给源图。

== 4. 局部直方图处理

同一个灰度，在阳光直射的一块白布上可能已经算是很暗的了，放到阴影中的另一块布上却可能相当亮。若希望将两块布上细小的褶皱都表现出来，先前一直默认的那件事情——同一个灰度在图像的任何地方都有相同的输出——现在反倒有些不方便了。

全局均衡化对整幅图只用一张映射表。如果图像左半边过暗、右半边过亮，两个区域的统计混在一起后，任何单一映射都可能顾此失彼。局部直方图处理改为在像素邻域或图像小块内估计分布，使增强随位置变化。

最直接的方法是对每个像素取一个滑动窗口，统计窗口直方图，并用窗口 CDF 映射中心像素。过程是：

1. 以当前像素为中心确定局部窗口，并按边界规则补齐图像边缘。
2. 统计窗口中 256 个灰度的计数，转为累计分布。
3. 在累计分布中读取中心像素对应的值，缩放到输出范围。
4. 移动窗口；高效实现会增量删除离开的列、加入新进入的列，而不是从头统计。

逐像素窗口计算昂贵，也容易在均匀区域把噪声过度拉伸。CLAHE 把图像分成小块，分别计算受限对比度的均衡映射：超过裁剪上限的直方图计数被截下并重新分配，从而限制局部斜率；随后对相邻小块的映射结果插值，减弱块边界。OpenCV 提供 `createCLAHE` 实现这一流程。#cite(<opencv-hist>)

```python
clahe = cv2.createCLAHE(
    clipLimit=2.0,
    tileGridSize=(8, 8),
)
local_equalized = clahe.apply(gray)
```

`tileGridSize` 越大表示小块越多、统计区域越小，能够适应更局部的照明变化，但样本更少，也更容易放大噪声；`clipLimit` 控制允许的局部对比度增益。参数选择应同时观察目标细节、均匀背景噪声和块状伪影，而不能只追求直方图铺满整个范围。

#tufted.remark[选择灰度增强方法][已知成像响应或希望直接控制明暗时，优先设计反相、对数、伽马或分段线性映射；只希望自动利用全局范围时可尝试均衡化；有明确参考分布时使用规定化；照明明显不均时再考虑局部方法。直方图变得更“平”并不是独立目标，增强是否成功最终取决于任务信息是否更清楚且伪影是否可接受。]

#set text(lang: "en")

#bibliography("reference.bib", style: "ieee", title: "References", full: true)
