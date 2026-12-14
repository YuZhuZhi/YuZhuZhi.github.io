#import "../../../index.typ": template, tufted
#show: template.with(
  tags: ("力学", "理论力学"),
  title: "理论力学(2)——引力与开普勒定律",
  description: "理论力学(2)——引力与开普勒定律。转载自 SYSUCoursesNotes，保留原文内容与推导。",
)

= 理论力学(2)——引力与开普勒定律

高中所学的引力，在定量分析上依然局限于匀速圆周运动，因此本文旨在突破这样一个限制。本文将运用理论力学知识，从理论力学的角度推导_开普勒三大定律_。

#line(length: 100%)

== 一、万有引力定律

假想这样一个力场：存在_唯一一个_中心质点$M$，使得等势面均为以这个中心为球心的同心球；任意一个处于力场中的非中心质点$m$(不会干扰等势面)，总会受到指向中心质点的力$bold(F)$(将这个力称为_引力_)。

以上即为假定出的引力场。假设$M,m$中任一者为$0$，那么力$bold(F)$显然也会为$0$。因此这个相互作用力的大小_正比于_$M,m$的任意次幂的乘积。同时，根据对称性，我们亦能够假定$m$为中心质点，但$bold(F)$依旧不会改变，因此$M,m$的_幂应当相等_。而引力场强度$bold(E)=frac(bold(F), m)$，它的大小应当_仅与中心质点$M$相关_而与$m$无关，于是我们推知在$bold(F)$的表达式中$m$的_幂次为$1$_。所以，$F$正比于$M,m$的乘积。

又根据对称性，引力线也应当仅由$M$产生，_指向球心且均匀散布于空间中_。引力的大小又与通过单位面积的引力线数成正比，因此任意等势面上的引力大小_反比于_等势面面积，即：

$
F prop frac(1, 4 pi r^2)
$

$r$表示$M,m$的距离。又因为引力大小正比于$M,m$的乘积，因此有：

$
F=frac(k M m, 4 pi r^2)
$

式中$k$为比例系数。令$frac(k, 4 pi)=G$，并考虑到方向问题，就能得到万有引力定律：

#tufted.theorem[万有引力定律][
  $
  bold(F)=-frac(G M m, r^3)bold(r)
  $

  $bold(r)$表示径矢，由中心质点指向非中心质点，前置负号表示方向相反。
]

由上述可知，场强大小也反比于等势面面积，因此无穷远处的引力势能为$0$。任意一个等势面处的势能大小为：

$
U(r)= ∫ _(+ infinity)^(r)frac(G M m, r^2)d r=G M m[ -frac(1, r) ]_(+ infinity)^(r)=-frac(G M m, r)
$

#line(length: 100%)

== 二、开普勒第二定律

推导开普勒第一定律的时候运用开普勒第二定律的内容会更加简便，因此先推导_开普勒第二定律_。

首先选择坐标系。在引力作用下质点只能在一个平面内运动：因为两条相交直线——切向速度、径向速度所在直线——确定一个平面，而加速度必然在这个平面中，因此不可能存在无扰情况下质点在三维空间中乱跑的可能性。而对于一个平面曲线运动，最好的方法是分解为径向与切向研究，因此我们应当选择_极坐标系_。

此时，质点的径向速度表示为$v_n=dot(r)$，而切向速度表示为$v_ tau =r dot(phi)$。这两个方向_互相垂直_，因此根据勾股定理可得合速度为：

$
v=sqrt(v_n^2+v_ tau ^2)=sqrt(dot(r)^2+r^2dot(phi)^2)
$

列出_拉格朗日函数_如下：

$
L=frac(1, 2)m(r^2dot(phi)^2+dot(r)^2)-U(r)
$

在这个拉格朗日函数中不存在变量$phi$，像这样不显含在函数中的广义坐标被称为_循环坐标_。根据拉格朗日方程：

$
frac(d, d t)frac(partial L, partial dot(phi)) =frac(partial L, partial phi)
$

方程右边显然会等于$0$。于是进一步可以推得，$frac(partial L, partial dot(phi))$项为常数。代入上述所求拉格朗日函数，即得：

$
frac(partial L, partial dot(phi))=m r^2dot(phi) =text("const.")
$

也就是说，在某一质点围绕中心质点运动时，$m r^2dot(phi)$是一个_守恒量_。将其稍作变换：

$
m r^2dot(phi) =m dot r dot(phi) dot r=m dot frac(v_ tau, v)v dot r=m v dot r dot sin angle l bold(v),bold(r) angle r =bold(r) times (m bold(v))
$

