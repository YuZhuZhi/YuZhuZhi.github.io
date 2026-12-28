#import "../../../index.typ": template, tufted
#show: template.with(
  tags: ("电磁学",),
  title: "磁场中带电粒子运动轨迹的动力学解",
  description: "磁场中带电粒子运动轨迹的动力学解。转载自 SYSUCoursesNotes，保留原文内容与推导。",
)

= 磁场中带电粒子运动轨迹的动力学解

在高中阶段，我们粗浅地认识到，带电粒子在磁场中运动受到_洛伦兹力_，其在任意时刻总与速度方向垂直，由此得出其将做_匀速圆周运动_的结论。但我们不应满足于此：我们应当实实在在地列出运动方程，从而真正地论证其真实性。

不失一般性，我们做出如下前提假设：

+ 粒子的初始位置，即为所建立笛卡尔坐标系原点，粒子的质量与电量为$m,q$；
+ 所考虑的运动情形，将不仅仅局限于一个平面内；也即，我们将直接考虑三维空间中的运动；
+ 磁场$bold(B)$的方向即为$z$轴的_负方向_；
+ 粒子初速度在垂直于$z$轴的平面上的投影的方向，即为$x$轴正方向；
+ 除洛伦兹力外，对粒子始终施加一个_不变_的外力$bold(F)$，三个方向的分量分别是：$bold(F)_(x),bold(F)_(y),bold(F)_(z)$，并在图示中省略标注。

由此可以绘出初始状态如图所示：

#figure(image("imgs/figure-01.png", alt: "磁场中带电粒子运动轨迹的动力学解插图 1"), caption: none)

并分别绘出任意时刻状态示意，以及$x O y,y O z,x O z$平面投影如图：

#figure(image("imgs/figure-02.png", alt: "任意时刻示意"), caption: [任意时刻示意])

#figure(image("imgs/figure-03.png", alt: "xOy平面投影示意"), caption: [xOy平面投影示意])

#figure(image("imgs/figure-04.png", alt: "yOz平面投影"), caption: [yOz平面投影])

#figure(image("imgs/figure-05.png", alt: "xOz平面投影"), caption: [xOz平面投影])

假如粒子不受外力，那么根据$x O y$平面投影示意图容易看出，在不同的方向上，洛伦兹力的分量分别与坐标轴正方向同向或异向，因此运动方程组中不同的方向上会有正负号的差异。而$z$方向的速度分量不会贡献洛伦兹力，洛伦兹力同样在$z$方向上没有分量。因此在不考虑外力的情况下我们能够列出：

$
cases(
 m dot(v)_x=-q B v_y, 
 m dot(v)_y=q B v_x, 
 m dot(v)_z=0
)
$

考虑了外力之后，只需在每个方程的右边添加修正项即可：

$
cases(
 m dot(v)_x=-q B v_y+F_x, 
 m dot(v)_y=q B v_x+F_y, 
 m dot(v)_z=F_z
)
$

而初始条件为：

$
cases(
 v_x(0)=v_(x 0) quad : , quad : x(0)=0, 
 v_y(0)=0 : , : y(0)=0, 
 v_z(0)=v_(z 0) : , : z(0)=0
)
$

$z$方向上的运动方程仅与其自身有关，容易看出来它就是一个_匀加速直线运动_，立即可以写出速度函数为$v_z=v_(z 0)+frac(F_z, m)t$。积分后得到路径函数$z=v_(z 0)t+frac(F_z, 2m)t^2$。

于是我们将重点放在方程组的前两个方程上即可：

$
cases(
 m dot(v)_x=-q B v_y+F_x, 
 m dot(v)_y=q B v_x+F_y
)
$

#tufted.remark[采用拉普拉斯变换的原因][
  这是一个微分方程组，从形式而论属于二阶微分方程组，一般解法是借用特征根方程。不过在这里我们使用拉普拉斯变换来解，从而在一开始就运用初始条件、并无需判断特征根的个数，减少计算的麻烦。对上述方程组施行拉普拉斯变换得：
]
$
cases(
 m(p bar(v)_x-v_(x 0))=-q B bar(v)_y+frac(F_x, p), 
 m p bar(v)_y=q bar(v)_x+frac(F_y, p)
)
$
从其中消去$bar(v)_y$，转化为关于$bar(v)_x$的一次方程，并合并同类项：
$
m p^2bar(v)_x-m p v_(x 0)=-frac(q^2B^2bar(v)_x, m)-frac(q B F_y, m p)+F_x
$
$
arrow.r.double (m^2p^2+q^2B^2)p bar(v)_x=m^2p^2v_(x 0)+m F_x p-q B F_y
$
解得：
$
bar(v)_x=frac(( v_(x 0)+frac(F_y, q B) )p, frac(q^2B^2, m^2)+p^2)+frac(frac(F_x, m), frac(q^2B^2, m^2)+p^2)+frac(frac(F_y, q B), p)
$
施行拉普拉斯逆变换得到：
$
v_x=( v_(x 0)+frac(F_y, q B) )cos( frac(q B, m)t )+frac(F_x, q B)sin( frac(q B, m)t )-frac(F_y, q B)
$
求导后得：
$
dot(v)_x=-( frac(q B v_(x 0), m)+frac(F_y, m) )sin( frac(q B, m)t )+frac(F_x, m)cos( frac(q B, m)t )
$
于是根据第一个方程$v_y=-frac(m, q B)dot(v)_x+frac(F_x, q B)$：
$
v_y=( v_(x 0)+frac(F_y, q B) )sin( frac(q B, m)t )-frac(F_x, q B)cos( frac(q B, m)t )+frac(F_x, q B)
$

对$v_x,v_y$分别积一次分即得$x,y$的参数方程：

