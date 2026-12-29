#import "../../../../index.typ": template, tufted
#show: template.with(tags: ("数据结构与算法",), title:"高精度数与大数乘法",description:"任意精度整数的表示、加减与从朴素乘法到快速变换")
= 高精度数与大数乘法

#tufted.full-width[
  #image("../header.jpg") 
  _Illustrated by #link("https://www.pixiv.net/users/11461045")[GAloDos]（Pixiv），#link("https://www.pixiv.net/artworks/144849473")[Source]_
]

我们在纸上计算两个一百位整数的和时，大概不会觉得自己需要事先学会一百位整数的加法。事实上，只要能将两个一位的数连同上一位传来的进位加起来，就已经可以从个位开始，依次将整个和写出来了。至于所加的两个数究竟有多少位，除了使我们在纸上多写一些数字以外，并没有给加法本身带来什么新的困难。

现在让计算机照原样来做，当然亦是可以的。只是计算机用一次加法所能处理的数远远大于 9，若仍将每一个十进制数位单独存放在一个机器整数中，似乎有些可惜。联想到我们平时每三位将一个很大的数分为一组，若干脆将这样的一组当作一位，那么原先在十进制下所作的竖式加法，实际上就变成了千进制下的加法。以下我们将这个 1000 也一般化，暂且记作 $B$。

#html.hr()
= 一、高精度数的表示与存储

== 1. 基数与肢

#tufted.definition[高精度整数][高精度整数或任意精度整数，是不把数值范围限制在某一固定机器字长内，而以可变长度存储表示整数的对象。它仍然是数学上的一个整数；“高精度”描述的是表示和运算方式，不表示近似计算。]

#tufted.definition[基数与肢][选定整数基数 $B>=2$。任意非负整数 $N$ 都可以写成
$
  N=sum_(i=0)^(k-1) a_(i) B^i,
  quad 0<=a_(i)<B.
$
$B$ 决定每个存储单元代表多少进制单位，称为内部*基数*；系数 $a_(i)$ 是内部表示中的一位，称为*肢*（limb）。肢不是手写十进制的一位，而通常同时容纳许多十进制位或二进制位。]

以 $B=10^9$ 为例，十进制整数 `12_345678901_234567890` 被拆成
$
  12 times B^2 + 345678901 times B + 234567890.
$
因此三个肢从低到高分别是 `[234567890, 345678901, 12]`。数组中一个元素代表 9 个十进制位；输出时最高肢直接打印，之后每个肢必须补足 9 位，否则中间的零会丢失。

#tufted.theorem[基数表示的唯一性][在去除最高端零肢后，每个非负整数都有唯一的基数 $B$ 展开。对 $N$ 反复执行欧几里得除法，余数 $N mod B$ 唯一确定最低肢，商 $floor(N/B)$ 再唯一确定其余肢；归纳即可得到唯一性。这正是解析和规范化可以相互校验的依据。]

对于一个 `u32`，恰好可以用它表示从 0 到 $2^32-1$ 的所有整数，因而取 $B=2^32$ 是十分自然的。这样选取还有一个好处，向高位进一位，在二进制表示下恰好就是越过 32 个比特。若为了同十进制的写法相互转换方便，也可以取 $B=10^9$。这时除去最高的一组以外，从右向左每数 9 个十进制数位，便正好得到一个肢。

不过一个肢能用 `u32` 放下，并不意味着两个肢相乘所得的积也能用它放下。后面计算乘法时还要将原来这一位上已经有的数以及低位传来的进位一同加进去。到那时我们再来具体算一下，中间的结果究竟需要多少位。

#figure(image("images/bigint-layout.png",width:74%,alt:"大整数按低位在前拆成多个基数十的九次方肢"),caption:[数组下标直接对应 $B^i$；最低有效肢放在前端便于从低位向高位传播进位。])

== 2. 高位在前还是低位在前

通常写数时将最高位写在最左边，列竖式作加法时却总从最右边开始。若把最低位放在数组下标为 0 的位置，那么每进一位，下标恰好增加 1，两个长度不同的数也自然对齐了。

还有一点十分方便。例如两个整数原本都有 $m$ 个肢，直到最后一次加法完成，我们才知道所得的和究竟有 $m$ 个肢还是 $m+1$ 个肢。若低位在前，多出的那个最高肢直接在数组末尾 `push` 一次即可。以后将一个整数拆成高低两段时，前面的一段亦恰好就是它的低位部分。

