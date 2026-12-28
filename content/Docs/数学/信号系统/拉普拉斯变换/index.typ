#import "@preview/physica:0.9.8": *
#set math.mat(delim: "[", row-gap: 4pt, column-gap: 8pt)
#import "../../../../index.typ": template, tufted, overline
#let dt = $d t$
#let ds = $d s$
#let ROC = $upright("ROC")$
#let All = $"All"$
#let Ev = $"Ev"$
#let Od = $"Od"$
#let UL = $"UL"$
#let leftrightarrow(body) = $limits(stretch(arrow.l.r)^#body)$
#show: template.with(
    tags: ("信号与系统",),
    title: "信号系统（五）——拉普拉斯变换",
    description: "",
)

#let otimes = $times.o$
#let tr = $"Tr"$
#let CNOT = $"CNOT"$
#let te = $"e"$
#let ti = $"i"$
#let tj = $"j"$


= 信号系统（五）——拉普拉斯变换

#tufted.full-width[
    #image("header.jpg")
]

= 一、双边拉普拉斯变换的计算

== 1.拉普拉斯变换的引入

函数要想具有傅里叶变换，那么它应当在任意有限区间符合狄利克雷条件、并在 $(- infinity,+ infinity)$ 上绝对可积，而这正是导致周期函数(乃至多项式)无法应用狭义傅里叶变换的原因——直到我们引入冲激函数的傅里叶变换，推广至广义傅里叶变换才得以解决。

现在假如有函数 $f(t)$ ，我们并不关注它在 $t<0$ 时的取值如何，因此也可以记为 $f(t)u(t)$ 。同时，它在 $(- infinity,+ infinity)$ 上也并非绝对可积的。但如果取*收敛因子* $te^(- sigma t)$ ，那么：

$
f(t)te^(- sigma t)
$

在合适的 $ sigma$ 取值下，上式是可以绝对可积的——也就可以利用傅里叶变换了。于是：

$
     cal(F) { f(t)te^(- sigma t)  }&=  integral_(- infinity)^(+ infinity)f(t)te^(- sigma t) dot te^(-tj omega t)  dt\
    &= integral_(- infinity)^(+ infinity)f(t)te^(-( sigma+tj omega) t)  dt\
    &= integral_(- infinity)^(+ infinity)f(t)te^(-s t)  dt\
    &= cal(L) {f(t) }
$

在上面，我们将倒数两个式子定义为拉普拉斯变换。重新表述一遍：假设信号 $x(t)$ ，那么下式定义了它的(*双边*)*拉普拉斯变换*，以 $ cal(L) {x(t) }$ 表示。由于积分结果为关于 $s$ 的函数，因此其结果也能记为 $X(s)$ ：
#tufted.definition[双边拉普拉斯变换][
$
X(s)= cal(L) {x(t) }=  integral_(- infinity)^(+ infinity)x(t)te^(-s t)  dt
$
]
== 2.拉普拉斯变换的收敛域

从上面对拉普拉斯变换的引入过程来看，信号 $x(t)$ 的拉普拉斯变换可以看做是 $x(t)te^(- sigma t)$ 的傅里叶变换，傅里叶变换也能看做 $ sigma$ 取值为 $0$ 时的拉普拉斯变换。也就是说，当我们求得某信号的拉普拉斯变换，也应立即可得对应的傅里叶变换——只需要将式中 $s$ 替换为 $tj omega$ 即可。

然而在上面所说的内容中，我们似乎刻意回避了一些问题——尽管拉普拉斯变换相比傅里叶变换放松了条件，也不意味着所有的函数在拉普拉斯变换的积分号中收敛；即便是可以收敛的，也大概率要求 $s$ 限定在一些范围内；因此，尽管形式上将 $s$ 替换为 $tj omega$ 可以得到对应的傅里叶变换，也不代表得到的傅里叶变换式就是正确的、收敛的。例如 $x_1(t)=te^(- alpha t)u(t)$ 和 $x_2(t)=-te^(- alpha t)u(-t)$ ，分别求其拉普拉斯变换：

