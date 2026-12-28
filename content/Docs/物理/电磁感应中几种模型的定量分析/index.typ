#import "../../../index.typ": template, tufted
#show: template.with(
  tags: ("电磁学",),
  title: "电磁感应中几种模型的定量分析",
  description: "电磁感应中几种模型的定量分析。转载自 SYSUCoursesNotes，保留原文内容与推导。",
)

= 电磁感应中几种模型的定量分析

近来复习电磁感应，不满于题目的定性分析，遂兴起于定量分析电磁感应各种模型，主要研究对象包括$v-t,s-t,i-t$等函数，并根据具体模型列出具体函数。

本文中我们约定：在未说明的情况下，任意接触面皆为光滑；除滑棒外，任意物件皆无电阻，且滑棒本身也区分是否有电阻；若滑棒带电阻，总将等效电阻移到导轨之上；任意电容皆无击穿电压；以滑棒起始位置为坐标零点；$Q$代表电容器容纳的电荷量；$C$代表电容器电压；磁感应强度$B$总垂直于导轨平面且不变，且图示中皆省略$B$及其方向。

补充：零状态响应，指电容器在未储能的状态下，由外部激励产生的响应；零输入响应，指在无外部激励的状态下，由电容的非零初始状态引起的响应。

#line(length: 100%)

== 一、无初速带电阻滑棒——恒定外力

#figure(image("imgs/figure-01.png", alt: "电磁感应中几种模型的定量分析插图 1"), caption: none)
模型如图所示。这个模型是高中最常见的，在本文中也是最简单的模型之一。

根据牛顿第二定律，容易写出：$m a=m dot frac(d v, d t)=F-frac(B^2l^2v, R)$。这样直接解就可以了。得到：

$
v=frac(F R, B^2l^2)( 1-e^(-frac(B^2l^2, m R)t) )
$

对上式求导即可得到$a-t$函数，即：

$
a=frac(F, m) dot e^(-frac(B^2l^2, m R)t)
$

对$v-t$函数积分即可得到$s-t$函数，即：

$
s=frac(F R, B^2l^2)t+frac(m F R^2, B^4l^4) dot ( e^(-frac(B^2l^2, m R)t)-1 )
$

绘出$v-t$图像如图所示：

#figure(image("imgs/figure-02.png", alt: "电磁感应中几种模型的定量分析插图 2"), caption: none)
#line(length: 100%)

== 二、无初速带电阻滑棒——无外力——带电容的零输入响应

#figure(image("imgs/figure-03.png", alt: "电磁感应中几种模型的定量分析插图 3"), caption: none)
模型如图所示。其中，电容已充能至初始电压为$E$。

在这个模型中，难点在于它带电容。一方面，它可以看做是带电阻滑棒带电容的模型，另一方面也可以看做是特殊的$R C$电路——在零输入响应的同时，电源的电压也开始变化。从这个角度而言，最终列出的原始方程一定会是同时带两个未知变量，即$u_C,v$的方程。这便是“电容”这个难点对模型带来的变化。

而我们知道，对于二元方程，当然需要两个线性无关的方程才能解出具体值。对于微分方程也是如此。因此，这个模型的原始方程一定会是一个方程组，且具有两个方程。

首先根据电容的定义式可以得出$Q=C u_C$，两端对$t$求导易得$i=C frac(d u_C, d t)$。

一方面，根据基尔霍夫电压定律可得$u_C+i R=B l v$，即$u_C+R C frac(d u_C, d t)=B l v$。

另一方面，根据牛顿第二定律，得到$m a=-B i l$。展开为具体形式即为：

$
m dot frac(d v, d t)=-B l C frac(d u_C, d t)
$

这样就形成了一个微分方程组。将上式两端积分并代入初始条件易得：

$
m v=B l C E-B l C u_C
$

于是可得$u_C=E-frac(m v, B l C)$。将此式代入$u_C+R C frac(d u_C, d t)=B l v$中可得：

$
B l v=E-frac(m v, B l C)-frac(m R, B l) dot frac(d v, d t)
$

分离变量并积分就容易得：

$
v=frac(B l C E, B^2l^2C+m) dot ( 1-e^(-frac(B^2l^2C+m, m R C)t) )
$

