
#import "../../index.typ": tufted

= 第九次作业：习题三之 10、11、13、4、16、17

== 习题三之 10

#tufted.problem[
  设 $X$ 是 Banach 空间，$A, B$ 是 $X$ 的闭子空间，且 $X = A + B$。证明存在常数 $M$ 使得每一个 $x in X$ 有表示 $x = a + b$，其中 $a in A, b in B$，并且
  $
    norm(a) + norm(b) <= M norm(x).
  $
]

由于 $A,B$ 是 Banach 空间 $X$ 的闭子空间，故它们均为 Banach 空间。在 $A times B$ 上定义范数 $norm((a,b))_1=norm(a)+norm(b)$，则 $A times B$ 也是 Banach 空间。

定义线性算子 $T: A times B -> X$，$T(a,b)=a+b$。由于 $norm(T(a,b)) <= norm(a)+norm(b)=norm((a,b))_1$，故 $T$ 有界；又由 $X=A+B$，可知 $T$ 是满射。

根据开映射定理，存在 $r>0$，使得
$
  B_(X) (0,r) subset T(B_(A times B)(0,1)).
$

任取 $x in X$。若 $x=0$，取 $a=b=0$ 即可。若 $x!=0$，令 $y=r x/(2 norm(x))$，则 $norm(y)=r/2<r$。故存在 $(a_0,b_0) in A times B$，满足 $a_0+b_0=y$ 且 $norm(a_0)+norm(b_0)<1$。

令 $a=2 norm(x)a_0/r$，$b=2 norm(x)b_0/r$，则 $a+b=x$，并且
$
  norm(a)+norm(b)
  = (2 norm(x))/r (norm(a_0)+norm(b_0))
  < 2/r norm(x).
$

取 $M=2/r$，即得所证结论。

== 习题三之 11

#tufted.problem[
  设 $X, Y$ 是 Banach 空间，$T: X -> Y$ 是线性算子并且对任意 $x_n in X$，当 $x_n -> 0 (n -> infinity)$ 时，对于每一个 $f in Y^*$，
  $
    f(T x_n) -> 0 (n -> infinity).
  $
  证明 $T$ 是连续的。
]

利用闭图像定理证明。设 ${x_n} subset X$，满足 $x_n -> x$ 且 $T x_n -> y$，只需证明 $y=T x$。

由于 $x_n-x -> 0$，由题设，对任意 $f in Y^*$，有 $f(T(x_n-x)) -> 0$，即 $f(T x_n) -> f(T x)$。另一方面，由 $T x_n -> y$ 及 $f$ 的连续性，得到 $f(T x_n) -> f(y)$。因此
$
  f(y-T x)=0, quad forall f in Y^*.
$

由 Hahn-Banach 定理，连续线性泛函能够分离点，故 $y-T x=0$，即 $y=T x$。

因此 $T$ 的图像具有序列闭性。由于 $X times Y$ 是度量空间，故 $T$ 的图像是闭集。又因为 $X,Y$ 均为 Banach 空间，根据闭图像定理，$T$ 是有界线性算子，从而连续。

== 习题三之 13

#tufted.problem[
  设 $X$ 是赋范空间，$f$ 是 $X$ 上的线性泛函，证明 $f$ 是有界的，当且仅当 $f$ 的零空间 $cal(N)(f) = {x in X: f(x) = 0}$ 是闭子空间。
]

（1）*必要性*：若 $f$ 有界，则 $f$ 连续。由于 ${0}$ 是标量域中的闭集，故 $cal(N)(f)=f^(-1)({0})$ 是闭集。又由线性性可知 $cal(N)(f)$ 是线性子空间，因此它是闭子空间。

（2）*充分性*：设 $cal(N)(f)$ 是闭子空间。若 $f=0$，结论显然。若 $f!=0$，取 $x_0 in X$，使得 $f(x_0)=1$。由于 $x_0 in.not cal(N)(f)$ 且零空间闭，存在 $d>0$，使得
$
  norm(x_0-z)>=d, quad forall z in cal(N)(f).
$

任取 $x in X$。若 $f(x)=0$，则 $abs(f(x))<=norm(x)/d$ 显然成立；若 $f(x)!=0$，由线性性，
$
  f(x_0-x/f(x))=1-1=0,
$
故 $x_0-x/f(x) in cal(N)(f)$。于是
$
  norm(x)/abs(f(x))
  =norm(x_0-(x_0-x/f(x)))>=d.
$
因此 $abs(f(x))<=norm(x)/d$ 对所有 $x in X$ 成立，故 $f$ 有界。

综上，$f$ 有界当且仅当 $cal(N)(f)$ 是闭子空间。

== 习题三之 4

#tufted.problem[
  设 $X$ 是 Banach 空间，证明如果 $X^*$ 是可分的，则 $X$ 也是可分的。
]

若 $X={0}$，结论显然。以下设 $X!={0}$。

由于 $X^*$ 可分，存在可数稠密子集 ${f_n} subset X^*$。对每个 $f_n!=0$，由范数定义，可取 $x_n in X$，使得
$
  norm(x_n)=1,
  quad abs(f_n(x_n))>=1/2 norm(f_n).
