
#import "../../index.typ": tufted


= 第十次作业：习题三之 3、5、18、19、20、22、23

== 习题三之 3

#tufted.problem[
  证明 Banach 空间 $X$ 是自反的，当且仅当 $X^*$ 是自反的。
]

记 $J_(X): X -> (X^*)^*$ 为典范嵌入，即 $J_(X)(x)(f)=f(x)$。

（1）*必要性*：设 $X$ 自反，则 $J_(X)$ 是满射。任取 $F in ((X^*)^*)^*$，定义 $f in X^*$ 为 $f(x)=F(J_(X)(x))$。由于 $J_(X)$ 是满射，对任意 $x^(**) in (X^*)^*$，存在 $x in X$ 使得 $x^(**)=J_(X)(x)$，于是
$
  J_(X^*)(f)(x^(**))
  =x^(**)(f)=f(x)=F(x^(**)).
$
故 $J_(X^*)(f)=F$，即 $J_(X^*)$ 是满射，因此 $X^*$ 自反。

（2）*充分性*：设 $X^*$ 自反。由于 $X$ 是 Banach 空间，且 $J_(X)$ 是等距嵌入，故 $J_(X)(X)$ 是 $(X^*)^*$ 的闭子空间。

反设 $J_(X)(X)!=(X^*)^*$。由 Hahn-Banach 定理，存在非零泛函 $F in ((X^*)^*)^*$，使得 $F(J_(X)(x))=0$ 对所有 $x in X$ 成立。

由于 $X^*$ 自反，存在 $f in X^*$，使得 $F=J_(X^*)(f)$。于是
$
  0=F(J_(X)(x))=J_(X)(x)(f)=f(x),
  quad forall x in X.
$
这表明 $f=0$，从而 $F=0$，矛盾。因此 $J_(X)(X)=(X^*)^*$，即 $X$ 自反。

综上，$X$ 自反当且仅当 $X^*$ 自反。


== 习题三之 5

#tufted.problem[
  证明空间 $L^1[a,b]$ 及 $l^1$ 不是自反的。
]

利用自反 Banach 空间的性质：若 $X$ 自反，则其闭单位球在弱拓扑下紧，因此每个 $f in X^*$ 都能在闭单位球上达到其范数。下面分别构造不达到范数的有界线性泛函。

（1）对于 $l^1$，定义
$
  f(x)=sum_(n=1)^infinity (1-1/n) xi_n,
  quad x=(xi_n) in l^1.
$
显然 $f$ 是有界线性泛函，且 $norm(f)=sup_n (1-1/n)=1$。但对任意 $norm(x)_1=1$，有
$
  abs(f(x))
  <=sum_(n=1)^infinity (1-1/n) abs(xi_n)
  =1-sum_(n=1)^infinity abs(xi_n)/n<1.
$
故 $f$ 在闭单位球上不能达到其范数，因此 $l^1$ 不是自反空间。

（2）对于 $L^1[a,b]$，设 $a<b$，令 $phi(t)=(t-a)/(b-a)$，定义
$
  F(x)=integral_a^b phi(t)x(t) dif t.
$
由 Hölder 不等式，$abs(F(x))<=norm(x)_1$，故 $norm(F)<=1$。取 $x_h=bb(1)_[b-h,b]/h$，其中 $0<h<b-a$，则 $norm(x_h)_1=1$，且
$
  F(x_h)=1-h/(2(b-a)) -> 1
  quad (h -> 0^+).
$
因此 $norm(F)=1$。

另一方面，由于 $0<=phi(t)<1$ 在 $[a,b)$ 上成立，对任意 $norm(x)_1=1$，有
$
  abs(F(x))
  <=integral_a^b phi(t) abs(x(t)) dif t
  <integral_a^b abs(x(t)) dif t=1.
$
故 $F$ 也不能在闭单位球上达到其范数，因此 $L^1[a,b]$ 不是自反空间。


== 习题三之 18

#tufted.problem[
  设 $X$ 是赋范空间，$x_0, x_n in X (n = 1,2,...)$。证明若 $x_n attach(->, t: W) x_0 (n -> infinity)$，则存在 ${x_n}$ 的有穷线性组合序列强收敛于 $x_0$。
]

实际上可以证明更强的结论：存在 ${x_n}$ 的有限凸组合序列强收敛于 $x_0$。

对每个正整数 $N$，令
$
  C_N=overline(op("conv"){x_n:n>=N}),