因此在这个模型中，滑棒将趋于匀速。将各种已知条件调用，就能得到下两式：

$
i=frac(E, R) dot e^(-frac(B^2l^2C+m, m R C)t)
$

$
Q=frac(m R, B^2l^2C^2+m C)i+frac(B^2l^2E, B^2l^2C+m)
$

因此，电容中的电荷量与电流呈线性关系。

绘出$v-t$图像如图所示：

#figure(image("imgs/figure-04.png", alt: "电磁感应中几种模型的定量分析插图 4"), caption: none)
#quote(block: true)[如果回路如下图所示，导体棒本身具有电阻 ，导轨内有电阻与电容并联，又该如何分析？]
#figure(image("imgs/figure-05.png", alt: "电磁感应中几种模型的定量分析插图 5"), caption: none)
#tufted.remark[电流的参考方向][
  应当注意，上图中电流方向只是“参考方向”，并不代表真实方向。
]
#quote(block: true)[按照基尔霍夫电流定律，存在$i=i_1+i_C$；从电压来看，电容与电阻$R_1$的电势差相等，且其与滑棒两端的电压的代数和应当为$E=B l v$。但这样列出的方程非常复杂，因此在这里介绍并应用所谓“戴维宁定理”。]
#tufted.theorem[戴维宁定理][
  任何一个有源二端线性网络都可以用一个电动势为$E$的理想电压源和内阻为$R_0$串联的电源来等效替代。其中等效电动势$E$是此网络的开路电压；等效电阻$R_0$等于此有源网络中除去所有电源后得到的无源网络的等效电阻。
]
#quote(block: true)[举个简单的例子，现欲求下示图中负载$R$上的电流$I$。对下示图中的圆角矩形部分可做等效处理：]
#figure(image("imgs/figure-06.png", alt: "电磁感应中几种模型的定量分析插图 6"), caption: none)
#quote(block: true)[根据定理，原电源具有电动势$E_0$；网络的开路电压，理解为断开负载$R$后$a b$间的电压，显然应有等效电动势$E=frac(R_2, R_1+R_2)E_0$。而等效电阻应当理解为：当原电源$E_0$被短路后、断开负载$R$后$a b$间的等效电阻，显然有$R_0=frac(R_1R_2, R_1+R_2)$。于是$I=frac(E, R_0+R)=frac(R_2, R_1R_2+R R_1+R R_2)E_0$。这就是戴维宁定理的简单应用。]
#quote(block: true)[下面我们将它应用于本模型中。这样我们应当求的是电容所在支路的电流$i_C$。仿照上述，我们显然能把回路等效为：]
#figure(image("imgs/figure-07.png", alt: "电磁感应中几种模型的定量分析插图 7"), caption: none)
#quote(block: true)[值得注意的是，上图中的滑棒不能简单看做原来的滑棒。其中，原电路中滑棒切割磁感线形成电动势$E_0=B l v$，等效电压$u=frac(R_1, R_1+R_2)E_0=frac(R_1, R_1+R_2)B l v$，等效电阻$R_0=frac(R_1R_2, R_1+R_2)$。应用本模型中的结论，显然有$i_C=frac(E, R_0) dot e^(-frac(B^2l^2C+m, m R_0C)t)$。于是：]
$
u_(R_1)=u_C=E-frac(m E, B^2l^2C+m) dot ( 1-e^(-frac(B^2l^2C+m, m R_0C)t) )
$
#quote(block: true)[注意真实方向，应当有：]
$
i=i_C-i_1=frac(E, R_0) dot e^(-frac(B^2l^2C+m, m R_0C)t) -frac(E, R_1)+frac(m E, R_1(B^2l^2C+m)) dot ( 1-e^(-frac(B^2l^2C+m, m R_0C)t) )
$
#quote(block: true)[剩下的部分就交给读者自行推导了。 在2022年高考全国甲卷第七题中，出现类似题目：]
#figure(image("imgs/figure-08.png", alt: "电磁感应中几种模型的定量分析插图 8"), caption: none)
#figure(image("imgs/figure-09.png", alt: "电磁感应中几种模型的定量分析插图 9"), caption: none)
#quote(block: true)[显然我们能将$M N$中电流改写为$i=frac(2B^2l^2C E+m E, R(B^2l^2C+m))e^(-frac(B^2l^2C+m, m R_0C)t)-frac(B^2l^2C E, R(B^2l^2C+m))$。容易看出电流最大值就是初始时刻，其值为$i_(max)=frac(2B^2l^2C E+m E, R(B^2l^2C+m))-frac(B^2l^2C E, R(B^2l^2C+m))=frac(E, R)$，正是$A$项。]

