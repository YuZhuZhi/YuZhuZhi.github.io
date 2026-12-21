
#import "../../index.typ": tufted

= 第十一次作业：习题三之 27、28、习题四之 1

== 习题三之 27

#tufted.problem[
  设无穷矩阵 $(a_(i j))$ 满足条件
  $
    sum_(i=1)^infinity sum_(j=1)^infinity abs(a_(i j))^2 < infinity,
  $
  定义算子 $T: l^2 -> l^2$，$y = T x$，其中 $x = {xi_k}$，$y = {eta_k}$，$eta_n = sum_(k=1)^infinity a_(n k) xi_k (n = 1,2,...)$。证明 $T$ 是紧算子。
]

首先证明 $T$ 是有界线性算子。任取 $x=(xi_k) in l^2$，由 Cauchy-Schwarz 不等式，对每个 $n$，有
$
  abs(eta_n)^2
  = abs(sum_(k=1)^infinity a_(n k) xi_k)^2
  <= (sum_(k=1)^infinity abs(a_(n k))^2)
     (sum_(k=1)^infinity abs(xi_k)^2).
$
对 $n$ 求和，得到
$
  norm(T x)_2^2
  <= (sum_(n=1)^infinity sum_(k=1)^infinity abs(a_(n k))^2) norm(x)_2^2.
$
因此 $T x in l^2$，且 $T$ 有界。由级数的线性性可知 $T$ 也是线性的。

下面证明 $T$ 紧。对每个正整数 $N$，定义截断算子 $T_(N): l^2 -> l^2$：
$
  T_(N) x = (eta_1,eta_2,dots,eta_N,0,0,dots).
$
由于 $T_(N)$ 的值域包含于有限维子空间 $op("span"){e_1,dots,e_N}$，且 $T_(N)$ 有界，故 $T_(N)$ 是有限秩紧算子。

另一方面，对任意 $x in l^2$，由 Cauchy-Schwarz 不等式，
$
  norm((T-T_(N))x)_2^2
  &= sum_(n=N+1)^infinity abs(sum_(k=1)^infinity a_(n k) xi_k)^2 \
  &<= (sum_(n=N+1)^infinity sum_(k=1)^infinity abs(a_(n k))^2) norm(x)_2^2.
$
因此
$
  norm(T-T_(N))
  <= (sum_(n=N+1)^infinity sum_(k=1)^infinity abs(a_(n k))^2)^(1/2) -> 0.
$

即 $T_(N)$ 在算子范数下收敛于 $T$。由于紧算子在算子范数下的极限仍是紧算子，故 $T$ 是紧算子。


== 习题三之 28

#tufted.problem[
  设 ${T_(n)}$ 是 Banach 空间 $X$ 上的紧算子列，且强收敛于线性算子 $T$，试举例说明 $T$ 不必是紧算子。
]

取 $X=l^2$，对每个正整数 $n$，定义算子 $T_(n): l^2 -> l^2$：
$
  T_(n)(xi_1,xi_2,dots)=(xi_1,dots,xi_n,0,0,dots).
$

显然 $T_(n)$ 是有界线性算子，且其值域包含于有限维子空间 $op("span"){e_1,dots,e_n}$，故 $T_(n)$ 是有限秩紧算子。

对任意 $x=(xi_k) in l^2$，有
$
  norm(T_(n) x-x)_2^2
  =sum_(k=n+1)^infinity abs(xi_k)^2 -> 0.
$
因此 $T_(n)$ 强收敛于恒等算子 $I$。

但 $I$ 不是紧算子。事实上，取 $l^2$ 中的标准正交基 ${e_n}$，则 $norm(e_n)_2=1$，而对任意 $m!=n$，有
$
  norm(I e_n-I e_m)_2
  =norm(e_n-e_m)_2=sqrt(2).
$
因此 ${I e_n}$ 不存在收敛子列，即 $I$ 不能将有界集映为相对紧集，故 $I$ 不是紧算子。

综上，紧算子列的强极限不一定是紧算子。


== 习题四之 1