$
当 $f_n=0$ 时，任取单位向量 $x_n$。

令 $Y=overline(op("span"){x_n:n>=1})$，下面证明 $Y=X$。

反设 $Y!=X$，则 $Y$ 是 $X$ 的真闭子空间。由 Hahn-Banach 定理，存在 $f in X^*$，满足 $f!=0$ 且 $f|_Y=0$。

由 ${f_n}$ 的稠密性，可取子列 ${f_(n_j)}$，使得 $norm(f_(n_j)-f)->0$。由于 $x_(n_j) in Y$，有 $f(x_(n_j))=0$，从而
$
  1/2 norm(f_(n_j))
  <= abs(f_(n_j)(x_(n_j)))
  <= norm(f_(n_j)-f).
$
于是
$
  norm(f)
  <= norm(f-f_(n_j))+norm(f_(n_j))
  <= 3 norm(f-f_(n_j)) -> 0,
$
与 $f!=0$ 矛盾。因此 $Y=X$。

取所有 $x_n$ 的有限有理系数线性组合构成集合
$
  D={sum_(k=1)^m r_k x_k:
    m in NN, r_k in QQ}.
$
由于 $D$ 可数，且有理数在实数中稠密，故 $overline(D)=Y=X$，因此 $X$ 可分。

若 $X$ 是复赋范空间，将 $QQ$ 换为 $QQ+i QQ$ 即可。

== 习题三之 16

#tufted.problem[
  设 $X$ 是赋范空间，$x_k in X (k=1,...,n)$，$a_1, a_2, ..., a_n$ 是一组数并且满足条件：存在常数 $M$，使得对任意 $t_1, t_2, ..., t_n$，都有
  $
    abs(sum_(k=1)^n t_k a_k)
    <= M norm(sum_(k=1)^n t_k x_k).
  $
  证明存在 $X$ 上的线性泛函 $f$，使得：
  + $f(x_k) = a_k wide (k=1,...,n)$；
  + $norm(f) <= M$。
]

令 $Y=op("span"){x_1,dots,x_n}$，在 $Y$ 上定义
$
  f_0(sum_(k=1)^n t_k x_k)=sum_(k=1)^n t_k a_k.
$

首先证明 $f_0$ 良定义。若 $sum_(k=1)^n t_k x_k=sum_(k=1)^n s_k x_k$，则由题设，
$
  abs(sum_(k=1)^n (t_k-s_k)a_k)
  <= M norm(sum_(k=1)^n (t_k-s_k)x_k)=0.
$
故 $sum_(k=1)^n t_k a_k=sum_(k=1)^n s_k a_k$，即 $f_0$ 的取值与表示方式无关。

由定义易知 $f_0$ 具有线性性。又由题设，对任意 $y=sum_(k=1)^n t_k x_k in Y$，有
$
  abs(f_0(y))
  =abs(sum_(k=1)^n t_k a_k)
  <= M norm(y).
$
因此 $f_0$ 是 $Y$ 上的有界线性泛函，且 $norm(f_0)<=M$。

由 Hahn-Banach 延拓定理，存在 $f in X^*$，使得 $f|_Y=f_0$ 且 $norm(f)=norm(f_0)<=M$。特别地，
$
  f(x_k)=f_0(x_k)=a_k,
  quad k=1,dots,n.
$
故结论成立。

== 习题三之 17

#tufted.problem[
  设 $(X, norm(dot))$ 是可分的赋范空间。证明存在可数子集 $Phi subset X^*$，使得对于每一个 $x in X$ 有
  $
    norm(x)=sup_(f in Phi) abs(f(x)).
  $
]

若 $X={0}$，取 $Phi={0}$，结论显然。以下设 $X!={0}$。

由于 $X$ 可分，其单位球面 $S={x in X:norm(x)=1}$ 也是可分的。故存在可数稠密子集 ${x_n} subset S$。

由 Hahn-Banach 定理，对每个 $x_n$，存在 $f_n in X^*$，满足
$
  norm(f_n)=1, quad f_n(x_n)=1.
$
令 $Phi={f_n:n>=1}$，则 $Phi$ 是可数集。

任取 $x in X$，由 $norm(f_n)=1$，有 $abs(f_n(x))<=norm(x)$，故
$
  sup_(f in Phi) abs(f(x))<=norm(x).
$

下面证明反向不等式。若 $x=0$，结论显然；若 $x!=0$，令 $u=x/norm(x) in S$。由于 ${x_n}$ 在 $S$ 中稠密，对任意 $epsilon>0$，存在 $n$，使得 $norm(u-x_n)<epsilon$。

于是
$
  abs(f_n(u))
  &>=abs(f_n(x_n))-abs(f_n(u-x_n)) \
  &>=1-norm(f_n) norm(u-x_n) \
  &>1-epsilon.
$
因此
$
  sup_(f in Phi) abs(f(x))
  >=abs(f_n(x))
  >(1-epsilon) norm(x).
$
令 $epsilon -> 0$，得 $sup_(f in Phi) abs(f(x))>=norm(x)$。

结合两边不等式，最终得到
$
  norm(x)=sup_(f in Phi) abs(f(x)),
  quad forall x in X.
$
故结论成立。

#line()