#line(length: 100%)

== 三、无初速无电阻滑棒——恒定外力——带电容的零状态响应

#figure(image("imgs/figure-10.png", alt: "电磁感应中几种模型的定量分析插图 10"), caption: none)
模型如图所示。这个模型虽然看起来复杂，但实际上却是高中最简单的模型。对电路中的电压分析可知$u_C=B l v$，两端求导可得$frac(d u_C, d t)=B l a$。而根据牛顿第二定律又可知$F-B i l=m a$，将上式与代入可得：

$
F-B^2l^2C a=m a
$

由此即可解出$a=frac(F, B^2l^2C+m)$。因此在这个模型中，加速度是一个恒定值。于是容易求得：

$
v=a t=frac(F, B^2l^2C+m)t
$

$
s=frac(1, 2)a t^2=frac(F, 2B^2l^2C+2m)t^2
$

$
u_C=B l v=frac(B l F, B^2l^2C+m)t
$

$
i=C frac(d u_C, d t)=frac(B l F C, B^2l^2C+m)
$

因此，电流也是恒定值。

#line(length: 100%)

== 四、无初速带电阻滑棒——恒定外力——带电容的零状态响应

#figure(image("imgs/figure-11.png", alt: "电磁感应中几种模型的定量分析插图 11"), caption: none)
模型如图所示。我们仿照模型二进行分析。

一方面，根据受力分析容易列出运动方程$m a=F-B i l$，即$m frac(d v, d t)=F-B l C frac(d u_C, d t)$。

另一方面，根据基尔霍夫电压定律可得$u_C+i R=B l v$，即$u_C+R C frac(d u_C, d t)=B l v$。

首先我们解出第一个方程可得$m v=F t-B l C u_C$，变换形式可得$u_C=frac(F t, B l C)-frac(m v, B l C)$。将此式代入第二条方程中，整理可得：

$
m R C dot frac(d v, d t)=F t+F R C-(B^2l^2C+m)v
$

解这个微分方程就能得到$v-t$的表达式：

$
v=frac(F, B^2l^2C+m)t+( frac(R C F, B^2l^2C+m)-frac(m F R C, (B^2l^2C+m)^2) ) dot ( 1-e^(-frac(B^2l^2C+m, m R C)t) )
$