$
x=( frac(m v_(x 0), q B)+frac(m F_y, q^2B^2) )sin( frac(q B, m)t )-frac(m F_x, q^2B^2)cos( frac(q B, m)t )-frac(F_y, q B)t+frac(m F_x, q^2B^2)
$

$
y=-( frac(m v_(x 0), q B)+frac(m F_y, q^2B^2) )cos( frac(q B, m)t )-frac(m F_x, q^2B^2)sin( frac(q B, m)t )+frac(F_x, q B)t+( frac(m v_(x 0), q B)+frac(m F_y, q^2B^2) )
$

以及$z$的参数方程：

$
z=v_(z 0)t+frac(F_z, 2m)t^2
$

由此展开对不同情况的讨论。

#line(length: 100%)

== 一、有初速度、无外力作用

即$F_x=F_y=F_z=0$。于是可以将$x,y,z$的参数方程化简为：

$
cases(
 x=( frac(m v_(x 0), q B) )sin( frac(q B, m)t ), 
 y=-( frac(m v_(x 0), q B) )cos( frac(q B, m)t )+( frac(m v_(x 0), q B) ), 
 z=v_(z 0)t
)
$

在$x O y$平面中，不难发现$x,y$是_圆的参数方程_，即$x^2+( y-frac(m v_(x 0), q B) )^2=( frac(m v_(x 0), q B) )^2$。其_旋转半径_为$R= frac(m v_(x 0), q B)$，_旋转中心_为$( 0 ,frac(m v_(x 0), q B) )$，_圆频率_(_角速度_)为$omega =frac(q B, m)$，_周期_为$T=frac(2 pi, omega)=frac(2 pi m, q B)$。这就是中学阶段熟知的无外力作用下带电粒子在磁场中做匀速圆周运动的结论。

而考虑了$z$方向的运动后，可以看出粒子运动轨迹的圆心(确切而言，是粒子运动轨迹上任一点的曲率圆的圆心)将沿$z$轴匀速直线运动。这样的轨迹，我们称之为_等距螺旋线_。

#line(length: 100%)

== 二、无初速度、恒定外力作用

简便起见，假设外力仅沿$x$正方向，那么$x,y$的参数方程可以改写为：

$
cases(
 x=-frac(m F_x, q^2B^2)cos( frac(q B, m)t )+frac(m F_x, q^2B^2), 
 y=-frac(m F_x, q^2B^2)sin( frac(q B, m)t )+frac(F_x, q B)t, 
)
$

如果熟悉参数方程，容易看出这是一个_摆线_。不过我们可以从物理运动学的角度来分析。我们知道，运动具有可分解性，因此这个运动可以看做是_圆周运动_$cases(
 x=-frac(m F_x, q^2B^2)cos( frac(q B, m)t )+frac(m F_x, q^2B^2), 
 y=-frac(m F_x, q^2B^2)sin( frac(q B, m)t )+frac(F_x, q B)t, 
)$_与$y$方向上的匀速直线运动_$frac(F_x, q B)t$的叠加。这也就说明了：粒子的基本运动形式依然是圆周运动，但它所做圆周运动的圆心却以速度$frac(F_x, q B)$沿$y$轴前进。

轨迹如下图所示：

#figure(image("imgs/figure-06.png", alt: "磁场中带电粒子运动轨迹的动力学解插图 6"), caption: none)

而如果外力还具有$y$方向的分量，那么参数方程改写为：

$
cases(
 x=( frac(m F_y, q^2B^2) )sin( frac(q B, m)t )-frac(m F_x, q^2B^2)cos( frac(q B, m)t )-frac(F_y, q B)t+frac(m F_x, q^2B^2), 
 y=-(frac(m F_y, q^2B^2) )cos( frac(q B, m)t )-frac(m F_x, q^2B^2)sin( frac(q B, m)t )+frac(F_x, q B)t+( frac(m F_y, q^2B^2) ), 
)
$

就会使轨迹图像_向$x$方向拉伸_，如图所示：

#figure(image("imgs/figure-07.png", alt: "磁场中带电粒子运动轨迹的动力学解插图 7"), caption: none)

容易看出，轨迹将以直线$y=-frac(F_(x), F_(y))x$为界，形成类似于摆线的形状。

#line(length: 100%)

== 三、有初速度、恒定外力作用

此时参数方程组即为原原本本的状态：

$
cases(
 x=( frac(m v_(x 0), q B)+frac(m F_y, q^2B^2) )sin( frac(q B, m)t )-frac(m F_x, q^2B^2)cos( frac(q B, m)t )-frac(F_y, q B)t+frac(m F_x, q^2B^2), 
 y=-( frac(m v_(x 0), q B)+frac(m F_y, q^2B^2) )cos( frac(q B, m)t )-frac(m F_x, q^2B^2)sin( frac(q B, m)t )+frac(F_x, q B)t+( frac(m v_(x 0), q B)+frac(m F_y, q^2B^2) ), 
 z=v_(z 0)t+frac(F_z, 2m)t^2
)
$

由于$z$方向的运动是如此地遗世独立，简便起见我们只需看$x O y$平面上轨迹的投影即可。轨迹如图：

#figure(image("imgs/figure-08.png", alt: "磁场中带电粒子运动轨迹的动力学解插图 8"), caption: none)

#figure(image("imgs/figure-09.png", alt: "磁场中带电粒子运动轨迹的动力学解插图 9"), caption: none)

当$v_(x 0)$逐渐增大，“圆周运动”的半径也会逐渐增大。而这样的曲线，叫做_次摆线_。

另附：

#link("https://www.desmos.com/calculator/zoop9p8nez?lang=zh-CN")[自行调整参数观察轨迹]