当然，这样存放以后，若要按照我们平时写数的次序将它输出，反倒得从数组的最后一个元素开始读。同样长的两个非负整数比较大小时，最先需要比较的也是最后一个肢。以下我们仍采用低位在前的表示。

#tufted.definition[规范表示（canonical form）][本文把符号与绝对值分离：`sign ∈ {-1, 0, 1}`，`limbs` 只保存幅值且按低位在前排列。规范表示要求最高端没有值为 0 的肢，并规定数学上的零唯一写成 `sign = 0, limbs = []`；非零值的符号只能为 `-1` 或 `1`。]

如果不规范化，同一个整数零可能写成 `[]`、`[0]`、`[0,0]`，甚至带负号；数值相等、大小比较、哈希与格式化便都必须处理多种别名。因而每个可能制造最高零肢的运算结束后都要执行 `normalize`，把内部不变量重新建立起来。

```rust
const BASE: u64 = 1_000_000_000;

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct BigInteger {
    sign: i8,
    limbs: Vec<u32>,
}

impl BigInteger {
    pub fn zero() -> Self {
        Self {
            sign: 0,
            limbs: Vec::new(),
        }
    }

    pub fn from_i64(value: i64) -> Self {
        if value == 0 {
            return Self::zero();
        }

        let sign = if value < 0 { -1 } else { 1 };
        let mut magnitude = value.unsigned_abs();
        let mut limbs = Vec::new();
        while magnitude > 0 {
            limbs.push((magnitude % BASE) as u32);
            magnitude /= BASE;
        }
        Self { sign, limbs }
    }

    fn normalize(&mut self) {
        while self.limbs.last() == Some(&0) {
            self.limbs.pop();
        }
        if self.limbs.is_empty() {
            self.sign = 0;
        }
    }
}
```

#tufted.remark[所有权与复用][Rust 可令公开运算接收 `&BigInteger` 并返回新值，内部再提供“写入给定缓冲区”的函数减少分配。先保证规范表示和别名安全，再做缓冲复用；快速乘法中临时数组的生命周期管理往往比公式更影响性能。]

#html.hr()
= 二、高精度数的加减

以十进制的 $999+1$ 为例，第二个加数明明只有一位，进位却一直传到了千位。因而一个数组读完以后，余下的部分还不能立即照抄。即便两个数组都读完了，也还得看看最后有没有进位。

== 1. 绝对值加法

低位在前使加法与纸笔竖式方向一致：下标从 0 递增，进位自然流向下一个数组元素。

1. 结果至少需要 `max(a.len(), b.len())` 个肢，并可能因最高进位再多一个。
2. 第 $i$ 步读取两数的第 $i$ 肢；较短操作数越界时按 0 处理。
3. 计算 `sum = a[i] + b[i] + carry`，写入 `sum % BASE`，并令新进位为 `sum / BASE`。
4. 全部肢处理完后，若进位非零必须追加。遗漏这一步会把 `(BASE - 1) + 1` 错算成 0。

循环不变量是：处理第 $i$ 肢前，`out[0..i]` 已等于结果对 $B^i$ 取模，`carry` 恰好是尚待加入第 $i$ 位的系数。每次迭代建立下一位，结束时就得到完整和。时间为 $Theta(max(m,n))$。

```rust
fn add_abs(a: &[u32], b: &[u32]) -> Vec<u32> {
    let n = a.len().max(b.len());
    let mut result = Vec::with_capacity(n + 1);
    let mut carry = 0_u64;

    for i in 0..n {
        let x = a.get(i).copied().unwrap_or(0) as u64;
        let y = b.get(i).copied().unwrap_or(0) as u64;
        let sum = x + y + carry;
        result.push((sum % BASE) as u32);
        carry = sum / BASE;
    }
    if carry != 0 {
        result.push(carry as u32);
    }
    result
}
```

== 2. 绝对值减法与符号

绝对值减法先要求 $abs(a)>=abs(b)$，从而结果非负。第 $i$ 位计算 `a[i] - b[i] - borrow`；若结果为负，就加一个 `BASE` 作为当前肢，并向下一肢借 1。与加法的无界进位不同，借位始终只可能是 0 或 1。循环结束时借位必须归零，否则调用者违反了大小前提。

