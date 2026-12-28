#import "../../../index.typ": template, tufted
#show: template.with(
  tags: ("计算机图形学", "光线追踪"),
  title: "光线追踪（一）——射线与摄像机",
  description: "从颜色、向量与坐标系出发，建立射线、针孔摄像机和最小渲染循环。",
)

#set math.equation(numbering: "(1)")
#set math.mat(delim: "[", row-gap: 4pt, column-gap: 7pt)

= 光线追踪（一）——射线与摄像机

#tufted.full-width[
  #image("../header.jpg") 
  _Illustrated by #link("https://www.pixiv.net/users/13772078")[夜蓝星炫]（Pixiv），#link("https://www.pixiv.net/artworks/97420493")[Source]_
]

假设我们在屋内拍了一张照片，照片中恰好还拍进来了一面镜子。将相机和镜子都固定好，仅仅将镜子对面的一本书挪开，再拍一张照片，镜子所在的那一部分图像也就跟着改变了。这里有一点很值得注意，我们甚至可以将这本书放在相机的正后方。这样，即便在相机前面所能直接看到的东西中，连一样发生了变化的东西也找不出来，前后两次拍得的照片仍然可以是不同的。

当然，由光路来看，这件事情就十分自然了。由书上某一点反射出来的光先到达镜面，经过一次反射以后又恰好进入了相机。若知道了这样一条光路，沿着相反的方向，从相机经过镜面，我们亦能找到这本书。

后一种说法对于计算机作图倒是更加方便一些。事实上，从书上这一点向各个方向反射出去的光中，只有极少的一部分最后能够进入相机的孔径。反过来，我们却可以事先指定照片上的某一个位置，专门去考察同这个位置有关的那些光路。以下在光路可逆的情形下，我们就沿着这样的方向来作*光线追踪*。其中沿途随机选取散射方向，逐次估计各条路径对成像所作贡献的方法，通常称为*路径追踪*。

#tufted.remark[本系列的主要参考][
  本系列的整体组织与实现路线主要参考 Peter Shirley、Trevor David Black 和 Steve Hollasch 的开源教程 #link("https://raytracing.github.io/")[Ray Tracing in One Weekend 系列]。前三篇从基础实现出发重新推导；从第四篇开始重点参考 #link("https://raytracing.github.io/books/RayTracingTheNextWeek.html")[《Ray Tracing: The Next Week》]，并用 Rust 独立实现和复现实验结果。文中的解释、公式组织与代码结构并非原文逐句翻译。
]

= 一、光线追踪基础

== 1. 渲染方程与蒙特卡洛估计

一个表面点 $x$ 沿方向 $omega_o$ 离开的辐亮度满足渲染方程
$
  L_o(x, omega_o) = L_e(x, omega_o)
  + integral_(Omega) f_r(x, omega_i, omega_o) L_i(x, omega_i)
    abs(n dot omega_i) upright(d) omega_i .
$ <eq-rendering>

其中 $n$ 是表面的法向量，$L_e$ 表示表面本身沿所考察的方向发出的辐亮度。若这个表面恰好就是刚才的镜面，它本身并不发光，我们在镜子中所看到的那本书便只能由后面的积分项来说明了。

先单取半球 $Omega$ 上的一个方向来看。由这个方向入射的光具有辐亮度 $L_i$，其中有多少沿着我们所观察的方向反射出去，与入射方向同法向量的夹角有关，亦与表面的性质有关。式中的 $f_r$ 就是用来描述这种方向关系的双向反射分布函数。将所有入射方向的贡献加在一起，才得到了上式中的积分。

困难在于，即便为了知道其中某一个方向上的 $L_i$，我们也可能要沿着这个方向再去求另一个表面上的同样一个积分。因而以下采用蒙特卡洛（Monte Carlo）方法，从这些方向中抽取若干个 $omega_k$，以样本均值来估计这个积分。
$
  integral_(Omega) g(omega) upright(d)omega
  approx 1/N sum_(k=1)^N g(omega_k)/p(omega_k),
$
其中 $p$ 是采样概率密度。样本越多，噪声通常越小；但蒙特卡洛误差只按 $O(N^(-1/2))$ 收敛，把误差减半大约需要四倍样本。

#tufted.remark[光线追踪与路径追踪][
  经典 Whitted 光线追踪显式生成反射光、折射光与阴影光；路径追踪把式 @eq-rendering 的积分解释成随机路径上的期望。本文实现的是一个小型路径追踪器，但射线求交、摄像机和 BVH 同样适用于前者。
]

== 2. 向量、颜色与射线

三维点和向量都可以用三个实数存储，但语义不同：点表示位置，向量表示位移。若 $bold(a)=(a_x,a_y,a_z)$、$bold(b)=(b_x,b_y,b_z)$，则
$
  bold(a) dot bold(b) &= a_x b_x + a_y b_y + a_z b_z,
  & norm(bold(a)) &= sqrt(bold(a) dot bold(a)), \
  bold(a) times bold(b) &= (a_y b_z-a_z b_y, a_z b_x-a_x b_z, a_x b_y-a_y b_x).