#tufted.proof(title: [用常数变易法求解滑棒速度])[
  这样的方程被称为一阶线性非齐次微分方程，一般而言都是比较复杂的方程，我们需要运用到所谓常数变易法。首先我们用整体符号来替换方程中某些项使其更加简洁：
  $
  alpha =m R C, beta =F R C, omega =B^2l^2C+m
  $
  于是将方程改写为：
  $
  alpha dot frac(d v, d t)=F t+ beta - omega v
  $
  首先需要求出其对应的一阶线性齐次方程的解，即解$alpha dot frac(d v, d t)= beta - omega v$。这样的方程应当是非常熟悉的，可以毫不犹豫写出它的通解：$beta - omega v=C e^(-frac(omega, alpha)t)$。请注意这里的 是待定系数而不是电容。
  对于高中阶段的学生，如果对于函数导数足够熟悉的话，应该能够明白原方程中的与$t$成线性关系的一项即$F t$，应该是某个与$t$有关的函数乘上$e^(-frac(omega, alpha)t)$后分部求导产生的。因此这里将常数$C$替换为未知函数$u(t)$并简记为$u$，于是有：
  $
  beta - omega v=u e^(-frac(omega, alpha)t)
  $
  对上式求导并变换形式，得到：
  $
  alpha dot frac(d v, d t)=-frac(alpha, omega)u'e^(-frac(omega, alpha)t)+u e^(-frac(omega, alpha)t)
  $
  对比原方程：
  $
  alpha dot frac(d v, d t)=F t+ beta - omega v=F t+u e^(-frac(omega, alpha)t)
  $
  容易知道$F t=-frac(alpha, omega)u'e^(-frac(omega, alpha)t)$，变换形式得：
  $
  frac(d u, d t)=-frac(omega, alpha) dot F t dot e^(frac(omega, alpha)t)
  $
  上式分离变量后可以运用分部积分法，而对于高中阶段的学生也能够从$(x e^x)'=(x+1)e^x$推出上式的通解。通解为：
  $
  u=-frac(alpha F, omega) dot e^(-frac(omega, alpha)t)( frac(omega, alpha)t-1 )+C
  $
  将其代回$beta - omega v=u e^(-frac(omega, alpha)t)$，并代入初始条件$t=0,v=0$得$C= beta -frac(alpha F, omega)$。因此我们解得：
  $
  beta - omega v=-F t+frac(alpha F, omega)+( beta -frac(alpha F, omega) )e^(-frac(omega, alpha)t)
  $
  即：
  $
  v=frac(F, omega)t+( frac(alpha F, omega ^2)-frac(beta, omega) ) dot e^(-frac(omega, alpha)t)+frac(beta, omega)
  $
]

因此，将$v-t$函数求导即可得到$a-t$函数。得：

$
a=frac(F, B^2l^2C+m)( 1-e^(-frac(B^2l^2C+m, m R C)t) )+frac(F, m)e^(-frac(B^2l^2C+m, m R C)t)
$

由此可以看出，在这种模型中，经过足够长时间后运动趋于匀加速运动。这就意味着回路中的电流趋向于恒定。经过整理，可以得到$u_C-t$与$i-t$函数为：

$
u_C=frac(B l F, B^2l^2C+m)t+frac(m, B l)( frac(m R F, (B^2l^2C+m)^2)-frac(F R, B^2l^2C+m) ) dot ( 1-e^(-frac(B^2l^2C+m, m R C)t) )
$

$
i=frac(B l F C, B^2l^2C+m)+frac(1, B l)(frac(m F, B^2l^2C+m)-F ) dot e^(-frac(B^2l^2C+m, m R C)t)
$

容易看出，当$R=0$时，以上皆退化为模型三。

#tufted.remark[可先求电容电压或支路电流][
  事实上，如果优先解出$u_C-t$或$i-t$函数就可以避免解非齐次方程的烦恼。读者可以自行尝试一下。
]

绘出$v-t$图像如图所示：

#figure(image("imgs/figure-12.png", alt: "电磁感应中几种模型的定量分析插图 12"), caption: none)
图中我们能看出，最终$v-t$图将趋近于一条直线，这条直线的方程是：

$
v=frac(F, B^2l^2C+m)t+( frac(R C F, B^2l^2C+m)-frac(m F R C, (B^2l^2C+m)^2) )
$

#line(length: 100%)

== 五、有初速带电阻双棒——无外力

#figure(image("imgs/figure-13.png", alt: "电磁感应中几种模型的定量分析插图 13"), caption: none)
模型如图所示。请注意，图中$R$代表棒$m_1,m_2$的总电阻。棒$m_1$具有初速度$v_0$。容易得到回路中的电动势为$E=B l(v_1-v_2)$。

由于导轨等宽，因此动量守恒定理成立。可以列出$m_1v_0=m_1v_1+m_2v_2$。

#tufted.remark[双棒系统的动量守恒条件][
  务必注意，在双棒电磁感应系统中，只有在导轨等宽的情况下动量守恒定理才成立。读者可以自行尝试证明之。
]

于是得到$v_2=frac(m_1, m_2)(v_0-v_1)$。而对棒$m_1$受力分析得到运动方程为$-m_1a_1=B i l$（对于棒$m_1$安培力为阻力，因此要前置负号），三式结合可得：

$
-m_1 dot frac(d v_1, d t)=frac(B^2l^2, R)( v_1-frac(m_2, m_1)(v_0-v_1) )
$