$
    cases(delim: #none, X_1(s)&=  integral_(- infinity)^(+ infinity)te^(- alpha t)te^(-s t)u(t)  dt,
        &= integral_(0)^(+ infinity)te^(-( alpha+s) t)  dt,
        &= frac(1, s+ alpha)) quad quad quad
    cases(delim: #none, X_2(s)&=-  integral_(- infinity)^(+ infinity)te^(- alpha t)te^(-s t)u(-t)  dt,
        &=- integral_(- infinity)^(0)te^(-( alpha+s) t)  dt,
        &= frac(1, s+ alpha))
$
// $
//     X_1(s)&=  integral_(- infinity)^(+ infinity)te^(- alpha t)te^(-s t)u(t)  dt\
//     &= integral_(0)^(+ infinity)e^(-( alpha+s) t)  dt\
//     &= frac(1, s+ alpha)
    
//     X_2(s)&=-  integral_(- infinity)^(+ infinity)te^(- alpha t)te^(-s t)u(-t)  dt\
//     &=- integral_(- infinity)^(0)e^(-( alpha+s) t)  dt\
//     &= frac(1, s+ alpha)
// $

可见两者的拉普拉斯变换结果*完全相同*！也就是即便给出变换结果 $ frac(1, s+ alpha)$ ，我们也无从区分原信号的准确形式。这其中丢失的信息在于积分变换的*收敛条件*。对于 $X_1(t)$ 而言，由于 $t$ 的取值(积分)范围是 $t>0$ ，因此要使积分收敛就要求 $ cal(Re) { alpha+s }>0$ ，或者说 $ cal(Re) {s }> - alpha$ 。相同地， $X_2(t)$ 要收敛则要求 $ cal(Re) {s }< - alpha$ 。

也就是说，对于双边拉普拉斯变换来说，仅仅给出积分变换的结果是不够的，会导致信息的丢失。必须同时给出相应的*收敛域*，有时简记为 $ROC$ ，才能完全地恢复为时域上的信号。收敛域一般会表示成一个关于 $ cal(Re) {s }$ 的不等式，也就是说收敛域的边界#footnote[如果存在的话]在复平面上必然与*虚轴*#footnote[或者称为 $j omega$ 轴]是*平行*的。

同时之前已经指出，傅里叶变换可以看做 $ sigma$ 取值为 $0$ 时的拉普拉斯变换，因此当收敛域中*包含* $tj omega$ 轴时，其对应的*傅里叶变换是收敛的*。在上述的例子中，当 $ alpha>0$ 时， $X_2(s)$ 的收敛域就不包含虚轴，因此 $x_2(t)$ 的傅里叶变换并不收敛、尽管其拉普拉斯变换收敛，而 $x_1(t)$ 则都是收敛的。

== 3.零点和极点

对于拉普拉斯变换，我们不做太深入的了解，即假定我们会遇见的拉普拉斯变换结果都是*有理分式*的形式：

$
X(s)= frac(M(s), D(s))
$

当信号 $x(t)$ 是*指数信号*(包括实指数和复指数)的线性组合，其变换结果就是如上的有理分式形式。我们将分母多项式 $D(s)$ 的根称为*极点*，而分子多项式 $M(s)$ 的根称为*零点*。一般我们更关心极点——因为在这些点上， $X(s)$ 是无意义的——也就是说，*收敛域中必定不存在极点*。关于收敛域与极点的关系会在后面讨论。

如果我们将零点和极点在复平面上标出，即以 $ circle.small$ 表示零点、 $ times$ 表示极点，称之为*零极点图*，那么这种几何表示与上述的有理分式表示是等价的。同时，由于收敛域也可以在复平面上表示出来，因此一个标注了收敛域和零点极点的复平面就可以唯一地指定一个时域上的信号。

有些时候，分子或分母多项式会出现*重根*。当重根次数为 $n$ 时，相应地称 $n$ *阶零点*(*极点*)。

