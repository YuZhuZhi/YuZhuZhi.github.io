
#import "../../index.typ": tufted
#let T = [拓扑线性空间]
#let close(x) = $overline(#x)$
#let iff = [当且仅当]

= 第十三次作业：习题五之 1、4、6、10

== 习题五之 1

#tufted.problem[
  设 $X$ 是#T，$A,B,C,E$ 是 $X$ 的子集，证明：
  + $close(A) = ⋂_(V in cal(V)) (A+V)$，其中 $cal(V)$ 为所有 $0$ 的邻域构成的集合；
  + $close(A) + close(B) subset close(A + B)$；
  + 如果 $Y$ 是 $X$ 的子空间，则 $close(Y)$ 也是 $X$ 的子空间；
  + 如果 $C$ 是凸子集，则 $close(C)$ 及 $C^(0)$ 也是 $X$ 的凸子集；
  + 如果 $B$ 是平衡子集，则 $close(B)$ 也是 $X$ 的平衡子集；
  + 如果 $B$ 是平衡子集且 $0 in B^(0)$，则 $B^(0)$ 也是 $X$ 的平衡子集，并且举例说明，若不假设 $0 in B^(0)$，上述结论不成立；
  + 如果 $E$ 是有界子集，则 $close(E)$ 也是 $X$ 的有界子集。
]

（1）任取 $x in X$。由闭包的定义，$x in close(A)$ 当且仅当 $x$ 的任意邻域均与 $A$ 相交。由于 $X$ 是拓扑线性空间，$x$ 的所有形如 $x-V$ 的邻域构成 $x$ 的邻域基，其中 $V$ 取遍所有 $0$ 的邻域。因此
$
  x in close(A)
  &iff (x-V) ∩ A != emptyset, quad forall V in cal(V) \
  &iff x in A+V, quad forall V in cal(V) \
  &iff x in ⋂_(V in cal(V)) (A+V).
$
故 $close(A)=⋂_(V in cal(V)) (A+V)$。

（2）任取 $x in close(A)$，$y in close(B)$。对于任意 $0$ 的邻域 $V$，由加法运算的连续性，存在 $0$ 的邻域 $U$，使得 $U+U subset V$。

由（1）可知，存在 $a in A$、$b in B$ 及 $u,v in U$，使得 $x=a+u$，$y=b+v$。于是
$
  x+y=a+b+u+v in A+B+U+U subset A+B+V.
$
由 $V$ 的任意性及（1），得到 $x+y in close(A+B)$，故 $close(A)+close(B) subset close(A+B)$。

（3）由于 $Y$ 是线性子空间，故 $Y+Y=Y$。由（2）可得 $close(Y)+close(Y) subset close(Y+Y)=close(Y)$。

对于任意非零标量 $alpha$，映射 $x |-> alpha x$ 是同胚映射，因此 $alpha close(Y)=close(alpha Y)=close(Y)$。当 $alpha=0$ 时，由 $0 in Y subset close(Y)$，同样有 $alpha close(Y) subset close(Y)$。

故 $close(Y)$ 对加法和数乘均封闭，从而是 $X$ 的子空间。

（4）若 $C=emptyset$，结论显然。以下设 $C!=emptyset$。任取 $x,y in close(C)$ 及 $lambda in (0,1)$，由非零数乘映射的同胚性及（2），有
$
  lambda x+(1-lambda)y
  &in lambda close(C)+(1-lambda)close(C) \
  &=close(lambda C)+close((1-lambda)C) \
  &subset close(lambda C+(1-lambda)C) \
  &subset close(C).
$
最后一个包含关系由 $C$ 的凸性得到。当 $lambda=0$ 或 $lambda=1$ 时结论显然，故 $close(C)$ 是凸集。

再任取 $x,y in C^(0)$ 及 $lambda in (0,1)$。由于 $C^(0)$ 是开集，且非零数乘与平移均为同胚映射，故 $lambda C^(0)+(1-lambda)y$ 是包含 $lambda x+(1-lambda)y$ 的开集。由 $C$ 的凸性，
$
  lambda C^(0)+(1-lambda)y
  subset lambda C+(1-lambda)C subset C.
$
因此 $lambda x+(1-lambda)y in C^(0)$，故 $C^(0)$ 也是凸集。

（5）设 $B$ 是平衡子集，则对于任意满足 $abs(alpha)<=1$ 的标量 $alpha$，有 $alpha B subset B$。

当 $alpha!=0$ 时，由数乘映射的同胚性，
$
  alpha close(B)=close(alpha B) subset close(B).
$
当 $alpha=0$ 时，若 $B=emptyset$，结论显然；若 $B!=emptyset$，则由平衡性知 $0 in B subset close(B)$。因此对所有满足 $abs(alpha)<=1$ 的标量均有 $alpha close(B) subset close(B)$，故 $close(B)$ 是平衡子集。

（6）设 $B$ 是平衡子集且 $0 in B^(0)$。任取 $x in B^(0)$ 及满足 $abs(alpha)<=1$ 的标量 $alpha$。