这种方程是容易解的。解得：

$
v_1=frac(m_1v_0, m_1+m_2)+frac(m_2v_0, m_1+m_2)e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t)
$

将$v_1$代入$v_2=frac(m_1, m_2)(v_0-v_1)$即得$v_2$：

$
v_2=frac(m_1v_0, m_1+m_2)( 1-e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t) )
$

对上两式求导可得：

$
a_1=frac(B^2l^2v_0, m_1R) dot e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t)
$

$
a_2=frac(B^2l^2v_0, m_2R) dot e^(-frac(B^2l^2(m_1+m_2), m_1m_2R))
$

因此也容易得到：

$
i=frac(B l v_0, R) dot e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t)
$

绘出$v-t$图像如图所示：

#figure(image("imgs/figure-14.png", alt: "电磁感应中几种模型的定量分析插图 14"), caption: none)
#line(length: 100%)

== 六、无初速带电阻双棒——恒定外力

#figure(image("imgs/figure-15.png", alt: "电磁感应中几种模型的定量分析插图 15"), caption: none)
模型如图所示。基本与模型五一致。首先，根据动量定理，容易列出$F t=m_1v_1+m_2v_2$，于是可得$v_2=frac(F, m_2)t-frac(m_1, m_2)v_1$。

而对棒$m_1$受力分析能够列出方程$m_1a_1=F-frac(B^2l^2(v_1-v_2), R)$，将上式代入可得：

$
m_1 dot frac(d v_1, d t)=F-frac(B^2l^2, R)( v_1-frac(F, m_2)t+frac(m_1, m_2)v_1 )
$

#tufted.proof(title: [用拉普拉斯变换求解等距导轨双棒速度])[
  这又是一个线性非齐次微分方程。仿照模型四中的解法，就容易得到结果。但显然上述解法还是过于复杂，这次我们换一种方式来解：拉普拉斯变换。
  首先整理方程为更加优美的形式：
  $
  m_1m_2R frac(d v_1, d t)=m_2F R-B^2l^2(m_1+m_2)v_1+B^2l^2F t
  $
  用整体记号代替其中一些项使其更加简洁：
  $
  alpha frac(d v_1, d t)= beta - omega v_1+ phi t
  $
  于是对方程两边做拉普拉斯变换可得：
  $
  alpha p bar(v)_1=frac(beta, p)- omega bar(v)_1+frac(phi, p^2)
  $
  这样就将原微分方程转换为了关于速度函数$v_1(t)$的像函数$bar(v)_1(t)$的线性方程。解之可得：
  $
  bar(v)_1&=frac(phi, ( alpha p+ omega )p^2)+frac(beta, ( alpha p+ omega )p) \ 
   &=frac(frac(alpha phi - omega phi, omega ^2), p+frac(omega, alpha))+frac(frac(phi, omega), p^2)-frac(frac(alpha phi - omega phi, omega ^2), p)
  $
  之后进行一次拉普拉斯反演即可得到：
  $
  v_1=( frac(alpha phi - omega phi, omega ^2) )( 1-e^(-frac(omega, alpha)t) )+frac(phi, omega)t
  $
  将各整体记号再次代换即可得到原函数。我们看到这样的解法针对线性非齐次微分方程确实更加优美快速了许多，其原因就在于：
  1.在对方程$alpha frac(d v_1, d t)= beta - omega v_1+ phi t$左边做拉普拉斯变换时，运用导数定理从而将初始条件同时考虑了进去，免去了待定系数的麻烦;
  2.将微分方程变换为线性方程来解，也免去了先解齐次方程、而后待定新函数的麻烦步骤。
  因此我们解得速度函数$v_1(t)$如下：

  $
  v_1=frac(F, m_1+m_2)t+( frac(m_2R F, B^2l^2(m_1+m_2))-frac(B^2l^2m_1m_2R F, (B^2l^2(m_1+m_2))^2) ) dot ( 1-e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t) )
  $
]

于是再将上式代入$v_2=frac(F, m_2)t-frac(m_1, m_2)v_1$中，就能得到$v_2-t$函数：