$
点积给出夹角关系 $bold(a) dot bold(b)=norm(bold(a))norm(bold(b))cos theta$；叉积得到同时垂直于两向量的方向。归一化 $hat(bold(a))=bold(a)/norm(bold(a))$ 只改变长度，不改变方向。

颜色也可复用三分量向量，令 $bold(c)=(r,g,b)$，颜色分量约定在 $[0,1]$。线性空间中的 $0.5$ 并不等于显示器编码值的 $0.5$。本系列所有的中间计算都在线性空间完成，只有写出文件前才做一次编码；否则材质的乘性衰减、路径能量与像素平均都会在错误尺度上进行。简单教程常用 gamma 2 近似，在输出前计算
$
  c_("display") = sqrt(max(c_("linear"),0)).
$

#tufted.definition[射线][
  给定起点 $bold(O)$ 和方向 $bold(d) != bold(0)$，射线是参数曲线
  $
    bold(r)(t)=bold(O)+t bold(d), quad t >= 0.
  $
  $t$ 不是距离，除非 $bold(d)$ 已归一化；但求交算法通常不要求单位方向。
]

#figure(
  image("images/ray-parameter.png"),
  caption: [射线参数 $t$ 与起点、方向的关系],
) <fig-ray-parameter>

在 @fig-ray-parameter 中，若允许 $t$ 取任意实数，那么同一个表达式实际上给出了一整条直线。这里既然已经指定了从 $bold(O)$ 出发沿 $bold(d)$ 所指的方向前进，便只取 $t >= 0$ 的那一部分。

有时我们会很自然地将 $t$ 称为交点到出发点的距离。仔细看一下上式就知道，真正走过的距离还要将 $t$ 乘以方向向量的模。只有事先将 $bold(d)$ 单位化以后，二者在数值上才是相等的。

Rust 中只需保存两个向量，并实现沿射线取点：

```rust
#[derive(Clone, Copy, Debug)]
pub struct Ray {
    pub origin: Point3,
    pub direction: Vec3,
}

impl Ray {
    pub fn at(self, t: f64) -> Point3 {
        self.origin + t * self.direction
    }
}
```

= 二、射线与摄像机

在上面的讨论中，我们似乎一直都知道一条射线从哪里出发，又沿着什么方向传播。可是最后需要写进图像文件中的，却是第几行、第几列上的一个颜色。为了将这两件事情联系起来，我们先来考虑成像中最简单的一种情形，即所有进入相机的光线都要通过同一个点。

== 1. 针孔摄像机

先看一个位于原点、朝 $-z$ 方向观察的摄像机。设视口高度为 $h$、宽高比为 $a$，则视口宽度为 $a h$。若视口左下角为 $bold(Q)$，水平边向量为 $bold(H)$，竖直边向量为 $bold(V)$，归一化像素坐标为 $(s,t) in [0,1]^2$，那么穿过视口采样点的射线为
$
  bold(r)_(s,t)(lambda)=bold(O)+lambda(bold(Q)+s bold(H)+t bold(V)-bold(O)).
$

为了任意摆放摄像机，给定观察位置 $bold(P)$、目标点 $bold(T)$ 与参考上方向 $bold(v)_("up")$，构造右手正交基
$
  bold(w) &= frac(bold(P)-bold(T), norm(bold(P)-bold(T))), \
  bold(u) &= frac(bold(v)_("up") times bold(w), norm(bold(v)_("up") times bold(w))), \
  bold(v) &= bold(w) times bold(u).
$ <eq-camera-basis>
这里 $-bold(w)$ 是观察方向，$bold(u)$ 向右，$bold(v)$ 向上。垂直视场角为 $theta$、焦平面距离为 $d$ 时，视口高度与宽度分别是
$
  h=2d tan(theta/2), quad w_("viewport")=a h.
$

#figure(
  image("images/ray-camera.png"),
  caption: [针孔摄像机从视点穿过成像平面采样场景],
) <fig-ray-camera>

#tufted.theorem[摄像机基的正交性][
  只要参考上方向不与观察方向平行，式 @eq-camera-basis 得到的 $bold(u),bold(v),bold(w)$ 两两正交且均为单位向量。
]

#tufted.proof[
  叉积 $bold(v)_("up") times bold(w)$ 同时垂直于两个操作数，归一化后得到单位向量 $bold(u)$。又因 $bold(u) perp bold(w)$，所以 $bold(w) times bold(u)$ 的长度为 $1$，且垂直于两者。由叉积顺序可知三者保持右手定向。
]

== 2. 像素采样与抗锯齿