另外一些时候，分子和分母多项式的*次数并不相同*。例如当分母的次数比分子大 $k>0$ 时，当 $s -> infinity$ 时 $X(s)$ 趋于 $0$ ，那么相当于 $X(s)$ *在无穷远点具有零点*，且为 $k$ 阶的。相应地，当分子的次数比分母大 $k>0$ 时，也认为 $X(s)$ *在无穷远点具有* $k$ *阶极点*。在这些情况下，以代数式表示 $X(s)$ 是更好的。

== 4.拉普拉斯逆变换

既然拉普拉斯变换是推广了的傅里叶变换，自然也能利用傅里叶变换得到拉普拉斯变换的逆变换式。由于 $x(t)$ 的拉普拉斯变换是 $x(t)te^(- sigma t)$ 的傅里叶变换，因此：

$
x(t)te^(- sigma t)= cal(F)^(-1) {X(s) }= frac(1, 2 pi)  integral_(- infinity)^(+ infinity)X(s)te^(tj omega t)  d omega
$

因此两边同时乘上 $te^(sigma t)$ ：

$
    x(t)&= frac(1, 2 pi)  integral_(- infinity)^(+ infinity)X(s)te^(( sigma+j omega) t)  d omega\
    &= frac(1, 2 pi) integral_(- infinity)^(+ infinity)X(s)te^(s t)  d omega\
    &= frac(1, 2 pi tj) integral_(sigma-tj infinity)^(sigma+tj infinity)X(s)te^(s t)  ds\
$

上式是一个复变函数的积分，但这里并不介绍。由于我们只关注 $X(s)$ 为*有理分式*的拉普拉斯变换，简便起见还规定分子的次数小于分母的次数、且所有极点均为*一阶的*。那么显然 $X(s)$ 可以拆为有理分式之和：

$
X(s)=  sum frac(A_i, s+ alpha_i)
$

这样，根据收敛域，每一个 $ frac(A_i, s+ alpha_i)$ 对应的原信号都能确定为 $A_i te^(- alpha t)u(t)$ 或 $-A_i te^(- alpha t)u(-t)$ 的其中一个。拆分为有理分式之后对照拉普拉斯变换表是我们求拉普拉斯逆变换的一般方法，并不多会按照逆变换的积分来求。

#html.hr()

= 二、收敛域与极点的关系

== 1.收敛域的形状

正如之前所说，拉普拉斯变换的收敛域与 $s= sigma+j omega$ 中的实部 $ sigma= cal(Re) {s }$ 相关，而虚部取值如何则是无关的。因此，收敛域是*与* $tj omega$ *轴平行的带状区域*。

== 2.收敛域内无极点

还是如之前所说，在极点上 $X(s)$ 是无意义的，也意味着在这个取值上拉普拉斯变换的积分并不收敛。因此，*收敛域内不能有极点*。

== 3.收敛域何时为整个复平面

当信号 $x(t)$ 具有*有限持续期*、并且*绝对可积*，那么其*收敛域是整个复平面*。这是因为这个条件使 $x(t)$ 在其持续期内必定是有限值，即便收敛因子 $te^(- sigma t)$ 由于不恰当的取值反而使其增大， $x(t)te^(- sigma t)$ 也依然取有限值，也即绝对可积。因此 $x(t)te^(- sigma t)$ 的傅里叶变换必定存在，收敛性不由 $ sigma= cal(Re) {s }$ 决定，故收敛域是整个复平面。

== 4.当 $X(s)$ 为有理分式

当 $X(s)$ 是有理分式时，*收敛域由极点或无穷远界定*。并且由性质 $3$ ，收敛域内没有极点。因此展开而言，这是说有理分式的拉普拉斯变换的收敛域有以下四种可能：

1. 当没有极点时，收敛域为负无穷到正无穷，也就是整个复平面；
2. 最左边极点到负无穷；
3. 最右边极点到正无穷；
4. 某*相邻*两极点的中间。
#footnote[由于收敛域内没有极点，因此收敛域的边界是*无限趋近于极点*，而不是恰好到极点。因此收敛域必然是*开区间*。]

== 5.右边信号

