
#import "../../index.typ": tufted
#let H = [Hilbert 空间]

= 第十二次作业：习题四之 2、4、5、8、10、11、13、14

== 习题四之 2

#tufted.problem[
  设 $H$ 为 Hilbert 空间，$M$ 是 $H$ 的闭子空间。证明 $M$ 为 $H$ 上某个非零连续线性泛函的零空间，当且仅当 $M^perp$ 是一维子空间。
]

（1）*必要性*：设存在非零连续线性泛函 $f in H^*$，使得 $M=cal(N)(f)$。由 Riesz 表示定理，存在唯一的 $y in H$，使得 $f(x)=(x,y)$ 对任意 $x in H$ 成立。由于 $f!=0$，故 $y!=0$。于是 $M={x in H:(x,y)=0}={y}^perp$。因此
$
  M^perp=({y}^perp)^perp=op("span"){y},
$
即 $M^perp$ 是一维子空间。

（2）*充分性*：设 $M^perp$ 是一维子空间，则存在 $y!=0$，使得 $M^perp=op("span"){y}$。由于 $M$ 是闭子空间，由正交补定理，
$
  M=(M^perp)^perp={x in H:(x,y)=0}.
$
定义 $f(x)=(x,y)$，则 $f$ 是连续线性泛函，且 $norm(f)=norm(y)>0$。显然 $cal(N)(f)=M$，故结论成立。


== 习题四之 4

#tufted.problem[
  设 $M$ 是 Hilbert 空间 $H$ 中的非空子集，证明 $(M^perp)^perp$ 是包含 $M$ 的最小闭子空间。
]

记 $N=overline(op("span")(M))$，即 $M$ 的线性张成的闭包。显然 $N$ 是包含 $M$ 的闭子空间。

由正交补的定义，$M^perp=N^perp$。事实上，若 $x in M^perp$，则 $(x,y)=0$ 对所有 $y in M$ 成立，由内积的线性性及连续性，该等式对所有 $y in N$ 仍成立，故 $x in N^perp$；反向包含关系由 $M subset N$ 立即得到。

由于 $N$ 是闭子空间，根据正交分解定理，$H=N plus.o N^perp$，因此
$
  (M^perp)^perp=(N^perp)^perp=N
  =overline(op("span")(M)).
$

任取包含 $M$ 的闭子空间 $L$，由于 $M subset L$，必有 $op("span")(M) subset L$，再由 $L$ 的闭性，得 $N subset L$。因此 $(M^perp)^perp$ 是包含 $M$ 的最小闭子空间。


== 习题四之 5

#tufted.problem[
  设 $H$ 是内积空间，$M$ 是 $H$ 的线性子空间。证明如果对于每一 $x in H$，它在 $M$ 上的正交投影存在，则 $M$ 必是闭子空间。
]

任取 $x in overline(M)$。由题设，$x$ 在 $M$ 上存在正交投影 $y in M$，即 $x-y in M^perp$。

由于 $x in overline(M)$ 且 $y in M subset overline(M)$，故 $x-y in overline(M)$。另一方面，由内积的连续性，$x-y$ 与 $M$ 正交意味着它与 $overline(M)$ 正交。因此
$
  (x-y,x-y)=0,
$
从而 $x=y in M$。

故 $overline(M) subset M$。结合 $M subset overline(M)$，得到 $M=overline(M)$，因此 $M$ 是闭子空间。


== 习题四之 8

#tufted.problem[
  设 $H$ 是 #H，$x_0,x_n in H (n=1,2,...)$。当 $n->infinity$ 时，$x_n attach(->, t: W) x_0$，且 $norm(x_n)->norm(x_0)$。证明 $x_n->x_0 (n->infinity)$。
]

由于 $x_n attach(->, t: W) x_0$，根据弱收敛的定义，对任意 $y in H$，有 $(x_n,y)->(x_0,y)$。特别地，取 $y=x_0$，得到 $(x_n,x_0)->(x_0,x_0)=norm(x_0)^2$。

又由题设 $norm(x_n)->norm(x_0)$，利用内积诱导范数的性质，
$
  norm(x_n-x_0)^2
  &=norm(x_n)^2+norm(x_0)^2-2 Re (x_n,x_0) \
  &-> norm(x_0)^2+norm(x_0)^2-2 norm(x_0)^2=0.
$

因此 $norm(x_n-x_0)->0$，即 $x_n->x_0$。


== 习题四之 10

#tufted.problem[
  求 $min_(alpha,beta,gamma) integral_(-1)^1 abs(t^3-alpha-beta t-gamma t^2)^2 dif t$。
]

在 Hilbert 空间 $L^2[-1,1]$ 中，令 $M=op("span"){1,t,t^2}$。原问题等价于求函数 $t^3$ 在子空间 $M$ 上的最佳逼近。

由于 $M$ 是有限维闭子空间，由正交投影定理，存在唯一的 $p(t)=alpha+beta t+gamma t^2 in M$，使得 $t^3-p(t)$ 与 $M$ 正交，即
$
  cases(
    integral_(-1)^1 (t^3-alpha-beta t-gamma t^2) dif t=0,
    integral_(-1)^1 (t^3-alpha-beta t-gamma t^2)t dif t=0,
    integral_(-1)^1 (t^3-alpha-beta t-gamma t^2)t^2 dif t=0.
  )
$

利用奇函数在对称区间上的积分为零，以及 $integral_(-1)^1 t^(2k) dif t=2/(2k+1)$，得到
$
  cases(
    2 alpha+2/3 gamma=0,
    2/5-2/3 beta=0,
    2/3 alpha+2/5 gamma=0.
  )
