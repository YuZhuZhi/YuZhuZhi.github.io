#import "../../../index.typ": template, tufted
#show: template.with(
  tags: ("力学",),
  title: "简谐运动及振动的动力学解",
  description: "简谐运动及振动的动力学解。转载自 SYSUCoursesNotes，保留原文内容与推导。",
)

= 简谐运动及振动的动力学解

在高中的教材中，关于振动方程的推导是一笔带过，直接给出$x=A sin( omega t+ phi )$。当然这也怪不得教材；毕竟此类运动的原始方程就是多阶的微分方程，在数学水平不足的情况下也无法推导。但在这里笔者假定读者已具有一定的数学水平，由此展开（多种）振动方程的推导与讨论。

首先补充说明：_振子_，指的是做简谐运动的质点。本文中的振子皆为_弹簧振子_。所谓_阻尼_，指的是这样的一种力：它与速度的大小成正比，且方向与速度方向相反。势能以$U$表示，动能以$T$表示。

其次做出约定：在本文中，振子的质量为$m$；弹簧的_倔强系数_(也就是劲度系数)为$k$；_阻尼系数_为$zeta$；恒定外力的大小为$F$。弹簧的_平衡位置_即为初始位置、坐标原点(请注意是弹簧的平衡位置，也就是说即使在有外力的情况下坐标原点依然是弹簧未变化时的位置，这样坐标$x$同时指代了弹簧的伸长量)，振子具有初速度$v_0$。

#line(length: 100%)

== 一、基本知识

#tufted.theorem[无阻尼自由振动的机械能守恒][
  在没有阻尼、没有外力的弹簧振子系统中，振子具有的弹性势能$U=frac(1, 2)k x^2$，动能$T=frac(1, 2)m v^2$。系统能量守恒的严格条件是：系统的外力和非保守内力做功和为零。显然在弹簧振子系统中既无外力、也没有非保守内力，显然势能与动能之和为定值：

  $
  E=frac(1, 2)k x^2+frac(1, 2)m v^2=text("const.")
  $
]

其中，速度$v$能够改写为$v=frac(d x, d t)=dot(x)$，因此上式又能写为：

$
2E=k x^2+m dot(x)^2=text("const.")
$

我们想到$sin^2 theta +cos^2 theta =1$，且$sin theta ,cos theta$间存在导数互化的关系，而且非常巧的是上式中的平方操作使我们不需要考虑求导后产生的正负问题。由此即可猜想能够通过改写$theta$的形式使$x$关于$t$的某个复合函数$x=A sin theta , theta = theta (t)$符合$2E=k x^2+m dot(x)^2=text("const.")$。我们将$x=A sin theta$代入(注意复合函数求导法则)：

$
2E=k A^2sin^2 theta +m A^2dot(theta)^2cos^2 theta =text("const.")
$

要想使上式为常数，$sin^2 theta ,cos^2 theta$前的系数必然相等：

$
k A^2=m A^2dot(theta)^2 quad arrow.r.double quad dot(theta)^2=frac(k, m) quad arrow.r.double quad dot(theta)=sqrt frac(k, m)
$

积分一次即得$theta =sqrt frac(k, m)t+ phi$。若记$omega =sqrt frac(k, m)$，这样我们就通过猜想得到了$x=A sin( omega t+ phi )$。

容易看出简谐运动的_圆频率_(在上篇《磁场中带电粒子运动轨迹的动力学解》中同样出现了_圆频率_这个词，至于为什么它被称作如此，将在后续篇幅中揭晓)为$omega =sqrt frac(k, m)$，周期为$T=frac(2 pi, omega)=2 pi sqrt frac(m, k)$。

此时，代入$x=A sin( omega t+ phi )$及$dot(x)= omega A cos( omega t+ phi )$，得到：

$
E=frac(1, 2)m omega ^2A^2=frac(1, 2)k A^2
$

也就是说，_系统的总能量与振幅有关、而与周期无关_，这在《引力与开普勒定律》中的最后一节也已用_力学相似性_证明过。

至此，便是我们高中阶段所常用的结论了。以下我们进入进阶，尝试从运动方程入手实实在在地证明简谐运动方程的正确性。