如果信号 $x(t)$ 在 $t<t_0$ 时恒为 $0$ ，那么称之为*右边信号*。对于右边信号而言，其*收敛域一定在复平面的右半边*。
#footnote[注意，由于平面是无限大的，所以说收敛域在右半边，并不代表收敛域的左边界在虚轴右边。收敛域的左边界可以在任何位置，而收敛域在左边界的右边。]

当 $X(s)$ 是*有理分式*时，结合这个性质与性质 $4$ ，可以推出——*收敛域在最右边极点的右半平面*。
#footnote[注意，当 $X(s)$ 不是有理分式时，收敛域不一定以极点为界。]

== 6.左边信号

如果信号 $x(t)$ 在 $t>t_0$ 时恒为 $0$ ，那么称之为*左边信号*。对于左边信号而言，其收敛域一定在复平面的左半边。

当 $X(s)$ 是有理分式时，结合这个性质与性质 $4$ ，可以推出——*收敛域在最左边极点的左半平面*。

== 7.双边信号

双边信号当然可以拆分为右边信号和左边信号的和。因此双边信号的收敛域就*至少*是右边信号和左边信号的收敛域的*交集*。当交集为*空集*时，则拉普拉斯变换不存在。

#html.hr()

= 三、拉普拉斯变换的性质

由于拉普拉斯变换是傅里叶变换的推广，因此这里对拉普拉斯变换性质的介绍不做证明。假设有信号 $x_1(t)limits(stretch(arrow.l.r))^(cal(L))X_1(s),x_2(t)limits(stretch(arrow.l.r))^(cal(L))X_2(s)$ ，并且分别具有收敛域 $R_1,R_2$ 。

== 1.时间平移

若时间发生平移 $t -> t-t_0$ ：

$
x(t-t_0)limits(stretch(arrow.l.r))^(cal(L))te^(-s t_0)X(s)
$

其收敛域还是 $R$ 。

== 2.时间伸缩(复域伸缩)

若时间发生伸缩变换 $t ->  alpha t$ ：

$
x( alpha t)limits(stretch(arrow.l.r))^(cal(L)) frac(1, abs(alpha))X (  frac(s, alpha)  )
$

此时收敛域为 $ frac(R, alpha)$ 。

因此时间反演相当于取 $ alpha = -1$ ，此时有：

$
x(-t)limits(stretch(arrow.l.r))^(cal(L))X(-s)
$

== 3.复域平移

当复域发生平移 $s -> s-s_0$ ：

$
te^(s_0 t)x(t)limits(stretch(arrow.l.r))^(cal(L))X(s-s_0)
$

此时收敛域是原收敛域向右平移 $s_0$ 。

== 4.信号共轭

当取信号的共轭 $x(t) ->  overline(x(t))$ ：

$
 overline(x(t))limits(stretch(arrow.l.r))^(cal(L)) overline(X( overline(s)))
$

其收敛域还是 $R$ 。

== 5.信号相加(线性)

$
 alpha x_1(t)+ beta x_2(t)limits(stretch(arrow.l.r))^(cal(L)) alpha X_1(t)+ beta X_2(t)
$

其收敛域*至少*是 $R_1 inter R_2$ 。

== 6.信号微分

$
 frac(d x(t), dt)limits(stretch(arrow.l.r))^(cal(L))s X(s)
$

其收敛域*至少*是 $R$ 。

== 7.信号积分

$
  integral_(- infinity)^(t)x( tau)d tau limits(stretch(arrow.l.r))^(cal(L)) frac(1, s)X(s)
$

其收敛域*至少*是 $R inter ( cal(Re) {s }>0)$ 。

== 8.时域卷积(复域相乘)

$
x_1(t)*x_2(t)limits(stretch(arrow.l.r))^(cal(L))X_1(s)X_2(s)
$

其收敛域*至少*是 $R_1 inter R_2$ 。
#footnote[在这里我们没有引入纯虚数以外复数域上的卷积，也就是没有定义 $X_1(s)*X_2(s)$ 的运算。因此不引入时域相乘时对应的性质。]