也就是说，它是_径矢与动量的矢量积_，与力矩有着异曲同工之妙，因此它被称为_动量矩_(务必注意的是，最后两个连等式为矢量式，并不完全等价于前面几个连等式)。同时，它与角度亦有着深度关联，因此也被称为_角动量_。我们用符号$bold(M)$来表示：

$
bold(M)=bold(r) times bold(p)=bold(r) times (m bold(v)) quad , quad M=m r^2dot(phi)
$

#tufted.proof(title: [开普勒第二定律的推导])[
  从角动量守恒即可推出开普勒第二定律。考虑一个时间微元$d t$，这段时间内角度变化了$d phi$，径矢大小不变。将径矢扫过的面积看做扇形，则质点运动的元弧长即为$r d phi$，元面积大小即为$d S=frac(1, 2)r^2d phi$。将面积除以时间，即可得到一个“_面积速度_”：

  $
  frac(d S, d t)=frac(1, 2)r^2frac(d phi, d t)=frac(1, 2)r^2dot(phi)
  $
]

#tufted.theorem[开普勒第二定律][
  对比之前所得守恒量，即可得知面积速度也为常量，因此只要稍作一点积分，就能知道_相同时间内径矢扫过的面积总是相同_了。这便是_开普勒第二定律_。
]

#line(length: 100%)

== 三、开普勒第一定律

开始这一部分之前，让我们先推导一下理论力学常用的运动轨迹求解方法。

在一个机械能守恒系统中，假设速度、势能都仅与同一个笛卡尔坐标$x$相关，那么可列出下式：

$
E=frac(1, 2)m dot(x)^2+U(x)=text("const.")
$

于是有：

$
dot(x)=frac(d x, d t)=sqrt(frac(2, m)( E-U(x) ))
$

只需解出这个微分方程，即可得到轨迹方程(含时)。那么现在开始推导开普勒第一定律。在中心质点与运动质点组成的系统中，_机械能守恒_，因此：

$
E=frac(1, 2)m(r^2dot(phi)^2+dot(r)^2)-frac(G M m, r)=text("const.")
$

但这时却发现式中包含两个广义坐标$r, phi$，因此需要消去其中一个变量。联想到上面所得_角动量守恒_$M=m r^2dot(phi)$，思路就来了：将$dot(phi)$化为包含$r$的式子即可。

由于能量守恒式中已经出现表示中心质点$M$的字母，因此在这里改用$P=m r^2dot(phi)$表示。易得:

$
dot(phi) =frac(d phi, d t)=frac(P, m r^2) quad , quad d t=frac(m r^2, P)d phi
$

代入能量守恒式中：

$
E=frac(1, 2)m dot(r)^2+frac(P^2, 2m r^2)-frac(G M m, r)
$

#tufted.remark[有效势能][
  其中我们看到，与$r$有关的项变成了$frac(P^2, 2m r^2)-frac(G M m, r)$，而这正是势能的特点——仅与坐标有关。而上述能量守恒式中只剩下一个变量$r$，于是问题转化为运动质点在_径矢方向上的一维运动_。这样我们可以等效地规定一个有效势能$U_(upright("eff."))(r)=frac(P^2, 2m r^2)-frac(G M m, r)$，其中$frac(P^2, 2m r^2)$称为离心势能。当然这些只是一个补充说明，之于本问题而言尚且没有太大作用。
]

于是：

$
dot(r)&=frac(d r, d t)=sqrt(-frac(P^2, m^2)frac(1, r^2)+2G M frac(1, r)+frac(2E, m)) \ 
 & arrow.r.double d phi =frac(P, m r^2sqrt(-frac(P^2, m^2)frac(1, r^2)+2G M frac(1, r)+frac(2E, m)))d r \ 
 & arrow.r.double d phi =frac(1, r^2sqrt(-frac(1, r^2)+frac(2G M m^2, P^2)frac(1, r)+frac(2m E, P^2)))d r
$

选取合适条件使得积分常数为$0$。积分可得：

$
r=frac(frac(P^2, G M m^2), 1+sqrt(frac(2m P^2, G^2M^2m^4)E+1) cos phi)
$