#line(length: 100%)

== 二、恒定外力、无阻尼

在这个情况下，列出牛顿第二定律方程为$m a=-k x+F$。显然针对这样的方程，解出速度函数是困难的，我们应当直接解出路径函数。将其改写为关于$x$的单一变量微分方程：

$
m dot.double(x)=-k x+F
$

初始条件为$x(0)=0, quad dot(x)(0)=v_0$。运用拉普拉斯变换：

$
m(p^2bar(x)-v_0)=-k bar(x)+frac(F, p)
$

解之得：

$
bar(x)=frac(v_0sqrt frac(k, m), p^2+( sqrt frac(k, m) )^2) dot sqrt frac(m, k)-frac(frac(F, k)p, p^2+( sqrt frac(k, m) )^2)+frac(frac(F, k), p)
$

逆变换得：

$
x=v_0sqrt frac(m, k)sin( sqrt frac(k, m)t )-frac(F, k)cos( sqrt frac(k, m)t )+frac(F, k)
$

当恒定外力$F=0$时，运动方程就退化为$x=v_0sqrt frac(m, k)sin( sqrt frac(k, m)t )$。由此可以看出简谐振动的振幅为$A=v_0sqrt frac(m, k)$。

而当$F != 0$时，运用辅助角公式能将运动方程化为：

$
x=frac(sqrt(m k v_0^2+F^2), k)sin( sqrt frac(k, m)t-arctan frac(F, v_0sqrt(m k)) )+frac(F, k)
$

这样我们看到，系统的圆频率$omega$依然为$sqrt frac(k, m)$，不随初始条件改变而改变；事实上，对于任意特定弹簧振子系统，它的_频率都由系统本身的性质决定_，我们称之为系统的_固有频率_，以及相应地有_固有周期_。而振幅、初相位随着外力的改变发生了变化，因此它们是对初始条件敏感的物理量。

绘制其图像为：

#figure(image("imgs/figure-01.png", alt: "简谐运动及振动的动力学解插图 1"), caption: none)

读者可以自行调整参数观察变化：

#link("https://www.desmos.com/calculator/kfaoyu4xnl?lang=zh-CN")[调整参数]

#line(length: 100%)

== 三、阻尼振动

简便起见，我们剔除去恒定外力，而加入_阻尼_。此时牛顿第二定律写为：

$
m dot.double(x)=- zeta dot(x) -k x
$

拉普拉斯变换得：

$
(m p^2+ zeta p+k)bar(x)=m v_0
$

=== (1)欠阻尼

我们对$frac(m p^2+ zeta p+k, m)$做配方：

$
frac(m p^2+ zeta p+k, m)=( p+frac(zeta, 2m) )^2+frac(k, m)-frac(zeta ^2, 4m^2)=( p+frac(zeta, 2m) )^2+( frac(sqrt(4m k- zeta ^2), 2m) )^2
$

继续解下去得到：

$
bar(x)=frac(frac(sqrt(4m k- zeta ^2), 2m), ( p+frac(zeta, 2m) )^2+( frac(sqrt(4m k- zeta ^2), 2m) )^2) dot frac(2m v_0, sqrt(4m k- zeta ^2))
$

逆变换得：

$
x=frac(2m v_0, sqrt(4m k- zeta ^2)) dot e^(-frac(zeta, 2m)t) dot sin( frac(sqrt(4m k- zeta ^2), 2m)t )
$

注意到上式中出现了根号、以及根号处于分母的情况，因此必然存在$zeta ^2<4m k$，阻尼系数较小，这时我们称之为_欠阻尼_。绘出图像如下：

#figure(image("imgs/figure-02.png", alt: "简谐运动及振动的动力学解插图 2"), caption: none)

由此可见，在欠阻尼中，振子依然会做周期性运动，只是振幅会趋近于$0$。

=== (2)临界阻尼

而当$zeta ^2=4m k$时，我们称之为_临界阻尼_。重新看回$(m p^2+ zeta p+k)bar(x)=m v_0$，此时解为：

$
bar(x)=frac(v_0, ( p+frac(zeta, 2m) )^2)
$

逆变换得到$x=v_0t dot e^(-frac(zeta, 2m)t)$。图像如图：