带符号加法不能直接逐肢相加：同号时相加绝对值并保留符号；异号时先比较绝对值，用较大者减较小者，结果符号取绝对值较大的一方。若绝对值相等，结果必须规范化为唯一零。减法 `a-b` 可以通过翻转 `b` 的符号复用这套分派。

```rust
use std::cmp::Ordering;

fn cmp_abs(a: &[u32], b: &[u32]) -> Ordering {
    match a.len().cmp(&b.len()) {
        Ordering::Equal => a.iter().rev().cmp(b.iter().rev()),
        non_equal => non_equal,
    }
}

fn sub_abs(a: &[u32], b: &[u32]) -> Vec<u32> {
    debug_assert!(cmp_abs(a, b) != Ordering::Less);
    let mut result = Vec::with_capacity(a.len());
    let mut borrow = 0_i64;

    for i in 0..a.len() {
        let x = a[i] as i64;
        let y = b.get(i).copied().unwrap_or(0) as i64;
        let mut difference = x - y - borrow;
        if difference < 0 {
            difference += BASE as i64;
            borrow = 1;
        } else {
            borrow = 0;
        }
        result.push(difference as u32);
    }

    debug_assert_eq!(borrow, 0);
    while result.last() == Some(&0) {
        result.pop();
    }
    result
}
```

边界测试至少覆盖零、正负异号、连续跨多个零借位、最高肢产生进位、结果恰为零以及 `i64::MIN`；后者必须用 `unsigned_abs`，直接取负会溢出。

#figure(image("images/bigint-add.png",width:70%,alt:"多个大整数肢之间的进位与借位传播"),caption:[加减从最低肢开始；每一步只把一个有界进位或借位传给更高肢。])

#html.hr()
= 三、高精度数的乘法

== 1. 朴素乘法

#tufted.definition[朴素大整数乘法][朴素乘法又称学校乘法。它展开
$
  (sum_(i) a_(i) B^i)(sum_(j) b_(j) B^j)
  =sum_(k) (sum_(i+j=k) a_(i) b_(j)) B^k,
$
因此每对肢 $(a_(i),b_(j))$ 的乘积都贡献到结果位置 $i+j$。]

具体过程如下：

1. 若任一操作数为零，立即返回规范零；否则分配最多 $m+n$ 个结果肢。
2. 固定 `a[i]`，从 `b[0]` 到 `b[n-1]` 执行一行竖式。位置 `i+j` 已可能含有前几行留下的数值，所以临时量必须包含 `result[i+j]`、乘积和进位三部分。
3. 当前槽写入临时量对 `BASE` 的余数，商作为进位传向 `i+j+1`。内层结束后还要写入该行的最终进位。
4. 删除最高零肢并恢复符号；两个非零幅值的乘积符号等于两个符号之积。

现在可以回答前面暂时留下来的问题了。每一个肢至多为 $B-1$，已经留在当前位置的余数亦至多为 $B-1$。若再假定低位传来的进位不超过 $B-1$，那么上面三项的和至多为

$ (B-1)^2+(B-1)+(B-1)=B^2-1. $

将这个数除以 $B$，商至多为 $B-1$，恰好仍然满足我们对进位所作的假定。而最开始的进位为 0，所以上述估计对其后每一次乘加都是成立的。

特别地，若取 $B=2^32$，这个上界就是 $2^64-1$，竟恰好可以用一个 `u64` 表示。这里要求每作完一次乘加便立即进位。若想将所有满足 $i+j=k$ 的乘积都先加起来，最后才向第 $k+1$ 位进位，那么随着两个整数越来越长，参与这一次求和的项数也会越来越多，刚才的估计就不再适用了。

```rust
fn schoolbook(a: &[u32], b: &[u32]) -> Vec<u32> {
    if a.is_empty() || b.is_empty() {
        return Vec::new();
    }

    let mut result = vec![0_u64; a.len() + b.len()];
    for (i, &x) in a.iter().enumerate() {
        let mut carry = 0_u64;
        for (j, &y) in b.iter().enumerate() {
            let position = i + j;
            let value = result[position] + x as u64 * y as u64 + carry;
            result[position] = value % BASE;
            carry = value / BASE;
        }
        result[i + b.len()] += carry;
    }

    while result.last() == Some(&0) {
        result.pop();
    }
    result.into_iter().map(|limb| limb as u32).collect()
}
```