== 9.复域微分

若对 $X(s)$ 在复域上微分：

$
-t x(t)limits(stretch(arrow.l.r))^(cal(L)) frac(d, ds)X(s)
$

其收敛域还是 $R$ 。

== 10.初值与终值定理

这个定理要求 $x(t)$ 是以 $0$ 为界的右边信号，即当 $t<0$ 时 $x(t)=0$ 。并且 $t=0$ 时 $x(t)$ 中*没有奇异函数的组成成分*，那么有*初值定理*：

$
x(0_+)= lim_(s -> infinity)s X(s)
$

以及*终值定理*：

$
 lim_(t -> infinity)x(t)= lim_(s ->0)s X(s)
$

#html.hr()

= 四、系统函数

在#link("数学/信号系统/连续时间傅里叶")[连续时间傅里叶]中我们已经证明，复指数信号 $te^(s t)$ 在经过线性时不变系统输出后，只会产生幅值上的变化，即 $H(s)te^(s t)$ 。这里的 $s$ 并不限定于纯虚数，只是当 $s=j omega$ 时，就顺势引入了傅里叶变换，并称 $H(j omega)$ 为*频率响应*。而在拉普拉斯变换中， $H(s)$ 称为*系统函数*。与傅里叶变换中相似，如果已知系统的系统函数，那么对给定的输入产生的输出也可以非常方便地确定(在复域上)：

$
Y(s)=H(s)X(s)
$

通过系统函数，我们可以非常方便地看出线性时不变系统的性质。

== 1.因果性

对于*线性时不变系统*，*因果性*可以等价为*初始松弛条件*，即输入 $x(t)$ 在某时间点 $t_0$ 前恒为 $0$ ，那么输出 $y(t)$ 也应恒为 $0$ 。而这也等价于，系统的*单位冲激响应* $h(t)$ 在 $t<0$ 时应恒为 $0$ 。也就是说，
#tufted.theorem[][
若某线性时不变系统是因果的，那么其*单位冲激响应是右边信号*。
]
因此，若某线性时不变系统是因果的，那么其系统函数的收敛域就应是复平面的右半平面。但此结论的*逆命题不一定成立*，即已知收敛域是右半平面，不能保证系统是因果的。

但当 $H(s)$ 是有理分式时，其收敛域由极点或无穷远点界定。此时，上述结论的*逆命题是成立的*。

== 2.稳定性

对于线性时不变系统，*稳定性*可以等价为系统的*单位冲激响应* $h(t)$ *绝对可积*，这也等价为单位冲激响应的*傅里叶变换收敛*。于是还能等价为：
#tufted.theorem[][
若某线性时不变系统是稳定的，那么其系统函数的*收敛域中包含* $tj omega$ *轴*。
]
而当 $H(s)$ 是有理分式时，可以进一步等价为：系统函数的*极点都在* $tj omega$ *轴的左边*。

#html.hr()

= 五、单边拉普拉斯变换及其特殊性质

== 1.单边拉普拉斯变换

在上面的讲述中，我们规定双边拉普拉斯变换为：

$
X(s)= cal(L) {x(t) }=  integral_(- infinity)^(+ infinity)x(t)te^(-s t)  dt
$

这个定义并没有规定 $x(t)$ 只能在某些段上具有非零值。然而这显然带来一些问题：尽管引入收敛因子 $te^(- sigma t)$ ，无论 $ sigma$ 取值如何，在 $(- infinity,+ infinity)$ 上一定会有一段使收敛因子反而放大了原函数的值，使积分不收敛。因此，对于大部分要求双边拉普拉斯变换的信号，我们总为其附上*单位阶跃函数* $u(t)$ 从而收敛。从这个视角来看，规定积分上下限为 $(- infinity,+ infinity)$ 实在没有必要。

在实际的物理过程中，其实我们并不关心在 $t=0$ 之前发生了什么，重要的是从 $t=0$ 开始，*此时刻及之后*系统要如何演化。因此更具实际意义的拉普拉斯变换应当定义为：
#tufted.definition[单边拉普拉斯变换][
$
 cal(X)(s)= cal(UL) {x(t) }=  integral_(0^-)^(+ infinity)x(t)te^(-s t)  dt