#figure(image("imgs/figure-03.png", alt: "简谐运动及振动的动力学解插图 3"), caption: none)

=== (3)过阻尼

此时$zeta ^2>4m k$，属于阻尼较大的情况，称之为_过阻尼_。此时$p^2+frac(zeta, m) p+frac(k, m)=0$必有两个实数解，也就是说$p^2+frac(zeta, m) p+frac(k, m)$必能配成$(p-p_1)(p-p_2)$的形式，其中$p_i=frac(- zeta p m sqrt(zeta ^2-4m k), 2m)$。于是:

$
bar(x)=frac(v_0, (p-p_1)(p-p_2))=frac(frac(v_0, p_1-p_2), p-p_1)-frac(frac(v_0, p_1-p_2), p-p_2)
$

也即：

$
x=frac(v_0, p_1-p_2)( e^(p_1t)-e^(p_2t) )=frac(m v_0, sqrt(zeta ^2-4m k))( e^(frac(- zeta +sqrt(zeta ^2-4m k), 2m)t)-e^(frac(- zeta -sqrt(zeta ^2-4m k), 2m)t) )
$

绘出图像如图：

#figure(image("imgs/figure-03.png", alt: "简谐运动及振动的动力学解插图 3"), caption: none)

与临界阻尼的图形相似是非常正常的，两者都不再是周期性运动。但是相比起来，临界阻尼会比过阻尼更快地趋于稳定。

另附：

#link("https://www.desmos.com/calculator/5lw8ulqadu?lang=zh-CN")[调整参数]

#line(length: 100%)

== 四、旋转矢量法

现在解释一下_圆频率_这个名称的来历。假设有这样一个圆，它的半径为$A$，中心为坐标原点，那么容易写出这个圆的标准方程为$x^2+y^2=A^2$。现在，取原点为起点、选圆上任一点为终点形成一个矢量$bold(e)$，它与$x$正半轴的夹角为$theta$，如图：

#figure(image("imgs/figure-04.png", alt: "简谐运动及振动的动力学解插图 4"), caption: none)

那么我们容易写出这个矢量的坐标为$cases( x=A cos theta , y=A sin theta )$，事实上就是_圆的参数方程_。此时如果令$theta = omega t+ phi$，即角度随时间以角速度$omega$运动旋转，那么这个矢量在两个坐标轴上的投影为$cases( x=A cos( omega t+ phi ), y=A sin( omega t+ phi ) )$，与简谐运动的方程是一致的。这就启发我们：可以用一个在圆内旋转的矢量在坐标轴上的投影，等效地替代某一简谐运动，并且我们称这个圆为_参考圆_。

而$omega$本身与频率$f$一样具有$[ T ]^(-1)$的量纲，但与频率不同的是，它们分别对应的周期一个是用圆周角$2 pi$除，一个是用单位长度$1$除。这就导致了$omega$与$f$虽然量纲相同、之间却有本质的差别。为了做区分，我们就称$omega$为_圆频率_，$f$为_频率_(有些地方会将圆频率简称为_频率_，这时候请务必多加注意)。

由此我们可以申发出_简谐运动的合成_。假如有两个简谐运动$x_1=A_1cos( omega t+ phi _1),x_2=A_2cos( omega t+ phi _2)$(务必注意的是，只有_圆频率相等_的两个简谐运动才能合成)，那么可以分别用旋转矢量表示为：

$
cases(
 x_1=A_1cos( omega t+ phi _1), 
 y_1=A_1sin( omega t+ phi _1)
),cases(
 x_2=A_2cos( omega t+ phi _2), 
 y_2=A_2sin( omega t+ phi _2)
)
$

根据矢量加法，两个矢量相加后的坐标为$(x_1+x_2,y_1+y_2)$，那么这个和矢量在$x$轴上的投影即为所合成的简谐运动。它的模长为$A=sqrt((x_1+x_2)^2+(y_1+y_2)^2)$，化简后得$A=sqrt(A_1^2+A_2^2+2A_1A_2( phi _1- phi _2))$。这是合成后的_振幅_。而和矢量与$x$轴间的夹角的正切值为$tan theta =frac(y_1+y_2, x_1+x_2)$，当$t=0$时$phi =arctan frac(A_1sin phi _1+A_2sin phi _2, A_1cos phi _1+A_2cos phi _2)$，这是合成后的_初相位_。