#tufted.problem[
  设 $H_1, H_2, dots, H_n, dots$ 是一列内积空间，令
  $
    H = { {x_n}: x_n in H_n, sum_(n=1)^infinity norm(x_n)^2 < infinity }.
  $
  对于 $x_n, y_n in H$，定义
  $
    alpha {x_n} + beta {y_n} = {alpha x_n + beta y_n} wide (alpha, beta in bb(K)),\
    ({x_n}, {y_n}) = sum_(n=1)^infinity (x_n, y_n).
  $
  证明 $H$ 是内积空间，并且当每一个 $H_n$ 都是 Hilbert 空间时，$H$ 也是 Hilbert 空间。
]

首先证明 $H$ 是内积空间。

任取 $x=(x_n), y=(y_n) in H$ 及标量 $alpha,beta$。由各 $H_n$ 中的三角不等式，
$
  norm(alpha x_n+beta y_n)^2
  <= 2 abs(alpha)^2 norm(x_n)^2
    +2 abs(beta)^2 norm(y_n)^2.
$
两边对 $n$ 求和，由 $x,y in H$ 可知 $alpha x+beta y in H$。因此 $H$ 是线性空间。

下面验证内积的定义。由 Cauchy-Schwarz 不等式，
$
  sum_(n=1)^infinity abs((x_n,y_n))
  &<= sum_(n=1)^infinity norm(x_n) norm(y_n) \
  &<= (sum_(n=1)^infinity norm(x_n)^2)^(1/2)
      (sum_(n=1)^infinity norm(y_n)^2)^(1/2) < infinity.
$
故 $(x,y)=sum_(n=1)^infinity (x_n,y_n)$ 绝对收敛，因而定义良好。

由各 $H_n$ 的内积性质及级数的线性性，可知该内积满足线性性与共轭对称性。又因为
$
  (x,x)=sum_(n=1)^infinity norm(x_n)^2 >= 0,
$
且 $(x,x)=0$ 当且仅当每个 $x_n=0$，即 $x=0$，故满足正定性。因此 $H$ 是内积空间，其诱导范数为
$
  norm(x)=(sum_(n=1)^infinity norm(x_n)^2)^(1/2).
$

下面设每个 $H_n$ 都是 Hilbert 空间，证明 $H$ 完备。

任取 $H$ 中的 Cauchy 列 ${x^(m)}$，其中 $x^(m)=(x_n^(m))$。由于对任意 $n$，
$
  norm(x_n^(m)-x_n^(k))
  <= norm(x^(m)-x^(k)),
$
故对每个固定的 $n$，${x_n^(m)}_m$ 是 $H_n$ 中的 Cauchy 列。由 $H_n$ 完备，存在 $x_n in H_n$，使得 $x_n^(m) -> x_n$。

记 $x=(x_n)$。由于 ${x^(m)}$ 是 Cauchy 列，故有界，即存在 $C>0$，使得 $norm(x^(m))<=C$。对任意正整数 $N$，令 $m->infinity$，得
$
  sum_(n=1)^N norm(x_n)^2
  =lim_(m->infinity) sum_(n=1)^N norm(x_n^(m))^2
  <=C^2.
$
再令 $N->infinity$，可知 $sum_(n=1)^infinity norm(x_n)^2<=C^2$，因此 $x in H$。

最后证明 $x^(m)->x$。任取 $epsilon>0$，由于 ${x^(m)}$ 是 Cauchy 列，存在 $M$，当 $m,k>=M$ 时，
$
  sum_(n=1)^infinity norm(x_n^(m)-x_n^(k))^2<epsilon^2.
$
固定 $m>=M$，对任意 $N$，先将前 $N$ 项中的 $k$ 取极限，得到
$
  sum_(n=1)^N norm(x_n^(m)-x_n)^2<=epsilon^2.
$
再令 $N->infinity$，得 $norm(x^(m)-x)<=epsilon$。故 $x^(m)->x$，即 $H$ 中任意 Cauchy 列均收敛。

因此 $H$ 完备，从而当每个 $H_n$ 都是 Hilbert 空间时，$H$ 也是 Hilbert 空间。

#line()