当 $alpha!=0$ 时，$alpha B^(0)$ 是开集，且 $alpha B^(0) subset alpha B subset B$，因此 $alpha x in alpha B^(0) subset B^(0)$。当 $alpha=0$ 时，由条件知 $alpha x=0 in B^(0)$。故 $B^(0)$ 是平衡子集。

*反例*：取 $X=bb(R)^(2)$，令
$
  B = {(u,v) in bb(R)^(2): abs(v)<abs(u)} union {(0,0)}.
$
显然 $B$ 是平衡子集，但其内部为 $B^(0)={(u,v):abs(v)<abs(u)}$，且 $(0,0) in.not B^(0)$。

由于 $(1,0) in B^(0)$，但 $0 dot (1,0)=(0,0) in.not B^(0)$，故 $B^(0)$ 不是平衡子集。这说明条件 $0 in B^(0)$ 不能省略。

（7）设 $E$ 是有界子集。任取 $0$ 的邻域 $V$，由加法运算的连续性，存在对称的 $0$ 的邻域 $U$，使得 $U+U subset V$。

由（1）可知 $close(U) subset U+U subset V$。由于 $E$ 有界，存在 $r>0$，使得当标量 $alpha$ 满足 $abs(alpha)>=r$ 时，均有 $E subset alpha U$。

因此对于任意满足 $abs(alpha)>=r$ 的标量 $alpha$，由非零数乘映射的同胚性，
$
  close(E) subset close(alpha U)
  =alpha close(U) subset alpha V.
$
由 $V$ 的任意性，故 $close(E)$ 也是有界子集。


== 习题五之 4

#tufted.problem[
  设 $X$ 是复#T，$dim(X)=n$，证明 $X$ 到 $bb(C)^(n)$ 的同构射是同胚映射。
]

若 $n=0$，结论显然。以下设 $n>=1$。设 $S:X -> bb(C)^(n)$ 是线性同构，记 $e_(1),dots,e_(n)$ 为 $bb(C)^(n)$ 的标准基，令 $x_(k)=S^(-1)(e_(k))$，则 ${x_(1),dots,x_(n)}$ 是 $X$ 的一组基。

记 $T=S^(-1)$，则对任意 $z=(z_(1),dots,z_(n)) in bb(C)^(n)$，有
$
  T(z)=sum_(k=1)^(n) z_(k)x_(k).
$
由于拓扑线性空间中的加法与数乘运算连续，故 $T$ 是连续映射。

下面证明 $T^(-1)$ 连续。在 $bb(C)^(n)$ 中取单位球面 $K={z in bb(C)^(n):norm(z)=1}$。由于 $K$ 紧且 $T$ 连续，故 $T(K)$ 是 $X$ 中的紧集。又因为 $X$ 是 Hausdorff 空间，故 $T(K)$ 是闭集。

由 $T$ 的单射性知 $0 in.not T(K)$，因此存在 $0$ 的平衡邻域 $U$，使得 $U ∩ T(K)=emptyset$。

任取 $x in U$，令 $z=T^(-1)(x)$。若 $norm(z)>=1$，则由 $U$ 的平衡性，
$
  T(z/norm(z))=x/norm(z) in U.
$
但 $z/norm(z) in K$，故 $T(z/norm(z)) in T(K)$，与 $U ∩ T(K)=emptyset$ 矛盾。因此 $norm(T^(-1)(x))<1$。

对于任意 $epsilon>0$，$epsilon U$ 是 $0$ 的邻域，且当 $x in epsilon U$ 时，有 $norm(T^(-1)(x))<epsilon$。故 $T^(-1)$ 在 $0$ 处连续，由线性性知其在整个空间上连续。

综上，$T$ 与 $T^(-1)$ 均连续，因此 $T$ 及 $S$ 均为同胚映射。



== 习题五之 6

#tufted.problem[
  设 $x_(n)(t) (n=1,2,...)$，$x(t)$ 是 $[0,1]$ 上的连续函数，$x_(n)(t) -> x(t) (n->infinity) (t in [0,1])$，并且 $abs(x_(n)(t)) <= 1 (n=1,2,...; t in [0,1])$。证明存在 ${x_(n)}$ 的凸组合序列 ${y_(k)}$，使得 ${y_(k)}$ 在 $[0,1]$ 上一致收敛于 $x(t)$。
]

在 Banach 空间 $C[0,1]$ 中考虑一致范数 $norm(f)=sup_(t in [0,1]) abs(f(t))$。首先证明 $x_(n)$ 弱收敛于 $x$。

任取 $F in (C[0,1])^(*)$，由 Riesz 表示定理，存在有限符号测度或有限复测度 $mu$，使得对任意 $f in C[0,1]$，有
$
  F(f)=integral_([0,1]) f(t) dif mu(t).
$
由题设 $x_(n)(t)->x(t)$ 且 $abs(x_(n)(t))<=1$，可知 $abs(x(t))<=1$，从而 $abs(x_(n)(t)-x(t))<=2$。