若两数分别有 $m,n$ 个肢，乘法次数恰为 $m n$，故时间 $Theta(m n)$、结果空间 $Theta(m+n)$。所谓低效是指规模翻倍时工作量约变为四倍；它并不表示小输入上一定慢。朴素法循环紧凑、内存连续且没有递归临时量，几十个肢以内往往仍优于快速算法，所以生产库一定设置切换阈值。

== 2. Karatsuba 乘法

假设现在两个整数 $x,y$ 都有 $2m$ 个肢，将它们分别从正中间断开，得到各自的高、低两部分。也就是说，若记

$ x=x_(1) B^m+x_(0), quad y=y_(1) B^m+y_(0), $

其中 $x_(1),x_(0)$ 分别由 $x$ 的高、低各 $m$ 个肢组成，$y_(1),y_(0)$ 亦然，那么将这两个数相乘，得到

$ x y=x_(1)y_(1) B^(2m)+(x_(1)y_(0)+x_(0)y_(1)) B^m+x_(0)y_(0). $

这样我们便将两个 $2m$ 肢整数的乘法转化为了四次至多 $m$ 肢的乘法，以及若干次加法和移位。这里乘以 $B^m$ 十分简便，只需在低位补上 $m$ 个零肢即可。

然而这样做似乎并没有什么实际上的好处。按照刚才的竖式，原来一共要作 $(2m)^2$ 次单肢乘法，拆开以后则要作 $4m^2$ 次，竟一次也没有少！除此以外，我们还额外引入了一些加法。

仔细观察上面的展开式会发现，对于 $x_(1)y_(1)$ 和 $x_(0)y_(0)$，我们确实分别需要知道这两个乘积的值。而对于中间的两个乘积，我们实际上只需要知道它们的*和*。为此，Karatsuba 在计算时取
$ z_(0)=x_(0) y_(0),quad z_(2)=x_(1) y_(1),quad z_(1)=(x_(0)+x_(1))(y_(0)+y_(1))-z_(0)-z_(2), $
这样便有 $x y=z_(2) B^(2 m)+z_(1) B^m+z_(0)$。初看起来，$z_(1)$ 的写法较之原式还要麻烦一些，我们来将它展开看一看。

=== a. 为什么只需要三次乘法

将两项相加以后再相乘，除了得到所希望的两个交叉项以外，恰好只多出了 $x_(0)y_(0)$ 与 $x_(1)y_(1)$。这两个乘积又都是已经计算过的，因而从结果中将它们减去即可。即
$
  (x_(0)+x_(1))(y_(0)+y_(1))-x_(0)y_(0)-x_(1)y_(1)
  =x_(0)y_(1)+x_(1)y_(0).
$
也就是说，原先的两个交叉项，现在只需*另外*作一次乘法便能求得它们的和。之所以特意说“另外”，是因为式中的两项减数若仍各自重新乘一次，就完全失去了这样写的意义。

当然，两个 $m$ 肢的数相加，所得的和可能多出一个肢。按整数递归时应当容纳这一进位。下面程序中为了暂时不处理进位，直接将各个肢看成多项式的系数，两个长度为 $m$ 的系数数组逐项相加，长度仍然为 $m$，只是每个系数的取值范围相应地扩大了。

#tufted.theorem[Karatsuba 的复杂度][若两个 $n$ 肢整数被近似等分，三次递归乘法处理规模 $n/2$，分割、加减与组合共需 $Theta(n)$，则
$
  T(n)=3T(n/2)+Theta(n)
$
的解为 $T(n)=Theta(n^(log_(2) 3)) approx Theta(n^1.585)$。与朴素法的 $Theta(n^2)$ 相比，输入扩大一倍时递归乘法工作量约扩大三倍而非四倍。]

=== b. 分割、递归与组合过程

1. 长度不超过阈值时回到朴素法，避免递归、切片和临时分配的固定成本。
2. 令 `split = ceil(n / 2)`，把低 `split` 个肢视为 $x_(0)$，其余视为 $x_(1)$；长度不足的高半为空，数学上相当于 0。
3. 递归求 `z0` 与 `z2`，再计算两半之和并递归求 `z1`。
4. 从 `z1` 中减去 `z0` 与 `z2`，得到交叉项；最后分别偏移 0、`split`、`2*split` 个肢相加。