若一条斜着的黑白分界线恰好穿过一个像素，只取中心一点，算得的结果只能是全黑或全白。可是，若黑色恰好占了这个像素所对应面积的一半，我们显然更希望得到一个介于二者之间的值。于是又遇到了一个求平均的问题。

若每个像素只在中心发射一条射线，物体边缘会出现阶梯。像素其实覆盖一个小面积，正确的像素值是该区域上辐亮度的积分。最简单的办法是在像素内加入均匀随机扰动：

```rust
let u = (x as f64 + rng.f64()) / (width - 1) as f64;
let v = (y as f64 + rng.f64()) / (height - 1) as f64;
color += ray_color(&camera.ray(u, v, &mut rng), world, depth, &mut rng);
```

累加 $N$ 个样本后一定要先除以 $N$，再做 gamma 编码。忽略这一步会让颜色迅速饱和：

```rust
let scale = 1.0 / samples as f64;
let encode = |c: f64| {
    (256.0 * (scale * c).sqrt().clamp(0.0, 0.999)) as u8
};
```

#tufted.remark[为什么把 $t_("min")$ 设为一个小正数？][
  后续反弹射线从浮点计算得到的表面点出发。若接受 $t=0$ 附近的交点，它可能立即再次命中原表面，产生“阴影痤疮”。小型渲染器常用 $t_("min")=0.001$ 回避问题；更严谨的实现会按浮点误差和表面尺度偏移射线原点。
]

= 三、程序实现

== 1. 最小渲染循环

暂时没有物体时，可以用射线方向生成天空渐变。这一步用到单线性插值：给定两个端点值 $p_0,p_1$ 与权重 $alpha in [0,1]$，插值点为
$
  p(alpha)=(1-alpha)p_0+alpha p_1.
$

#figure(
  image("images/linear-interpolation.png"),
  caption: [单线性插值把线段按权重分割],
) <fig-linear-interpolation>

当 $alpha=0$ 时，上式中只剩下 $p_0$，而当 $alpha=1$ 时，便只剩下 $p_1$。这样，只要找到一个随观察方向而变化的、取值在 0 与 1 之间的量，就可以使天空的颜色逐渐由白色过渡到蓝色。

联想到将射线方向单位化以后，它在 $y$ 轴上的分量恰好介于 $-1$ 与 1 之间。将这一分量加上 1 再除以 2，令 $alpha=(hat(d)_y+1)/2$，就得到了我们所需要的量。于是有
$
  bold(C)(bold(d))=(1-alpha)(1,1,1)+alpha(0.5,0.7,1.0).
$

#figure(
  image("images/sky.png"),
  caption: [Rust 阶段程序输出的渐变蓝天],
) <fig-gradient-sky>

图 @fig-gradient-sky 是配套工程 `stages` 二进制程序生成的实际结果，而不是装饰性封面。它同时验证了摄像机射线方向、线性插值和 PPM 写出流程；在加入任何物体之前，先得到这幅图有助于把几何错误与图像输出错误分开。

到这里我们还没有在场景中放入任何一个物体，竟也已经可以得到一幅图像了。程序中逐行取出像素，在每个像素内取若干个样本，由相机产生相应的射线，再将所得的线性颜色累加、平均，最后编码写入文件。这里同场景有关的事情，暂时只是在白色和蓝色之间作一次插值。下一篇加入球体以后，前面颇费了一番功夫才建立起来的像素与射线的对应关系，仍可以照原样使用。

== 2. 同一条射线能否有不同的方向向量？

现在将射线的方向向量乘以 2。若仍将原来的 $t$ 代入射线方程，所得的那个点到出发点的距离也就增大了一倍。可是将所有这些点合在一起，所得到的射线却丝毫没有改变。事实上，原来在 $t$ 处的点，现在只要将参数取为 $t/2$ 就又找到了。

这样，倘若同一个物体在两次计算中分别给出了 4 和 2 这两个求交参数，单凭这两个数还很难说哪一次的交点更近。沿着*同一条参数化的射线*比较各个物体所得的 $t$ 才是方便的。若事先给定了参数区间，改变方向向量的长度时，两个端点亦须作相应的换算。

因此求交时可以保留未归一化的方向向量，但若要由点积直接得到夹角的余弦，就得先将向量归一化。构造相机坐标系时还要用到叉积，若上方向恰好平行于观察方向，叉积为零，也就无从归一化了。

再来看颜色。向量的逐分量乘法与点积有不同的用途，前者可以分别处理三个通道，后者得到的却只是一个数。累加各个样本时可以按下标访问这些分量，在线性空间中求平均以后再作 gamma 编码。若想比较两种写法所得的画面，不妨将随机数生成器显式传入，固定种子并保持取样次序相同。

配套 Rust 工程中的 `vec3.rs`、`ray.rs`、`camera.rs` 与 `main.rs` 实现了本篇全部结构。第二篇将在此基础上加入几何求交、材质散射与薄透镜景深。