记 $nu=abs(mu)$ 为 $mu$ 的全变差测度。由于 $nu$ 是有限正测度，根据 Lebesgue 控制收敛定理，
$
  abs(F(x_(n))-F(x))
  <= integral_([0,1]) abs(x_(n)(t)-x(t)) dif nu(t)
  ->0.
$
由 $F$ 的任意性，得到 $x_(n) attach(->, t: W) x$。

下面证明存在 ${x_(n)}$ 的有限凸组合序列强收敛于 $x$。对任意正整数 $k$，令
$
  C_(k)=close(op("conv"){x_(n):n>=k}),
$
其中 $op("conv")$ 表示凸包，则 $C_(k)$ 是 $C[0,1]$ 中的非空闭凸集。

反设 $x in.not C_(k)$，由 Hahn-Banach 分离定理，存在连续线性泛函 $G in (C[0,1])^(*)$ 及实数 $alpha$，使得
$
  Re G(x)>alpha>=sup_(z in C_(k)) Re G(z).
$
由于当 $n>=k$ 时，$x_(n) in C_(k)$，故 $Re G(x_(n))<=alpha$。令 $n->infinity$，由 $x_(n) attach(->, t: W) x$ 可知
$
  Re G(x)=lim_(n->infinity) Re G(x_(n))<=alpha,
$
与 $Re G(x)>alpha$ 矛盾。因此对于任意正整数 $k$，均有 $x in C_(k)$。

由闭包及凸包的定义，对每个正整数 $k$，存在有限凸组合
$
  y_(k)=sum_(j=1)^(m_(k)) lambda_(k,j)x_(n_(k,j)),
$
其中 $n_(k,j)>=k$，$lambda_(k,j)>=0$，$sum_(j=1)^(m_(k)) lambda_(k,j)=1$，使得 $norm(y_(k)-x)<1/k$。因此
$
  sup_(t in [0,1]) abs(y_(k)(t)-x(t))
  =norm(y_(k)-x)<1/k ->0.
$
故存在 ${x_(n)}$ 的凸组合序列 ${y_(k)}$，使得 ${y_(k)}$ 在 $[0,1]$ 上一致收敛于 $x(t)$。


== 习题五之 10

#tufted.theorem(label: <theo:习题五之10>)[][
  设 $X$ 是 Banach 空间，则 $X$ 是自反的，当且仅当 $X$ 中的闭单位球是弱紧的。
]

#tufted.problem[
  设 $X$ 是 Banach 空间，利用 @theo:习题五之10，证明 $X$ 是自反的，当且仅当 $X^(*)$ 是自反的。
]

（1）*必要性*：设 $X$ 是自反的 Banach 空间，记 $B_(X^(*))={f in X^(*):norm(f)<=1}$ 为 $X^(*)$ 的闭单位球。

由 Banach-Alaoglu 定理，$B_(X^(*))$ 在弱星拓扑 $sigma(X^(*),X)$ 下是紧的。

由于 $X$ 自反，其典范嵌入 $J_(X):X -> X^(**)$ 是满射，且对任意 $x in X$、$f in X^(*)$，有 $J_(X)(x)(f)=f(x)$。因此由 $X$ 与 $X^(**)$ 中的元素分别诱导的拓扑相同，即
$
  sigma(X^(*),X)=sigma(X^(*),X^(**)).
$
故 $X^(*)$ 上的弱星拓扑与弱拓扑一致，从而 $B_(X^(*))$ 是弱紧的。

由于 $X^(*)$ 是 Banach 空间，由 @theo:习题五之10，$X^(*)$ 是自反的。

（2）*充分性*：设 $X^(*)$ 自反。由（1），$X^(**)=(X^(*))^(*)$ 也是自反的 Banach 空间。根据 @theo:习题五之10，$X^(**)$ 的闭单位球 $B_(X^(**))$ 是弱紧的。

考虑典范等距嵌入 $J_(X):X -> X^(**)$，记 $M=J_(X)(X)$。由于 $X$ 是 Banach 空间且 $J_(X)$ 是等距映射，故 $M$ 是 $X^(**)$ 的闭子空间。

由 Hahn-Banach 定理，范数闭的线性子空间也是弱闭的，故 $M$ 在 $X^(**)$ 的弱拓扑下是闭集。因此
$
  J_(X)(B_(X))=M ∩ B_(X^(**))
$
是弱紧集。

另一方面，$J_(X)$ 是 $X$ 到 $M$ 的线性等距同构。由 Hahn-Banach 延拓定理，$M$ 上的连续线性泛函均可延拓为 $X^(**)$ 上的连续线性泛函，因此 $M$ 的弱拓扑与 $X^(**)$ 的弱拓扑在 $M$ 上诱导的相对拓扑一致。

故 $J_(X)$ 在相应的弱拓扑下是同胚映射。由 $J_(X)(B_(X))$ 的弱紧性可知 $B_(X)$ 也是弱紧的。再次应用 @theo:习题五之10，得到 $X$ 是自反的。

综上，$X$ 是自反的当且仅当 $X^(*)$ 是自反的。