$
v_2=frac(F, m_1+m_2)t-( frac(m_1R F, B^2l^2(m_1+m_2))- frac(B^2l^2m_1^2R F, (B^2l^2(m_1+m_2))^2) ) dot ( 1-e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t) )
$

由此可以看出，$v_1,v_2$经过足够长的时间之后，将会趋于匀加速运动。而对$v_1,v_2$求导就能得到$a_1-t,a_2-t$的表达式：

$
a_1=frac(F, m_1+m_2)+( frac(F, m_1)- frac(F, m_1+m_2))e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t)
$

$
a_2=frac(F, m_1+m_2)-( frac(F, m_2)- frac(m_1F, m_2(m_1+m_2)))e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t)
$

于是可以整理出回路中的电动势为：

$
E=B l(v_1-v_2)=frac(m_1R F, B l(m_1+m_2))e^(-frac(B^2l^2(m_1+m_2), m_1m_2R)t)
$

绘出$v-t$图像如图所示：

#figure(image("imgs/figure-16.png", alt: "电磁感应中几种模型的定量分析插图 16"), caption: none)
两条曲线最终也都分别趋近于一条直线。

#line(length: 100%)

== 七、有初速带电阻不等距双棒——无外力

以上的模型仍然较理想化，而不等距双棒模型显然更加具有普适性。相应地，复杂程度也要高出不少。有初速无外力模型将会基于模型五做出推广。

#figure(image("imgs/figure-17.png", alt: "电磁感应中几种模型的定量分析插图 17"), caption: none)
模型如图所示。其中，正方向规定向右，棒$m_1,m_2$分别具有初速度$v_(10),v_(20)$。
首先列出回路中的电动势为$E=B l_1v_1-B l_2v_2$。由此得电流为$i=frac(B l_1v_1-B l_2v_2, R)$。这样分别对$m_1,m_2$列出受力方程即为：

$
cases(
 -m_1 dot frac(d v_1, d t) : =frac(B^2l_1^2v_1-B^2l_1l_2v_2, R), 
 m_2 dot frac(d v_2, d t) : =frac(B^2l_1l_2v_1-B^2l_2^2v_2, R)
)
$

#tufted.proof(title: [不等距导轨双棒速度的求解])[
  由于导轨不等距，因此动量守恒不成立，也就无法像模型五那样简单地解出。这里我们将上述方程平常地当做二元线性齐次微分方程组来解。
  首先整理形式并做拉普拉斯变换得：
  $
  cases(
   -m_1R(p bar(v_1)-v_(10))=B^2l_1^2bar(v_1)-B^2l_1l_2bar(v_2), 
   -m_2R(p bar(v_2)-v_(20))=B^2l_1l_2bar(v_1)-B^2l_2^2bar(v_2)
  )
  $
  由此整理出$bar(v_1)$关于$bar(v_2)$的表达式并回代入第一个方程，整理系数可得：
  $
  (m_1m_2R p^2+B^2m_2l_1^2p+B^2m_1l_2^2p)bar(v_1)= m_1m_2R v_(10)p+(B^2m_1l_2^2v_(10)+B^2m_2l_1l_2v_(20))
  $
  用整体记号代替各系数并解得$bar(v_1)=frac(omega p+ phi, alpha p^2+ beta p)$，其中：
  $
  alpha =m_1m_2R, quad beta =B^2m_2l_1^2+B^2m_1l_2^2, quad omega =m_1m_2R v_(10)
  $
  化为最简分式之和：
  $
  bar(v_1)=frac(frac(phi, beta), p)+frac(frac(omega, alpha)-frac(phi, beta), p+frac(beta, alpha))
  $
  做拉普拉斯反演：
  $
  v_1=frac(phi, beta)+( frac(omega, alpha)-frac(phi, beta) )e^(-frac(beta, alpha)t)
  $
  再把整体记号替换解得：

  $
  v_1=frac(m_1l_2^2v_(10)+m_2l_1l_2v_(20), m_1l_2^2+m_2l_1^2)+frac(m_2l_1^2v_(10)-m_2l_1l_2v_(20), m_1l_2^2+m_2l_1^2) dot e^(-frac(B^2m_2l_1^2+B^2m_1l_2^2, m_1m_2R)t)
  $
]