$
其中 $op("conv")$ 表示凸包。下面证明 $x_0 in C_N$。

反设 $x_0 in.not C_N$。由于 $C_N$ 是非空闭凸集，由 Hahn-Banach 分离定理，存在 $f in X^*$ 及实数 $alpha$，使得
$
  Re f(x_0)>alpha>=sup_(z in C_N) Re f(z).
$
特别地，对所有 $n>=N$，有 $Re f(x_n)<=alpha$。但由 $x_n attach(->, t: W) x_0$，可知 $f(x_n)->f(x_0)$，与上式矛盾。因此 $x_0 in C_N$。

由闭包的定义，对每个 $N$，存在有限凸组合
$
  y_N=sum_(k=1)^(m_N) lambda_(N,k) x_(n_(N,k)),
$
其中 $n_(N,k)>=N$，$lambda_(N,k)>=0$，且 $sum_(k=1)^(m_N) lambda_(N,k)=1$，使得
$
  norm(y_N-x_0)<1/N.
$
于是 $norm(y_N-x_0)->0$，即 $y_N -> x_0$。

故存在 ${x_n}$ 的有穷线性组合序列强收敛于 $x_0$。


== 习题三之 19

#tufted.problem[
  设 $M$ 是赋范空间 $X$ 的闭子空间，$x_0 in X$ 是 $M$ 中某个弱收敛点列的极限，证明 $x_0 in M$。
]

设 ${x_n} subset M$，且 $x_n attach(->, t: W) x_0$。

反设 $x_0 in.not M$。由于 $M$ 是闭子空间，由 Hahn-Banach 定理，存在 $f in X^*$，使得
$
  f|_M=0,
  quad f(x_0)=1.
$

由于 $x_n in M$，故 $f(x_n)=0$ 对所有 $n$ 成立。另一方面，由 $x_n attach(->, t: W) x_0$，可知 $f(x_n)->f(x_0)=1$，矛盾。

因此 $x_0 in M$，即闭子空间包含其所有弱收敛点列的极限。


== 习题三之 20

#tufted.problem[
  设 $X$ 是一致凸赋范空间，$x_0, x_n in X (n = 1,2,...)$。证明若 $x_n attach(->, t: W) x_0 (n -> infinity)$ 且 $norm(x_n) -> norm(x_0) (n -> infinity)$，则 $x_n -> x_0 (n -> infinity)$。
]

若 $x_0=0$，则由 $norm(x_n)->norm(x_0)=0$，立即得到 $x_n->x_0$。

下面设 $x_0!=0$，记 $r=norm(x_0)>0$。由于 $norm(x_n)->r$，当 $n$ 充分大时 $norm(x_n)>0$。令 $u_n=x_n/norm(x_n)$，$u=x_0/r$，则 $norm(u_n)=norm(u)=1$，且由弱收敛及范数收敛可知 $u_n attach(->, t: W) u$。

由 Hahn-Banach 定理，存在 $f in X^*$，使得 $norm(f)=1$ 且 $f(u)=1$。因此 $f(u_n)->1$，从而
$
  1>=norm((u_n+u)/2)
  >=Re f((u_n+u)/2) -> 1.
$
故 $norm((u_n+u)/2)->1$。

下面证明 $norm(u_n-u)->0$。反设不然，则存在 $epsilon>0$ 及子列 ${u_(n_k)}$，使得 $norm(u_(n_k)-u)>=epsilon$。由一致凸性，存在 $delta>0$，满足
$
  norm((u_(n_k)+u)/2)<=1-delta,
$
这与 $norm((u_n+u)/2)->1$ 矛盾。因此 $norm(u_n-u)->0$。

最后，由 $x_n=norm(x_n)u_n$ 及 $x_0=r u$，有
$
  norm(x_n-x_0)
  <=norm(x_n) norm(u_n-u)
    +abs(norm(x_n)-r) -> 0.
$
故 $x_n->x_0$。


== 习题三之 22

#tufted.problem[
  证明空间 $l^p (1 < p < infinity)$ 上的有界线性泛函的一般形式为
  $
    f(x)=sum_(k=1)^infinity alpha_k xi_k,
    wide (x=(xi_k) in l^p),
  $
  其中 $y=(alpha_k) in l^q$，$1/p+1/q=1$，并且
  $
    norm(f)=(sum_(k=1)^infinity abs(alpha_k)^q)^(1/q),
    wide (l^p)^*=l^q.
  $
]