下面代码在“尚未执行基数进位”的有符号系数数组上运算。这样减法可以直接表达，组合结束后再统一进位；与只给出一个缺少辅助函数的伪实现相比，每个数据流向都能在代码中找到。

```rust
fn raw_schoolbook(a: &[i128], b: &[i128]) -> Vec<i128> {
    if a.is_empty() || b.is_empty() {
        return Vec::new();
    }
    let mut result = vec![0; a.len() + b.len()];
    for (i, &x) in a.iter().enumerate() {
        for (j, &y) in b.iter().enumerate() {
            result[i + j] += x * y;
        }
    }
    result
}

fn raw_add(a: &[i128], b: &[i128]) -> Vec<i128> {
    let mut result = vec![0; a.len().max(b.len())];
    for (i, slot) in result.iter_mut().enumerate() {
        *slot = a.get(i).copied().unwrap_or(0)
            + b.get(i).copied().unwrap_or(0);
    }
    result
}

fn raw_sub_assign(target: &mut Vec<i128>, value: &[i128]) {
    target.resize(target.len().max(value.len()), 0);
    for (slot, &x) in target.iter_mut().zip(value) {
        *slot -= x;
    }
}

fn add_shifted(target: &mut Vec<i128>, value: &[i128], shift: usize) {
    target.resize(target.len().max(value.len() + shift), 0);
    for (i, &x) in value.iter().enumerate() {
        target[i + shift] += x;
    }
}

fn karatsuba_coefficients(a: &[i128], b: &[i128]) -> Vec<i128> {
    let n = a.len().max(b.len());
    if n <= 32 {
        return raw_schoolbook(a, b);
    }

    let split = (n + 1) / 2;
    let (a0, a1) = a.split_at(a.len().min(split));
    let (b0, b1) = b.split_at(b.len().min(split));

    let z0 = karatsuba_coefficients(a0, b0);
    let z2 = karatsuba_coefficients(a1, b1);
    let sum_a = raw_add(a0, a1);
    let sum_b = raw_add(b0, b1);
    let mut z1 = karatsuba_coefficients(&sum_a, &sum_b);
    raw_sub_assign(&mut z1, &z0);
    raw_sub_assign(&mut z1, &z2);

    let mut result = Vec::new();
    add_shifted(&mut result, &z0, 0);
    add_shifted(&mut result, &z1, split);
    add_shifted(&mut result, &z2, 2 * split);
    result
}
```

因而这里函数返回的数组还不能直接当作一个以 $B$ 为基数的整数表示。譬如第 0 项即便已经大于等于 $B$，在作多项式乘法时也完全没有什么不妥。待所有系数都算出来以后，再从低到高作一遍进位，去掉最高处多余的零肢，才回到了本文开始时所约定的表示。

前面每一次乘加都进位时得到的 $B^2-1$ 的上界，在这里显然不能照搬。程序中间用了带符号的 `i128` 来作系数的加减和乘法，使用时仍须保证各层中间结果不超出它的表示范围。实际实现还可以复用 `z0`、`z1`、`z2` 的存储空间，以免每次递归都重新分配。若两个数的长度相差很大，也未必适合按较长的那个数直接对半分。

#figure(image("images/karatsuba.png",width:72%,alt:"Karatsuba 将四个子乘积减少为三个"),caption:[低半、高半及两半之和产生三个递归乘积，线性加减恢复中间项。])

== 3. Toom-Cook 乘法

#tufted.definition[Toom-$k$ 分块][Toom-$k$ 把每个操作数拆成 $k$ 块，并把这些块视为次数小于 $k$ 的多项式系数。以分块基数 $X=B^m$ 为自变量，整数值就是多项式在 $X$ 处的值；先在若干小点求值并相乘，再插值恢复乘积多项式，最后代回 $X$ 组合整数。]

=== a. Toom-3 的五个阶段

把 $x$ 写成 $x(t)=x_(0)+x_(1)t+x_(2)t^2$，把 $y$ 类似分成三块。乘积是四次多项式，共有五个系数，所以至少需要五个独立点值。常用点为 $0,1,-1,2,infinity$：