顺水推舟得到$v_2-t$函数：

$
v_2=frac(m_2l_1^2v_(20)+m_1l_1l_2v_(10), m_1l_2^2+m_2l_1^2)+frac(m_1l_2^2v_(20)-m_1l_1l_2v_(10), m_1l_2^2+m_2l_1^2) dot e^(-frac(B^2m_2l_1^2+B^2m_1l_2^2, m_1m_2R)t)
$

求导后得到$a-t$函数：

$
a_1=-frac(m_2l_1^2v_(10)-m_2l_1l_2v_(20), m_1m_2R)e^(-frac(B^2m_2l_1^2+B^2m_1l_2^2, m_1m_2R)t)
$

$
a_2=-frac(m_1l_2^2v_(10)-m_1l_1l_2v_(20), m_1m_2R)e^(-frac(B^2m_2l_1^2+B^2m_1l_2^2, m_1m_2R)t)
$

绘出$v-t$图像如图所示：

#figure(image("imgs/figure-18.png", alt: "电磁感应中几种模型的定量分析插图 18"), caption: none)
值得注意的是，本模型最终的图像是有非常多种可能的，上图只是其中最简单的一种。

#line(length: 100%)

== 八、有初速带电阻不等距双棒——有外力

本模型基于模型六与模型七进行推广。上述模型仍然是有所限制的，因此在这个模型中我们将会考虑除电容外所有的因素。通过改变参数，我们可以将这个模型任意地转化为任何双棒模型（当然，仅指平行导轨模型）。

#figure(image("imgs/figure-19.png", alt: "电磁感应中几种模型的定量分析插图 19"), caption: none)
模型如图所示。有了以上的经验，本模型的方程组显然是非齐次的。容易列出方程组：

$
cases(
 m_1R dot(v)_1=R F_1-(B^2l_1^2v_1-B^2l_1l_2v_2), 
 m_2R dot(v)_2=R F_2-(B^2l_1l_2v_1-B^2l_2^2v_2), 
)
$

解之可得：

$
v_1=frac(F_1l_2^2+F_2l_1l_2, m_1l_2^2+m_2l_1^2)t+ v_(10) dot e^(-frac(m_1B^2l_2^2+m_2B^2l_1^2, m_1m_2R)t)+ ( frac(m_1B^2l_2^2v_(10)+m_2B^2l_1l_2v_(20)+m_2R F_1, m_1B^2l_2^2+m_2B^2l_1^2)-frac(m_1m_2R(F_1l_2^2+F_2l_1l_2), (m_1l_2^2+m_2l_1^2)^2B^2) ) dot ( 1-e^(-frac(m_1B^2l_2^2+m_2B^2l_1^2, m_1m_2R)t) )
$

$
v_2=frac(F_1l_2+F_2l_1, m_2l_1)t+frac(m_1l_2v_(10)+m_2l_1v_(20), m_2l_1)-frac(m_1l_2, m_2l_1)v_1
$

而求导后即可得到加速度。这里就交给读者自行推导了。绘出$v-t$图像如图所示：

#figure(image("imgs/figure-20.png", alt: "电磁感应中几种模型的定量分析插图 20"), caption: none)
#line(length: 100%)

== 九、有初速带电阻滑棒——有外力——外力与速度成一次函数

如果外力与速度成一次函数关系，即$F=k v$，那么容易列出下述方程：

$
E=B l v, quad i=frac(E, R)=frac(B l v, R), quad F_i=frac(B^2l^2v, R)
$

由牛顿第二定律可以写出：

$
m a=m frac(d v, d t)=F-F_i=k v-frac(B^2l^2v, R)=( k-frac(B^2l^2, R) )v
$

上式是非常好解的，分离变量即可解得$v=v_0 dot e^(frac(k R-B^2l^2, m R)t)$。显然，系统的末状态将取决于$k R-B^2l^2$的正负。

而若对$m frac(d v, d t)=( k-frac(B^2l^2, R) )v$两端同时积分，显然可以得到：

$
m dot Delta v=( k-frac(B^2l^2, R) ) dot Delta s
$

这在各种模拟题中都是常用的结论。