$
]
这称为*单边拉普拉斯变换*。从定义来看，这是强制使 $x(t)$ 成为了一个以 $t=0$ 为左边界的*右边信号*。因此单边拉普拉斯变换的收敛域一定在复平面的*右半平面*。

单边拉普拉斯变换的性质与双边变换基本一致。稍有变化的是：对于*时域伸缩变换*而言，由于强制将 $x(t)$ 视作 $x(t)u(t)$ 的右边信号，因此我们并不允许出现 $ alpha <0$ 的情况。

== 2.时域微分

对于单边拉普拉斯变换而言，区别最大、且最重要的性质在于时域上的*微分性质*了。对单边变换求导会导致其包含*初值信息*。设信号 $x(t)limits(stretch(arrow.l.r))^(cal(UL)) cal(X)(s)$ ，那么：

$
x'(t)limits(stretch(arrow.l.r))^(cal(UL))s cal(X)(s)-x(0^-)
$

并且如果还能继续求导，这个过程可以一直持续下去。在一般的情况下可以归纳为：

$
x^((n))(t)limits(stretch(arrow.l.r))^(cal(UL))s^n cal(X)(s)-s^(n-1)x(0^-)-s^(n-2)x'(0^-)-...-s x^((n-2))(0^-)-x^((n-1))(0^-)
$

#html.hr()

= 六、基本拉普拉斯变换表

以下给出一些常见函数的*双边拉普拉斯*变换表：

#figure(
    table(
        columns: 3,
        align: left,

        [*信号*], [*拉普拉斯变换*], [*ROC*],
        [$x(t)$], [$X(s)=cal(L)\{x(t)\}$], [全部 $s$],
        [$delta(t)$], [$1$], [全部 $s$],
        [$delta(t-t_0)$], [$te^(-s t_0)$], [全部 $s$],
        [$frac(d^n, dt^n) delta(t)$], [$s^n$], [全部 $s$],
        [$u(t)$], [$frac(1, s)$], [$cal(Re)\{s\}>0$],
        [$-u(-t)$], [$frac(1, s)$], [$cal(Re)\{s\}<0$],
        [$frac(t^(n-1), (n-1)!)u(t)$], [$frac(1, s^n)$], [$cal(Re)\{s\}>0$],
        [$-frac(t^(n-1), (n-1)!)u(-t)$], [$frac(1, s^n)$], [$cal(Re)\{s\}<0$],
        [$te^(-alpha t)u(t)$], [$frac(1, s+alpha)$], [$cal(Re)\{s\}> -alpha$],
        [$-te^(-alpha t)u(-t)$], [$frac(1, s+alpha)$], [$cal(Re)\{s\}< -alpha$],
        [$frac(t^(n-1), (n-1)!)te^(-alpha t)u(t)$], [$frac(1, (s+alpha)^n)$], [$cal(Re)\{s\}> -alpha$],
        [$-frac(t^(n-1), (n-1)!)te^(-alpha t)u(-t)$], [$frac(1, (s+alpha)^n)$], [$cal(Re)\{s\}< -alpha$],
        [$cos(omega_0 t) dot u(t)$], [$frac(s, s^2+omega_0^2)$], [$cal(Re)\{s\}>0$],
        [$sin(omega_0 t) dot u(t)$], [$frac(omega_0, s^2+omega_0^2)$], [$cal(Re)\{s\}>0$],
        [$te^(-alpha t) cos(omega_0 t) dot u(t)$], [$frac(s+alpha, (s+alpha)^2+omega_0^2)$], [$cal(Re)\{s\}> -alpha$],
        [$te^(-alpha t) sin(omega_0 t) dot u(t)$], [$frac(omega_0, (s+alpha)^2+omega_0^2)$], [$cal(Re)\{s\}> -alpha$],
    ),
    caption: [基本拉普拉斯变换表],
)