$
解得 $alpha=0$，$beta=3/5$，$gamma=0$。故最佳逼近为 $p(t)=3/5 t$。

将其代入原式，得到
$
  min integral_(-1)^1 abs(t^3-alpha-beta t-gamma t^2)^2 dif t
  &=integral_(-1)^1 (t^3-3/5 t)^2 dif t \
  &=integral_(-1)^1 (t^6-6/5 t^4+9/25 t^2) dif t \
  &=2/7-12/25+6/25=8/175.
$

因此，最小值为 $8/175$，当且仅当 $alpha=0$、$beta=3/5$、$gamma=0$ 时取得。


== 习题四之 11

#tufted.problem[
  设 $T$ 是 #H $H$ 上的线性算子且对所有 $x,y in H$，$(T x,y)=(x,T y)$。证明 $T$ 是有界算子。
]

利用闭图像定理证明。设 ${x_n} subset H$，满足 $x_n->x$ 且 $T x_n->z$，只需证明 $z=T x$。

任取 $y in H$，由内积的连续性及题设条件，
$
  (z,y)
  &=lim_(n->infinity)(T x_n,y) \
  &=lim_(n->infinity)(x_n,T y) \
  &=(x,T y)=(T x,y).
$
因此 $(z-T x,y)=0$ 对所有 $y in H$ 成立。取 $y=z-T x$，得到 $norm(z-T x)^2=0$，故 $z=T x$。

于是 $T$ 的图像具有序列闭性。由于 $H times H$ 是度量空间，故 $T$ 的图像是闭集。又因为 $H$ 是 Banach 空间，由闭图像定理，$T$ 是有界线性算子。


== 习题四之 13

#tufted.problem[
  设 $H$ 是 #H。$phi(x,y)$ 是定义在 $H times H$ 上的泛函且关于 $x$ 是线性的，关于 $y$ 是共轭线性的，并且存在常数 $C$，使得 $abs(phi(x,y))<=C norm(x)norm(y)$。证明：
  + 存在唯一算子 $A in cal(B)(H)$，使得对所有 $x,y in H$，
  $
    phi(x,y)=(A x,y) quad "且" quad norm(A)=norm(phi).
  $
  其中 $norm(phi)=sup_(norm(x)=1, norm(y)=1) abs(phi(x,y))$。
  + 如果 $phi(y,x)=overline(phi(x,y))$，则由上题 (1) 决定的有界线性算子 $A$ 是自共轭的。
]

（1）任取 $x in H$，定义 $g_(x)(y)=overline(phi(x,y))$。由于 $phi$ 关于第二个变量共轭线性，故 $g_(x)$ 关于 $y$ 线性，且 $abs(g_(x)(y))=abs(phi(x,y))<=C norm(x)norm(y)$。因此 $g_(x) in H^*$。

由 Riesz 表示定理，存在唯一的 $z_x in H$，使得 $g_(x)(y)=(y,z_x)$，即 $phi(x,y)=(z_x,y)$。

定义 $A x=z_x$，则 $phi(x,y)=(A x,y)$。由于 $phi$ 关于 $x$ 线性，对任意 $x_1,x_2 in H$ 及标量 $alpha,beta$，有
$
  (A(alpha x_1+beta x_2),y)
  =alpha(A x_1,y)+beta(A x_2,y).
$
由 $y$ 的任意性，得 $A(alpha x_1+beta x_2)=alpha A x_1+beta A x_2$，故 $A$ 是线性算子。

由内积的性质，
$
  norm(A x)
  =sup_(norm(y)=1) abs((A x,y))
  =sup_(norm(y)=1) abs(phi(x,y))
  <=norm(phi)norm(x).
$
故 $A$ 有界，且 $norm(A)<=norm(phi)$。另一方面，
$
  norm(phi)
  =sup_(norm(x)=1, norm(y)=1) abs((A x,y))
  =sup_(norm(x)=1) norm(A x)=norm(A).
$
因此 $norm(A)=norm(phi)$。

若另有算子 $B$ 满足 $phi(x,y)=(B x,y)$，则对任意 $x,y in H$，有 $((A-B)x,y)=0$。取 $y=(A-B)x$，即得 $(A-B)x=0$，故 $A=B$，唯一性得证。

（2）若 $phi(y,x)=overline(phi(x,y))$，则
$
  (A y,x)=phi(y,x)
  =overline(phi(x,y))=(y,A x).
$
交换 $x,y$，即得 $(A x,y)=(x,A y)$ 对任意 $x,y in H$ 成立。由于 $A$ 是有界线性算子，由伴随算子的定义，$A=A^*$，故 $A$ 自共轭。


== 习题四之 14

#tufted.problem[
  设 ${T_n}$ 是 #H $H$ 上的有界自共轭算子列且 $norm(T_n-T)->0 (n->infinity)$。证明 $T$ 也是自共轭的。
]

由于每个 $T_n$ 都是有界线性算子，且 $T_n$ 在算子范数下收敛于 $T$，故 $T$ 也是有界线性算子。

任取 $x,y in H$，由 $norm(T_n-T)->0$ 可知 $T_n x->T x$，$T_n y->T y$。又因为每个 $T_n$ 都是自共轭的，
$
  (T x,y)
  &=lim_(n->infinity)(T_n x,y) \
  &=lim_(n->infinity)(x,T_n y) \
  &=(x,T y).
$

因此 $(T x,y)=(x,T y)$ 对任意 $x,y in H$ 成立。由于 $T$ 有界，故 $T=T^*$，即 $T$ 是自共轭算子。

#line()