任取 $f in (l^p)^*$，记 $e_k$ 为第 $k$ 个标准基向量，令 $alpha_k=f(e_k)$。由于有限支撑序列在 $l^p$ 中稠密，对任意 $x=(xi_k) in l^p$，有
$
  f(x)=lim_(N->infinity) sum_(k=1)^N xi_k f(e_k)
  =sum_(k=1)^infinity alpha_k xi_k.
$

下面证明 $(alpha_k) in l^q$。对每个 $k$，选取标量 $lambda_k$，满足 $abs(lambda_k)=1$ 且 $alpha_k lambda_k=abs(alpha_k)$。对任意正整数 $N$，令 $x^(N)$ 的前 $N$ 个坐标为 $xi_k=lambda_k abs(alpha_k)^(q-1)$，其余坐标为零。

由 $(q-1)p=q$，有
$
  f(x^(N))=sum_(k=1)^N abs(alpha_k)^q,
  quad
  norm(x^(N))_p=(sum_(k=1)^N abs(alpha_k)^q)^(1/p).
$
利用 $abs(f(x^(N)))<=norm(f) norm(x^(N))_p$，得到
$
  (sum_(k=1)^N abs(alpha_k)^q)^(1/q)
  <=norm(f).
$
由于 $N$ 任意，令 $N->infinity$，可知 $(alpha_k) in l^q$，且 $norm((alpha_k))_q<=norm(f)$。

另一方面，由 Hölder 不等式，对任意 $x in l^p$，
$
  abs(f(x))
  <=sum_(k=1)^infinity abs(alpha_k xi_k)
  <=norm((alpha_k))_q norm(x)_p.
$
故 $norm(f)<=norm((alpha_k))_q$。结合两边不等式，得到
$
  norm(f)=(sum_(k=1)^infinity abs(alpha_k)^q)^(1/q).
$

反之，任取 $(alpha_k) in l^q$，由 Hölder 不等式可知 $f(x)=sum_(k=1)^infinity alpha_k xi_k$ 对所有 $x in l^p$ 绝对收敛，并定义了有界线性泛函。

由于系数 $alpha_k=f(e_k)$ 唯一确定，故上述对应是一一的等距线性对应，因此
$
  (l^p)^* tilde.equiv l^q,
  quad 1/p+1/q=1.
$


== 习题三之 23

#tufted.problem[
  证明 $(c_0)^*=l^1$。
]

任取 $f in (c_0)^*$，记 $e_k$ 为第 $k$ 个标准基向量，令 $alpha_k=f(e_k)$。由于有限支撑序列在 $c_0$ 中稠密，对任意 $x=(xi_k) in c_0$，有
$
  f(x)=lim_(N->infinity) sum_(k=1)^N alpha_k xi_k.
$

下面证明 $(alpha_k) in l^1$。对每个 $k$，选取标量 $lambda_k$，满足 $abs(lambda_k)=1$ 且 $alpha_k lambda_k=abs(alpha_k)$。令 $x^(N)=(lambda_1,dots,lambda_N,0,dots)$，则 $x^(N) in c_0$，且 $norm(x^(N))_infinity=1$。

由 $f$ 的有界性，
$
  sum_(k=1)^N abs(alpha_k)
  =f(x^(N))
  <=norm(f) norm(x^(N))_infinity
  =norm(f).
$
令 $N->infinity$，得
$
  sum_(k=1)^infinity abs(alpha_k)<=norm(f)<infinity.
$
故 $(alpha_k) in l^1$。

另一方面，对任意 $x in c_0$，由 $abs(xi_k)<=norm(x)_infinity$，有
$
  abs(f(x))
  <=sum_(k=1)^infinity abs(alpha_k xi_k)
  <=norm((alpha_k))_1 norm(x)_infinity.
$
因此 $norm(f)<=norm((alpha_k))_1$。结合上述不等式，得到
$
  norm(f)=sum_(k=1)^infinity abs(alpha_k).
$

反之，任取 $(alpha_k) in l^1$，定义 $f(x)=sum_(k=1)^infinity alpha_k xi_k$。由于
$
  abs(f(x))<=norm((alpha_k))_1 norm(x)_infinity,
$
故 $f$ 是 $c_0$ 上的有界线性泛函。

由于 $alpha_k=f(e_k)$ 唯一确定，因此上述对应是一一的等距线性对应，故
$
  (c_0)^* tilde.equiv l^1.
$

#line()