#tufted.proof(title: [轨道方程中的积分])[
  这个积分稍微有些复杂，在这里稍作演示：
  首先观察式子，发现有$frac(1, r)$的同构。运用第一类换元积分法，设$u=frac(1, r)$，则$d u=-frac(1, r^2)d r$，代入得：
  $
  d phi =-frac(1, sqrt(-u^2+frac(2G M m^2, P^2)u+frac(2m E, P^2)))d u
  $
  遇到分式与根号，立即应当想到使用三角换元。但根号内是二次式难以凑出三角式。因此首先对二次式进行操作即配方：
  $
  -u^2+frac(2G M m^2, P^2)u+frac(2m E, P^2)=-(u-Q)^2+K
  $
  其中$Q=frac(G M m^2, P^2),K=frac(G^2M^2m^4, P^4)+frac(2m E, P^2)$，那么可以将$d phi$改写为$d phi =-frac(1, sqrt(-(u-Q)^2+K))d u$。
  接下来就是常规的三角换元了。运用第二类换元积分法，令$u-Q=sqrt K cos omega$，于是:
  $
  d u=-sqrt K sin omega dot d omega quad , quad omega =arccos frac(u-Q, sqrt K)
  $
  $
  arrow.r.double d phi =-frac(-sqrt K sin omega, sqrt(K sin^2 omega))d omega =d omega
  $
  积分并令积分常数为$0$，得到：
  $
  phi = omega =arccos frac(u-Q, sqrt K) arrow.r.double u=frac(1, r)=sqrt K cos phi +Q
  $
  $
  arrow.r.double r=frac(1, sqrt K cos phi +Q)=frac(frac(1, Q), 1+frac(sqrt K, Q) cos phi)=frac(frac(P^2, G M m^2), 1+sqrt(frac(2m P^2, G^2M^2m^4)E+1) cos phi)
  $
  这样就完成了积分。
]
#tufted.remark[轨道方程的等价形式][
  另外，在一些参考书中，例如朗道《力学》，由于选取表达形式不同，得到的结果表达也不同。譬如说，严格遵照角动量的表达符号$M=m r^2dot(phi)$，并且势能场表述为$U(r)=-frac(alpha, r)$，那么得到的结果为：
  $
  phi =arccos frac(frac(M, r)-frac(m alpha, M), sqrt(2m E+frac(m^2 alpha ^2, M^2)))
  $
  事实上是完全等价的。
]

#tufted.corollary[轨道形状与机械能][
  对比_圆锥曲线的极坐标方程_$r=frac(e p, 1+e cos phi)$可知，两者有着完全一致的形式。因此在引力场中，运动质点轨道的_离心率_$e=sqrt(frac(2m P^2, G^2M^2m^4)E+1)$，_通径半长_为$e p=frac(P^2, G M m^2)$。观察离心率我们发现，$frac(2m P^2, G^2M^2m^4)$项必然为正数，因此_运动轨迹的形状就由能量$E$的符号决定_。规律如下：

  + 若$E<0$，那么$e<1$，轨迹为_椭圆_。
  + 若$E=0$，那么$e=1$，轨迹为_抛物线_。
  + 若$E>0$，那么$e>1$，轨迹为_双曲线_。

  这在竞赛中是常用的结论。
]

另外，使得积分常数为$0$的条件是中心质点位置为极点。由此便证得开普勒第一定律。

#line(length: 100%)

== 四、开普勒第三定律

由于求导法则，可以知道_当拉格朗日函数乘以一个常数时，运动方程不变_。当拉格朗日函数中的势能项$U(q)$是关于坐标的_齐次函数_，即$U( alpha q)= alpha ^k U(q)$时，再令坐标与时间进行_伸缩变换_：

$
q arrow r alpha q , t arrow r beta t
$

那么速度会发生变换$v arrow r frac(alpha, beta)v$，动能发生变换$T arrow r frac(alpha ^2, beta ^2)T$。于是拉格朗日函数发生变换：

$
L=T-U arrow r frac(alpha ^2, beta ^2)T- alpha ^k U(q)
$

因此，要想使运动方程不变，就需要符合条件$frac(alpha ^2, beta ^2)= alpha ^k$，即：

$
beta = alpha ^(1-frac(k, 2))
$

这样做的物理意义，是将运动轨迹做了一次_相似变换_，即改变值就能得到一系列几何相似的运动轨迹。由此可得：相似而不同轨迹上相应两点，其运动轨迹线度之比与运动时间之比符合关系式：

$
frac(t', t)=( frac(l', l) )^(1-frac(k, 2))
$

这被称为_力学相似性_。在引力场中，势能表达式为$U(r)=-frac(G M m, r)$，则$k=-1$。取一个周期来看，此时的运动轨迹线度之比即为椭圆轨道的半长轴之比，由此即可推出开普勒第三定律：

#tufted.theorem[开普勒第三定律][
  $
  ( frac(T', T) )^(2)=( frac(a', a) )^(3)
  $
]

不妨再看看其他例子。在重力场中，$U(y)=m g y , k=1$，则：

$
frac(T', T)=sqrt(frac(y', y))
$

是符合经典运动学所得结果的。在弹簧系统简谐运动中，$U(x)=frac(1, 2) kappa x^2 , k=2$，于是：

$
frac(T', T)=( {frac(x', x)} )^0=1
$

可以得到_简谐运动的周期是与振幅无关的_。这一结论也会在后续的文章中得到体现。