1. *分块*：选择 $m$，取得三段近似等长肢；`infinity` 点的值直接是最高系数 $x_(2)$。
2. *求值*：用加减和小整数乘法计算 $x(0),x(1),x(-1),x(2),x(infinity)$，对 $y$ 同理。
3. *点乘*：五对点值分别递归相乘；这是主要成本。
4. *插值*：由五个乘积值解出 $c_(0),dots,c_(4)$。公式包含除以 2、3 等操作，但理论保证它们是整除；实现必须使用精确除法，不能引入浮点数。
5. *重组*：计算 $c_(0)+c_(1)X+c_(2)X^2+c_(3)X^3+c_(4)X^4$，再统一处理进位与符号。

Toom-3 的递推为 $T(n)=5T(n/3)+Theta(n)$，因此复杂度约为 $Theta(n^(log_(3) 5)) approx Theta(n^1.465)$。它比 Karatsuba 少做递归乘法，却增加更多求值、插值、负临时量和精确小除法；只有达到更大阈值后才占优。Toom-4、Toom-6 继续增加分块，指数进一步降低，但常数和实现复杂度也迅速增加。

== 4. Fast Fourier Transform (FFT) 乘法

暂且将基数看成一个变量，各位上的数便成了多项式的系数。两个整数相乘时，所有下标之和为 $k$ 的乘积都要加到第 $k$ 位上，这恰好就是多项式乘积中第 $k$ 次项的系数。等到求出这些系数以后，再将变量换回原来的基数，统一处理进位即可。

#tufted.definition[离散卷积（discrete convolution）][有限序列 $a,b$ 的卷积 $c=a*b$ 定义为 $c_(k)=sum_(i+j=k)a_(i) b_(j)$。大整数肢数组的未进位乘积恰好是这一卷积，所以任何快速多项式卷积算法都可以转化为大整数乘法。]

=== a. 从系数域变到点值域

在系数表示中，一个输出系数需要许多乘加；在足够多的互异点上求值后，多项式乘法变成逐点乘法。FFT 利用单位根的对称性，在 $Theta(N log N)$ 时间内完成全部求值与逆求值：

1. 把大基数肢继续拆成较小系数，避免卷积系数和舍入误差过大。
2. 补零到 $N>=m+n-1$，通常取方便基二 FFT 的二次幂。
3. 对两组系数执行正向 FFT，得到频域点值数组。
4. 对应位置复数相乘，再执行逆 FFT。
5. 将接近整数的实部舍入，随后从低位到高位传播基数进位。

=== b. 误差为什么需要控制

复数 FFT 的旋转因子和每级蝶形运算都有浮点误差。系数过大、变换过长或舍入策略不当，最终值可能偏离正确整数超过 $1/2$，导致不可恢复的错误。因此实现会减小分块基数、使用误差界、分裂高低位或采用更高精度。算法是渐近快速的，但不是“把 `f64` FFT 代码套上就自动精确”。

数论变换（NTT）在有限域中选择具有足够阶的单位根，所有运算都是精确模运算。单个模数的动态范围可能不足以容纳真实卷积系数，可用多个互素模数分别变换，再通过中国剩余定理重建。两条路线的主要复杂度均为 $O(N log N)$，但硬件常数、可用长度与正确性论证不同。

== 5. Schönhage-Strassen 乘法

Schönhage–Strassen 不在普通复数上近似求值，而在模 $2^k+1$ 的环中构造快速变换。选择这种模数的原因是乘以二的幂可通过循环移位和符号变化实现，适合把巨大整数分块后的卷积精确完成。

算法先把 $n$ 位整数切成块，再选取足够长的变换长度；块序列在环上做类似 FFT 的变换、逐点相乘和逆变换，最后重建并传播进位。递归层次中的变换长度与模数规模相互配合，得到 $O(n log n log log n)$ 的位复杂度。这里的 $n$ 是二进制位数，而前面朴素法分析中的 $n$ 常指肢数，比较公式时必须统一度量单位。

它消除了浮点舍入，却没有消除工程成本：环元素本身仍是大整数，变换需要复杂的分块、缓存调度与临时空间。只有操作数极大时，它才可能越过 Toom 或其他 FFT 路线的阈值。现代还有更快的理论算法，但主流库按实测阈值组成多级算法梯队，而不是仅实现渐近式最漂亮的一种。

#html.hr()
= 四、主流语言中大数的实现方式

== 1. Java 与 Python：标准能力的一部分

