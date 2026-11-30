#import "../../index.typ": tufted
#import "notation.typ": close

= 第三次作业：习题一之 9、10、11、14、15

== 习题一之 9

#tufted.problem[
  证明距离空间中每个 Cauchy 列是有界集。
]

设 ${x_(n)}$ 是 Cauchy 列，则 $forall epsilon > 0$，$exists N$，使得 $n, m >= N => d(x_(n), x_(m)) < epsilon$。取 $epsilon = epsilon_0$，则存在 $N_0$，使得 $n, m > N_0 => d(x_(n), x_(m)) < epsilon_0$。不妨直接取 $n=N_0$，则对任意 $m >= N_0$，有 $d(x_(N_0), x_(m)) < epsilon_0$，所以尾项 ${x_(N_0), x_(N_0 + 1), ...}$ 是有界的。而当 $m < N_0$ 时，前项 ${x_(1), x_(2), ..., x_(N_0 - 1)}$ 元素有限，则必然也是有界的。于是有限集之并 ${x_(1), x_(2), ..., x_(N_0 - 1), x_(N_0), x_(N_0 + 1), ...}$ 是有界的。

== 习题一之 10

#tufted.problem[
  证明距离空间的完备子空间是闭子空间。
]

设 $Y$ 是距离空间 $X$ 的完备子空间，$x in close(Y)$。则存在点列 ${y_(n)} subset Y$，使得 $y_(n) -> x$。由于 ${y_(n)}$ 是收敛列，则它是 Cauchy 列。由于 $Y$ 是完备的，则 ${y_(n)}$ 收敛于 $Y$ 中某点 $y$。而收敛列的极限唯一，则有 $x = y in Y$。因此 $close(Y) subset Y$，即 $Y$ 是闭集。

== 习题一之 11

#tufted.problem[
  证明如果距离空间是可分的，则它的任意子空间也是可分的；反之，如果距离空间不可分，它的子空间是否也不可分？
]

首先证明前半部分。假设 $(X,d)$ 可分，以及可数稠密集 $D = {x_(1), x_(2), x_(3), ...} subset X$。任取子空间 $Y subset X$，对 $n in bb(N)$ 考虑 $B(x_(k), frac(1, n)), k=1,2,3,...$。若开球与 $Y$ 有交集，则在交集中任取一点记为 $y_(k,n) in B(x_(k), frac(1, n)) inter Y$，并纳入到集合 $E = {y_(k,n) : k, n in bb(N)}$ 中。显然，由于 $bb(N) times bb(N)$ 可数，则 $E$ 可数。

现在证明 $E$ 在 $Y$ 中稠密。任取 $y in Y$ 及 $epsilon > 0$，并令 $n$ 足够大使 $frac(2, n) < epsilon$。而 $D$ 在 $X$ 中稠密，则必然存在 $x_(k) in D$ 使得 $d(y, x_(k)) < frac(1, n)$，即 $y in B(x_(k), frac(1, n))$。由三角不等式，
$
  d(y, y_(k,n)) <= d(y, x_(k)) + d(x_(k), y_(k,n)) < frac(1, n) + frac(1, n) = frac(2, n) < epsilon,
$
意味着 $Y$ 中任一点可被 $E$ 中的点任意逼近，即 $close(E) = Y$，故 $E$ 在 $Y$ 中稠密且可分，所以 $Y$ 可分。

现在说明后半部分。不妨设定不可数集 $X$ 中，使用离散距离定义。那么每个点都是孤立点，则稠密子集必然只能是 $X$ 自身。但 $X$ 不可数，所以不可分。如果在 $X$ 中任取可数集 $Y$ 作为子空间，那么 $Y$ 对于自身稠密且可数，则是可分的。故不可分空间的子空间不一定不可分。

== 习题一之 14

#tufted.problem[
  设 $X$ 是距离空间，证明：若在 $X$ 中，任一半径趋于零的闭球套具有非空交，则空间 $X$ 是完备的。
]

现证明 $X$ 中任意 Cauchy 列 ${x_n}$ 收敛。对任意 $k in bb(N)$ 总存在 $N_(k)$ 使 $m,n >= N_(k)$ 时有 $d(x_(m), x_(n)) < frac(1, 2^(k+1))$。

#let cB = $close(B)$

取子列 ${x_(n_(k))}$ 使 $n_(1) < n_(2) < n_(3) < ...$ 且 $d(x_(n_(k)), x_(n_(k+1))) < frac(1, 2^(k+1))$，作闭球 $cB_(k) = cB(x_(n_(k)), frac(1, 2^(k)))$，那么 ${cB_k}$ 是闭球套，且半径 $2^(-k) -> 0$。

题目条件给出 $inter.big_(k=1)^(infinity) cB_(k) != emptyset$，那么取 $x in inter.big_(k) cB_(k)$，对每个 $k$ 有 $d(x, x_(n_k)) <= 2^(-k) -> 0$，故子列 ${x_(n_(k))}$ 收敛到 $x$，因为 ${x_n}$ 是 Cauchy 列则其本身也收敛到 $x$。

因此 $X$ 中任意 Cauchy 列都收敛，则 $X$ 是完备的。

== 习题一之 15

#tufted.problem(label: <习题一之15>)[
  设 $X$ 是完备距离空间，$cal(F)$ 是 $X$ 上的实连续函数族且具有性质：对于每一 $x in X$，存在常数 $M_x>0$ 使得对每一 $F in cal(F)$ 有 $|F(x)| <= M_x$。证明：存在开集 $U$ 及常数 $M>0$，使得对于每一 $x in U$ 及所有 $F in cal(F)$，有 $|F(x)| <= M$。
]

对每个 $n in bb(N)$，令 $E_(n) = {x in X : |F(x)| <= n, forall F in cal(F)}$，因每个 $F$ 连续，则 ${x in X : |F(x)| <= n} = F^(-1)([-n, n])$ 是闭集，所以 $E_(n)$ 也是闭集。

由题目条件每个 $x in X$ 存在 $M_(x) > 0$，使一切 $F in cal(F)$ 有 $abs(F(x)) <= M_(x)$，那么取 $n > M_(x)$，则 $x in E_(n)$。故 $X = union.big_(n=1)^(infinity) E_(n)$。而 $X$ 是第二纲集，则至少一个 $E_(n_(0))$ 有非空内部，即存在非空开集 $U subset E_(n_(0))$。

取 $M = n_(0) > 0$，于是任意 $x in U$ 有 $x in E_(n_(0))$，从而对一切 $F in cal(F)$，有 $|F(x)| <= n_(0) = M$。如此，存在开集 $U$ 和常数 $M > 0$，使得对于每一 $x in U$ 及所有 $F in cal(F)$，有 $|F(x)| <= M$。