事实上，$x$轴上的投影$x=A cos theta =A frac(1, sqrt(1+tan^2 theta))=x_1+x_2$，这就告诉我们，简谐运动的合成只需将两者代数相加即可。这也体现了矢量正交分量间的独立性。

#line(length: 100%)

== 五、势能场决定频率

至此，我们心生疑问：是否对任意的系统，它都具有固有频率？

并非如此。事实上，之所以弹簧振子系统具有固有频率，是因为它的势能场的形式为$U=frac(1, 2)k x^2$。下面我们来看看势能场是如何决定系统的频率的。

我们知道，势能的单位是焦耳，因此势能的量纲为$[ U ]=[ M L^2T^(-2) ]$。而势能是对坐标的单值函数，坐标具有量纲$[ L ]$。对势能求二阶导即可使其量纲变为$[ M T^(-2) ]$。这样的话，$sqrt(frac(U'', m))$的量纲即为$[ T^(-1) ]$；然而如前文所述，_频率、圆频率_的量纲均为$[ T^(-1) ]$，在没有前提条件的情况下我们不能明确判断$sqrt(frac(U'', m))$是频率或是圆频率。为方便统一描述，我们称之为_频率_，记为$omega =sqrt(frac(U'', m))$(还记得之前说的圆频率可以简称为频率吗？)。

当然这不重要；重要的是，这就告诉我们，势能场的形式决定了频率的形式。因此，凡处在势能场为坐标的二次函数的系统，它做振动的频率就与坐标无关——也就当然与初始条件无关。例如在有心力场——譬如引力场中，就不存在固有频率一说。下面做个简单的计算：

在理论力学再叙——引力与开普勒定律中我们曾经提到，

#quote(block: true)[……由于能量守恒式中已经出现表示中心质点$M$的字母，因此在这里改用$P=m r^2dot(phi)$表示。易得:]
$
dot(phi) =frac(d phi, d t)=frac(P, m r^2) quad , quad d t=frac(m r^2, P)d phi
$
#quote(block: true)[代入能量守恒式中：]
$
E=frac(1, 2)m dot(r)^2+frac(P^2, 2m r^2)-frac(G M m, r)
$
#quote(block: true)[其中我们看到，与$r$有关的项变成了$frac(P^2, 2m r^2)-frac(G M m, r)$，而这正是势能的特点——仅与坐标有关。而上述能量守恒式中只剩下一个变量$r$，于是问题转化为运动质点在径矢方向上的一维运动。这样我们可以等效地规定一个有效势能$U_(upright("eff."))(r)=frac(P^2, 2m r^2)-frac(G M m, r)$，其中$frac(P^2, 2m r^2)$称为离心势能……]

因此_径向的微幅振动频率_，就由有效势能$U_(upright("eff."))(r)$决定。对其求二阶导得：

$
U_(upright("eff."))''(r)=frac(3P^2, m r^4)-frac(2G M m, r^3)
$

所以$omega =sqrt(frac(U_(upright("eff."))''(r), m))=sqrt(frac(3P^2, m^2r^4)-frac(2G M, r^3))$。若行星能够看做匀速圆周运动，那么还能进一步化简为$omega =sqrt(frac(G M, r^3))$。显然这是与其所处位置的坐标有关的。

#tufted.remark[势能与频率关系的适用范围][
  但是值得注意的是，“势能场决定频率”这句话并不是绝对的，它_不是定量的、而是定性的_，只是一种辅助判断在给定势能场中系统振动频率的形式的经验，最正确的说法应当是“势能场的形式决定了频率的形式”。例如在包含有质量的定滑轮的系统中，滑轮的势能并不发生改变，因此它不会影响势能求导的结果；但它会通过刚体的转动惯量影响系统的质量的形式，这样$omega =sqrt(frac(U'', m))$这条经验方程就部分地失效了。因此求取系统振动频率最稳妥的方式，依旧是列出运动方程后再分析方程的结构，从而快速找出频率。
]