Java 标准库 `java.math.BigInteger` 是不可变任意精度有符号整数。`add`、`multiply` 等方法返回新对象，因此不存在调用者可观察的原地修改；位运算公开表现为无限长二进制补码语义，但实现可以把符号与幅值分开存储。就 `multiply` 而言，实现按内部 `mag` 数组的 `int` 元素数分梯队：少于 `KARATSUBA_THRESHOLD = 80` 时用朴素乘法，80 起改用 Karatsuba，达到 `TOOM_COOK_THRESHOLD = 240` 后再走 Toom-Cook 三路算法（Toom-3）。阈值是当前实现特征而非语言保证，OpenJDK 已把两处值由早期的 50/75 调整为 80/240。#cite(<java-biginteger>)#cite(<openjdk-biginteger>)

Python 的 `int` 本身就是任意精度整数，语法层面不区分机器小整数与大整数。数值增长越过内部范围后仍保持精确，但时间与空间当然会随位数增加；“不会溢出”不等于“运算成本仍为常数”。`int` 的乘法由 CPython 的 `Objects/longobject.c` 实现：两个操作数的内部 `PyLong` 数字都未超过 `KARATSUBA_CUTOFF = 70` 时用朴素乘法，否则进入 Karatsuba；`int` 乘法没有 Toom-Cook 或 FFT 路径。#cite(<cpython-longobject>) 固定宽度二进制协议、哈希截断或与 C 接口交互时，仍必须显式检查范围和字节序。

== 2. Rust 与 C++：通过库选择语义

Rust 标准库只提供固定宽度整数，常用 `num-bigint` 的 `BigUint` 表示非负幅值，`BigInt` 表示有符号整数。运算符 trait 具有拥有值与借用值的多种实现；循环中写 `&a * &b` 可以避免为了传参克隆两个大操作数，但结果缓冲仍需分配。`BigUint::mul` 的底层 `mac3` 按肢数选算法：32 个 `BigDigit` 以内逐肢乘加（朴素乘法），超过 32 后改用 Karatsuba（Toom-2），超过 256 后进入 Toom-3；阈值由 `cargo bench` 基准调出，属于当前实现细节而非接口契约。解析、格式化和字节转换都通过明确方法完成。#cite(<num-bigint>)

C++ 标准库同样没有统一任意精度整数。Boost.Multiprecision 提供与泛型数值代码较易结合的类型，GMP 则是常见的高性能底层库。二者的乘法梯队也不同：Boost 自研后端（如 `cpp_int`）只有朴素乘法与 Karatsuba，官方文档明确表示更高级的 Toom-Cook 与基于 FFT 的乘法尚未实现；GMP 则按机器调好的阈值依次启用朴素乘法、Karatsuba、更高阶 Toom-Cook，直至 Schönhage–Strassen 的 FFT 路径，操作数越大越依赖这一多级切换。#cite(<boost-multiprecision-perf>)#cite(<gmp-algorithms>) 不同后端在异常、内存分配、表达式模板、线程与许可证方面有不同约束；选择“大数库”不仅是比较乘法复杂度，还要看整个项目的接口边界。

== 3. 通用大数与密码学大数不是同一需求

密码学还要求常数时间、固定宽度模运算和避免秘密相关分支，普通 `BigInteger` 的快速通用算法不自动满足这些侧信道要求。序列化也必须规定符号、字节序和最小编码，不能直接转储实现内部 limb。

通用大数为了平均性能会根据数值长度切换分支、跳过高零肢并使用不同乘法内核；这些行为可能泄露操作数长度或内容。密码学实现更关心固定执行路径、模约减、秘密清零与经过审计的底层指令。即便二者都在做“几百位整数乘法”，工程目标也完全不同。

#table(columns:(1fr,1.3fr,1.1fr,1.5fr),table.header([规模],[典型算法],[复杂度],[主要代价]),[小],[朴素],[$O(n^2)$],[最小常数],[中],[Karatsuba],[$O(n^1.585)$],[递归临时量],[较大],[Toom-Cook],[约 $O(n^1.465)$],[求值插值],[巨大],[FFT/NTT],[$O(n log n)$],[变换与误差],[极巨大],[Schönhage–Strassen],[$O(n log n log log n)$],[复杂环运算])

#set text(lang: "en")
#bibliography("reference.bib", style: "ieee", full: true)
