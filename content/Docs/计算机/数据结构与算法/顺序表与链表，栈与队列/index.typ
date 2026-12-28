#import "../../../../index.typ": template, tufted
#show: template.with(
  tags: ("数据结构与算法",),
  title: "顺序表与链表，栈与队列",
  description: "从 Rust 的所有权与内存布局出发，理解线性表、栈和队列",
)

= 顺序表与链表，栈与队列

#tufted.full-width[
  #image("../header.jpg") 
  _Illustrated by #link("https://www.pixiv.net/users/11461045")[GAloDos]（Pixiv），#link("https://www.pixiv.net/artworks/144849473")[Source]_
]

设有三个元素 $a,b,c$，依次将它们写在纸上。若现在希望在 $a,b$ 之间插入一个 $x$，而原先又没有在两者之间留下足够的空白，那么大概要将 $b,c$ 擦去，向后挪一个位置重新写一遍。

有意思的是，在说明这个操作时，我们只说了要在 $a,b$ 之间插入一个元素，至于 $c$，从头到尾没有提到它，最后竟也得将它重新写一遍。事实上，若在 $b$ 以后还有许多个元素，按照这样的写法，它们一个也不能幸免。

这是因为我们不知不觉地将两件事情联系到了一起。说 $b$ 是 $a$ 的后继，原本只规定了两个元素在*线性表*（linear list）中的先后关系，在纸上却进一步要求存放 $b$ 的位置也恰好紧接在存放 $a$ 的位置之后。以下我们先保留这个要求，随后再来看将它去掉以后会发生什么。

// 因此，本章不会把顺序表、链表、栈和队列当成四个互不相关的名词。我们首先讨论*逻辑次序如何落实为物理布局*，再讨论*如何用接口限制访问方式*；Rust 实现中与所有权、借用和生命周期有关的注意事项，将单独放在 remark 中说明，避免打断数据结构与算法本身的推导。

#html.hr()

= 一、顺序表

*顺序表*是线性表的一种*存储实现*：逻辑上相邻的元素，在物理内存中也相邻。假如第一个元素地址为 $p$，每个元素占据 $s$ 字节，那么第 $i$ 个元素的地址就是 $p+i s$。正因地址能由一次乘加直接算出，按下标访问不需要从头遍历，复杂度为 $O(1)$。

长度在编译期固定时，可以使用数组 `[T; N]`，其中 `T` 是元素类型，`N` 是数组长度。然而实际程序往往无法预先知道元素数，因此更常用可增长数组 `Vec<T>`。一个 `Vec` 的值本身只保存三个字段：`ptr` 指向堆上的缓冲区，`len` 表示其中已经初始化的元素数，`capacity` 表示当前缓冲区最多容纳多少个元素。必须区分后两者：`0..len` 区间对应的内存已经存入数据，可以被当作元素读取；`len..capacity` 区间对应的内存已经申请，却还没有放入有效的 `T`，不能被当作元素读取。

#figure(
  image("images/seq-list.png", width: 82%, alt: "动态数组的长度、容量和扩容搬迁"),
  caption: [`len` 只统计已初始化元素；容量耗尽后，向量申请更大的缓冲区并移动已有元素。]
)

#tufted.definition[摊还复杂度（amortized）][一次扩容需要搬运 $n$ 个元素，是 $O(n)$；若容量按常数倍增长，连续 $n$ 次 `push` 的总搬运量是几何级数 $O(n)$，故单次 `push` 的摊还复杂度为 $O(1)$。]

若 `len == capacity`，再向一个存放非零大小元素的 `Vec` 中 `push` 一个元素，原来的空间便不够用了。此时当然可以另找一段较大的连续空间，将原来的元素依次移过去。所幸分配器有时还能在原处将这段空间扩大，因而一次扩容以后，首地址未必一定改变。

这里所说的“移过去”还值得稍加说明。例如 `T` 本身就是 `String`，那么连续放在 `Vec` 中的是一个个 `String` 的值，至于各个字符串所含的那些字节，本来就可以分别放在别处。因此即便整个数组换了一个位置，也完全用不着将每个字符串的内容都重新复制一遍。原来的资源仍然只有一份。

然而，若事先取得了 `&vec[i]`，它所指向的恰好就是可能被移走的那个位置。因此只要这个借用在 `push` 以后还要用到，Rust 就不会允许我们在中间这样可变地借用同一个 `Vec`。

下面的实现刻意把底层内存管理交给 `Vec<T>`，只实现“顺序表”这一层语义。这样既能看到接口和复杂度，也不会把主题淹没在分配器、对齐与 `MaybeUninit<T>` 等底层细节中：

```rust
#[derive(Debug, Default)]
pub struct SeqList<T> { data: Vec<T> }

impl<T> SeqList<T> {
    pub fn new() -> Self { Self { data: Vec::new() } }
    pub fn with_capacity(n: usize) -> Self {
        Self { data: Vec::with_capacity(n) }
    }
    pub fn len(&self) -> usize { self.data.len() }
    pub fn get(&self, i: usize) -> Option<&T> { self.data.get(i) }
    pub fn get_mut(&mut self, i: usize) -> Option<&mut T> { self.data.get_mut(i) }
    pub fn push(&mut self, value: T) { self.data.push(value); }
    pub fn insert(&mut self, i: usize, value: T) -> Result<(), T> {
        if i > self.len() { return Err(value); }
        self.data.insert(i, value); Ok(())
    }
    pub fn remove(&mut self, i: usize) -> Option<T> {
        (i < self.len()).then(|| self.data.remove(i))
    }
}
```

`get` 返回 `Option<&T>` 而不是直接索引，使“可能越界”成为返回类型的一部分，因此调用者必须手动处理可能获得 `None` 的情况。`get_mut(&mut self)` 的完整类型可以写成 `fn get_mut<'a>(&'a mut self, ...) -> Option<&'a mut T>`：返回引用的生命周期来自对顺序表的借用，不可能比顺序表本身活得更久。在这个可变引用存活期间，调用者也不能再次借用整个表去执行插入或删除。插入可能扩容，删除会搬移元素，若允许这些行为发生，旧引用就可能立即悬空或指向另一个元素。

当用户希望中间插入时，`Vec::insert(i, value)` 会把区间 `[i, len)` 整体向后移动一个槽位；删除时则把 `(i, len)` 向前移动。两者都必须特别处理 `i == len`、空表以及越界位置。若只关心快速删除而不要求保持顺序，可以使用 `swap_remove`：它把最后一个元素移到删除位置，从而把 $O(n)$ 降为 $O(1)$，代价是改变元素次序。#footnote[这个例子说明复杂度不是脱离接口的标签——“删除”究竟需不需要保持相对次序，直接决定可用的算法。]

总结时间复杂度，顺序表按下标访问为 $O(1)$；尾部追加摊还 $O(1)$；中间插入、删除要移动后缀，均为 $O(n)$。然而该复杂度只统计操作次数，而不考虑现代处理器的强大缓存机制。连续内存允许硬件预取器提前加载后续元素，也使一次缓存行能够带回多个值；所以即使在理论上中间插入、删除的操作对顺序表而言需要移动若干元素，它在真实机器上的运行效率仍有可能胜过只需改几个指针的链表。

#html.hr()

= 二、链表

回到最开始的 $a,b,c$。我们之所以知道读完 $a$ 以后该接着读 $b$，是因为事先约好了 $b$ 就放在紧接着的那个位置上。若不再作这样的约定，那么在读到 $a$ 的时候，便还得有办法知道到哪里去找 $b$。最直接的做法，当然是将 $b$ 所在的位置也同 $a$ 一起记下来。

这样，原来那个插入操作就变得相当简单了。将 $a$ 所记的地址先交给 $x$，再令 $a$ 记下 $x$ 的地址，沿着这些地址依次读过去，得到的便已经是 $a,x,b,c$。这一次连 $c$ 究竟放在哪里都不必知道。作为代价，每个节点除了本身所保存的元素以外，又多保存了一个指向后继的链接。由这些链接联系起来的线性表称为*链表*（linked list）。

== 1. 单链表、双链表与循环链表

=== a. 单链表

单链表的节点只保存一个后继指针。链表由首指针 `head` 进入；从首节点反复读取 `next`，就能按逻辑次序访问全部元素；末节点的 `next` 为空。因为节点不知道自己的前驱，所以在只持有当前节点时无法向前移动。头部插入和删除只改动 `head` 与一个 `next`，均为 $O(1)$；尾部插入若没有额外保存尾指针，则必须先走到链尾，仍为 $O(n)$。

#figure(
  image("images/singly-linked-list.png", width: 78%, alt: "单链表节点与后继指针"),
  caption: [节点只保存后继位置；末节点以空指针结束整条链。]
)

```rust
type Link<T> = Option<Box<Node<T>>>;
struct Node<T> { elem: T, next: Link<T> }

pub struct SinglyList<T> { head: Link<T>, len: usize }
impl<T> SinglyList<T> {
    pub fn new() -> Self { Self { head: None, len: 0 } }
    pub fn push_front(&mut self, elem: T) {
        let next = self.head.take();
        self.head = Some(Box::new(Node { elem, next }));
        self.len += 1;
    }
    pub fn pop_front(&mut self) -> Option<T> {
        self.head.take().map(|node| {
            self.head = node.next; self.len -= 1; node.elem
        })
    }
    pub fn iter(&self) -> impl Iterator<Item = &T> {
        std::iter::successors(self.head.as_deref(), |n| n.next.as_deref())
            .map(|n| &n.elem)
    }
}
```

#tufted.remark[Rust 中的单链表所有权][
`Box<Node<T>>` 表示节点独占后继，`Option` 表示后继是否存在。`push_front` 不能直接写 `next: self.head`，因为那会从借用的 `self` 中移出字段；`take()` 先用 `None` 占住原位置，再把旧链头作为完整值移出。`pop_front` 反向转移所有权：取得旧首节点后，把它拥有的后继交还给链表。

这种所有权关系是一棵退化的树，不需要引用计数。默认析构会沿 `Box` 链递归进行；若链表可能极长，可以实现迭代式 `Drop`，循环 `take` 后继，避免析构过程占用过深的调用栈。
]

=== b. 双链表

双链表的节点同时保存前驱 `prev` 与后继 `next`。它可以从首节点向后遍历，也可以从尾节点向前遍历；已知某个节点时，可以直接取得左右邻居。因此，在已持有目标节点的前提下，节点前后插入与删除都只需改动常数条连接。代价是每个节点多保存一个指针，而且每次修改都必须同时维护两个方向，边界情况也比单链表更多。

#figure(
  image("images/doubly-linked-list.png", width: 82%, alt: "双链表节点的前驱和后继指针"),
  caption: [相邻节点之间同时存在前向连接和后向连接。]
)

```rust
use std::{cell::RefCell, rc::{Rc, Weak}};
type Strong<T> = Option<Rc<RefCell<DNode<T>>>>;
type WeakLink<T> = Option<Weak<RefCell<DNode<T>>>>;
struct DNode<T> { elem: T, prev: WeakLink<T>, next: Strong<T> }
pub struct DoublyList<T> { head: Strong<T>, tail: Strong<T>, len: usize }

impl<T> DoublyList<T> {
    pub fn push_back(&mut self, elem: T) {
        let node = Rc::new(RefCell::new(DNode { elem, prev: None, next: None }));
        match self.tail.take() {
            None => self.head = Some(node.clone()),
            Some(old) => {
                node.borrow_mut().prev = Some(Rc::downgrade(&old));
                old.borrow_mut().next = Some(node.clone());
            }
        }
        self.tail = Some(node); self.len += 1;
    }
}
```

#tufted.remark[Rust 中的双向连接][
若 `prev` 与 `next` 都使用 `Rc` 强引用，相邻节点会互相维持引用计数，链表释放后节点仍无法销毁。因此示例让 `next` 使用 `Rc`，而 `prev` 使用不增加强计数的 `Weak`。由于 `Rc<T>` 只能直接提供共享引用，节点内部再套 `RefCell`，把“多读或一写”的检查移到运行期；重叠的 `borrow_mut()` 会导致 panic。

这种写法适合讲清关系，但有引用计数和动态借用成本。标准库可以把裸指针与必要的 `unsafe` 封装在私有实现中，再以安全接口维护首尾、长度和相邻连接的不变量。
]

=== c. 循环链表

循环链表把尾节点的后继重新指向首节点，因此从任意节点不断前进都会周期性回到原处。它没有空指针作为天然终点，遍历必须以元素个数、哨兵节点或“是否再次到达起点”为停止条件。轮转调度、循环播放与约瑟夫环都能直接利用这种周期结构。

#figure(
  image("images/circular-linked-list.png", width: 80%, alt: "尾节点重新指向首节点的循环链表"),
  caption: [循环链表没有天然终点；遍历必须保存长度或检测是否再次回到首节点。]
)

```rust
struct CNode<T> { elem: T, next: usize }
pub struct CircularList<T> {
    nodes: Vec<CNode<T>>,
    head: Option<usize>,
    tail: Option<usize>,
}

impl<T> CircularList<T> {
    pub fn new() -> Self {
        Self { nodes: Vec::new(), head: None, tail: None }
    }
    pub fn push_back(&mut self, elem: T) {
        let i = self.nodes.len();
        match (self.head, self.tail) {
            (None, None) => {
                self.nodes.push(CNode { elem, next: i }); // 自己构成一圈
                self.head = Some(i);
                self.tail = Some(i);
            }
            (Some(head), Some(tail)) => {
                self.nodes.push(CNode { elem, next: head });
                self.nodes[tail].next = i;
                self.tail = Some(i);
            }
            _ => unreachable!("head 与 tail 必须同时为空或非空"),
        }
    }
    pub fn values(&self) -> Vec<&T> {
        let mut out = Vec::with_capacity(self.nodes.len());
        if let Some(mut i) = self.head {
            for _ in 0..self.nodes.len() { // 不能等到 next == None
                out.push(&self.nodes[i].elem);
                i = self.nodes[i].next;
            }
        }
        out
    }
}
```

#tufted.remark[Rust 中的环与索引][
若直接用 `Rc` 把尾节点连回首节点，强引用环不会自然释放，至少一条边必须改用 `Weak`。示例改用 `Vec` 保存节点、以 `usize` 充当指针，这样没有引用环，也便于序列化。若进一步支持删除并复用槽位，应加入空闲链表与“代际索引”，防止旧索引误指后来放入同一槽的新对象。
]

== 2. 增删查改

以下都以双链表为语义模型。增删查改绝不仅仅只是修改几个指针那么简单，更关键的是一系列的边界条件。例如，空表的 `head` 与 `tail` 同时为空；非空表从 `head` 沿 `next` 恰好访问 `len` 个节点并到达 `tail`；首节点没有前驱，尾节点没有后继；任一相邻节点 `a`、`b` 同时满足 `a.next == b` 与 `b.prev == a`。

=== a. 节点的遍历与查找

从头或尾沿指针遍历需要 $O(n)$。已知位置 $i$ 时，若 $i < n/2$ 就从首节点向后走 $i$ 步，否则从尾节点向前走 $n-1-i$ 步，使实际步数降为 $O(min(i,n-i))$。按值查找仍需逐节点比较，最坏访问全部节点；若链表有序，可以在超过目标后提前结束，却仍不能像数组那样直接二分到中点。

```rust
fn node_at<T>(list: &DoublyList<T>, i: usize) -> Strong<T> {
    if i >= list.len { return None; }
    let mut cur = list.head.clone();
    for _ in 0..i { cur = cur?.borrow().next.clone(); }
    cur
}
```

#tufted.remark[Rust 中的节点句柄][
调用者若将这里返回的 `Rc` 保存起来，再把相应节点从链表中摘去，这个节点会立即被释放吗？链表固然已经不再拥有它，调用者手里却还有一份强引用。因此，若只希望调用者读到元素，可以在借用期间用闭包完成操作，或在 `T: Clone` 时返回元素的副本。若存储方式允许，也可直接返回受链表生命周期约束的借用。
]

=== b. 节点的插入与删除

插入 `x` 到 `left` 与 `right` 之间时，先保存两侧节点，再建立 `x.prev=left` 与 `x.next=right`，最后令 `left.next=x`、`right.prev=x`。这个次序保证中途始终保存着原后半段链表。若 `left` 不存在，`x` 成为新首节点；若 `right` 不存在，`x` 成为新尾节点；空表插入时，首尾同时指向唯一节点。

删除节点 `x` 时先保存其左右邻居，再令两邻居跨过 `x` 互相连接，最后清空 `x` 自身的连接。删除唯一节点会同时清空首尾；删除首节点只存在右邻居，删除尾节点只存在左邻居。完成结构更新之后再把长度减一，可使每条成功路径只修改一次计数。

```rust
fn insert_after<T>(list: &mut DoublyList<T>, at: &Rc<RefCell<DNode<T>>>, elem: T) {
    let right = at.borrow().next.clone();
    let node = Rc::new(RefCell::new(DNode {
        elem,
        prev: Some(Rc::downgrade(at)),
        next: right.clone(),
    }));
    if let Some(r) = right {
        r.borrow_mut().prev = Some(Rc::downgrade(&node));
    } else {
        list.tail = Some(node.clone()); // at 原来是尾节点
    }
    at.borrow_mut().next = Some(node);
    list.len += 1;
}

fn detach<T>(list: &mut DoublyList<T>, node: &Rc<RefCell<DNode<T>>>) {
    let left = node.borrow().prev.as_ref().and_then(Weak::upgrade);
    let right = node.borrow().next.clone();

    match &left {
        Some(l) => l.borrow_mut().next = right.clone(),
        None => list.head = right.clone(), // 删除头节点
    }
    match &right {
        Some(r) => r.borrow_mut().prev = left.as_ref().map(Rc::downgrade),
        None => list.tail = left.clone(), // 删除尾节点
    }
    node.borrow_mut().prev = None;
    node.borrow_mut().next = None;
    list.len -= 1;
}
```

#tufted.remark[Rust 实现中的动态借用][
代码先克隆左右句柄，再结束短暂的 `RefCell` 借用，避免在一次表达式中重叠借用同一节点。两个辅助函数还假定传入句柄确实属于该链表；生产接口应隐藏节点类型，防止混入其他链表的句柄。

`detach` 只摘下节点而不强行取出 `T`。外部若仍持有该节点的 `Rc`，`Rc::try_unwrap` 就不能成功；这说明共享所有权会直接影响“删除后能否返回元素所有权”的 API 设计。
]

#tufted.remark[边界清单][空表插入同时设置头尾；删除唯一节点同时清空头尾；删除头只更新新头的 `prev`；删除尾只更新新尾的 `next`；成功后恰好修改一次长度。把这些写成测试，比在代码里“凭感觉补分支”可靠。]

== 3. 进阶算法及变体

=== a. 快慢指针

快慢指针并不是某个固定算法，而是一种在同一条链上维持两个不同移动速度或不同间距的技巧。虽然链表不能用下标直接跳到目标位置，但两个指针之间的*相对运动*仍能编码长度与距离信息，并且只需要 $O(1)$ 额外空间。

一个最直接的用途是寻找单链表中点。令两个指针 `slow` 与 `fast` 都从首节点出发，`slow` 每轮前进一步，`fast` 每轮前进两步。当 `fast` 到达链尾时，它走过的距离约是 `slow` 的两倍，因此 `slow` 恰好位于中间。奇数长度链表只有一个中点；偶数长度链表有两个候选中点，下面的停止条件返回*后一个*中点。若希望返回前一个中点，可以在循环前进一步检查 `fast.next.next` 是否存在。

#figure(
  image("images/fast-slow.png", width: 76%, alt: "快指针走到链尾时慢指针位于中点"),
  caption: [每轮中 `fast` 走两步、`slow` 走一步；长度为 7 时，快指针到达节点 7，慢指针位于节点 4。]
)

```rust
fn middle<T>(head: &Link<T>) -> Option<&T> {
    let mut slow = head.as_deref();
    let mut fast = head.as_deref();

    while let Some(next) = fast.and_then(|node| node.next.as_deref()) {
        slow = slow.and_then(|node| node.next.as_deref());
        fast = next.next.as_deref();
    }
    slow.map(|node| &node.elem)
}
```

相同思想还能用于寻找倒数第 $k$ 个节点：先让 `fast` 前进 $k$ 步，再让两个指针同速前进；`fast` 到达链尾时，`slow` 与链尾恰好相距 $k$ 个节点。若预先前进不足 $k$ 步就遇到链尾，说明 $k$ 超过链表长度。相比先遍历一次求长度再遍历第二次，这种方法只需一次完整扫描。

快慢指针更著名的用途是 Floyd 判圈。让 `slow` 每次走一步、`fast` 每次走两步：若链表无环，快指针最终遇到空指针；若存在长度为 $c$ 的环，两者进入环后每轮相对接近一步，至多再过 $c$ 轮就会相遇。设表头到入环点距离为 $a$，相遇点距入环点为 $b$，慢指针走了 $a+b$ 步，快指针则多绕了若干整圈，于是有 $2(a+b)=a+b+k c$，即 $a+b=k c$。把一个指针移回表头，并让两个指针都改为每次一步：前者走 $a$ 步到入环点，后者从相遇点走 $a$ 步也恰好补足若干整圈，两者再次相遇的位置就是入环点。

#tufted.remark[Rust 与有环链表][
由 `Box` 独占后继的安全单链表不会形成环，所以 `middle` 可以直接借用节点，而 Floyd 判圈通常用于索引链表、共享节点结构或其他语言中的指针链。若以 `Vec<Node>` 和下标表示连接，快慢指针算法无需 `unsafe`，也能自然表示环。
]

=== b. 链表反转

反转单链表要求把每条 `u -> v` 改成 `v -> u`，同时让旧尾节点成为新首节点。若直接改写当前节点的 `next`，就会丢失尚未处理的后半段，所以每轮必须同时保存三个角色：已经反转完成的前缀 `prev`、当前节点 `curr`、尚未处理的后继 `next`。

#figure(
  image("images/reverse-list.png", width: 72%, alt: "链表反转过程中已反转前缀与待处理后缀"),
  caption: [`prev` 指向已经反转的前缀，`curr` 指向尚未处理后缀的首节点。]
)

循环开始时保持如下不变量：`prev` 中节点次序已经反转，`head` 仍保持剩余节点的原次序，并且两部分合起来恰好包含原链表全部节点。每轮先从当前节点取下后继，再令当前节点指回 `prev`，最后同时向前推进两部分边界：

```rust
fn reverse<T>(mut head: Link<T>) -> Link<T> {
    let mut prev = None;
    while let Some(mut node) = head {
        head = node.next.take();
        node.next = prev;
        prev = Some(node);
    }
    prev
}
```

空链表不进入循环，结果仍为空；单节点链表只执行一轮，节点的后继仍为空。一般情况下每个节点只访问一次，时间为 $O(n)$，除指针变量外不申请与 $n$ 有关的空间，因此额外空间为 $O(1)$。

递归写法可以先反转 `head.next`，再令原后继指回 `head`，但它需要 $O(n)$ 调用栈，链表很长时存在栈溢出的风险。分组反转、区间反转也建立在同一不变量上：先确定需要反转的边界，只对区间内节点执行上述步骤，最后把反转后的首尾与区间外两侧重新连接。

#tufted.remark[Rust 中的反转操作][
这段程序中最值得注意的大概是 `take()`。假设此时正好取到了 $b$，$a$ 已经反转完毕，$b$ 的后面还接着 $c$。若一上来就让 $b$ 指向 $a$，那么原来由 $b$ 所拥有的、从 $c$ 开始的那一段便无处可取了。

因而先对 `node.next` 作一次 `take()`，将原来的值取出来，原处留下 `None`。这样，余下的那一段已经有了着落，我们才可以放心地令 `node.next = prev`。就连线而言，所做的仍然只是将一根箭头反过来，就所有权而言，却同时交代清楚了这根箭头原先所指的那一段现在归谁所有。
]

=== c. 跳表

有序链表能够在超过目标键时提前停止，却仍然只能逐节点前进。跳表在底层有序链表之上增加若干稀疏层：高层只保留少量节点，用于跨过大段区间；越接近底层，节点越密集。查询从最高层首部开始，只要右侧节点键仍小于目标就向右移动；若再向右会越过目标，就下降一层。到达第零层后，当前位置的后继就是唯一可能等于目标的节点。

#figure(
  image("images/skip-list.png", width: 82%, alt: "多层有序链表构成的跳表"),
  caption: [高层跨越较长区间，底层包含全部键；查询沿“向右、向下”的路径逼近目标。]
)

插入时，查询过程要额外记录每一层最后一个小于新键的节点，通常称为 `update` 数组。随机生成新节点层高后，在每一层把新节点接到 `update[level]` 与其原后继之间。删除使用同一数组，让各层前驱越过目标节点即可。结构本身不进行旋转，复杂性集中在查找路径和多层连接维护上。

节点通常必定出现在第零层，并以概率 $p$ 继续晋升到下一层；于是达到至少第 $k$ 层的概率为 $p^k$。取 $p=1/2$ 时，第 $k$ 层期望只剩约 $n/2^k$ 个节点，最高层数为 $O(log n)$，查询、插入和删除的期望复杂度也为 $O(log n)$。随机结果仍可能产生很差的层高分布，所以最坏复杂度是 $O(n)$；工程实现会设置最大层数，避免异常随机序列无限增长。

```rust
struct SkipNode<K, V> {
    key: K,
    value: V,
    next: Vec<Option<usize>>, // 第 i 项是第 i 层的后继下标
}

struct SkipList<K, V> {
    nodes: Vec<SkipNode<K, V>>,
    head: Vec<Option<usize>>, // 哨兵在各层的首个后继
    levels: usize,
}
```

使用下标而非节点引用后，每个节点的 `next` 长度就是它的塔高，`head[level]` 相当于该层的哨兵后继。查询得到目标后，从第零层沿后继继续前进即可进行有序范围扫描。正因这种顺序扫描自然、更新只涉及局部连接，跳表常用于内存有序索引以及 LSM-tree 的 memtable；它也比需要多种旋转的平衡树更容易设计细粒度并发版本。

#tufted.remark[Rust 中的节点存储][
若跳表节点由大量相互引用组成，生命周期和可变借用会十分复杂。教学实现可把节点放入 `Vec` 或槽位表，以 `usize` 连接；支持删除复用时再加入代际索引。这样算法主体仍是“沿层移动”，Rust 特有的存储问题则被限制在节点池内部。
]

== 4. 当今链表的应用

现代 CPU 以缓存行为为中心，而链式节点分散，不仅额外指针放大内存占用，零碎内存分配对于操作系统来说也更加昂贵，并且缓存难以命中导致性能下降。因此大量业务代码用 `Vec`、`VecDeque`、紧凑 B 树或“数组 + 索引”来替代传统链表。不过，链表仍适合侵入式调度队列、内核对象表、内存分配器的空闲块、LRU 中“哈希表 + 双链表”的顺序维护，以及要求并行或节点地址稳定的场景。

#html.hr()

= 三、栈

到目前为止，无论采用哪一种存放方法，都还允许在表的中间插入一个元素。有时我们自己倒愿意将这个自由去掉。例如读到算式中连续出现的两个左括号，再读到一个右括号时，同它配对的总是最后读到而尚未配对的那个左括号。将它取出来以后，倒数第二个又恰好变成了最后一个。因而将这些左括号依次存入线性表，无论存入还是取出，所用到的始终都是同一端。

栈的抽象只有后进先出：最后压入的元素最先弹出。它至少提供 `push`、`pop` 和 `peek` 三个操作。注意：栈只关心数据的访问顺序，而不关心数据的存储方式，因此底层实现既可以使用顺序表也可以使用链表。这正是“接口与实现分离”的意义：调用者依赖后进先出的行为契约，而不是依赖 `Vec` 的某个具体字段。只要新实现仍满足同一契约，库作者便可以在不改业务逻辑的前提下替换内存布局、加入容量限制或记录统计信息。

#figure(
  image("images/stack.png", width: 45%, alt: "栈顶压入与弹出元素"),
  caption: [`push` 与 `pop` 都只作用于栈顶，底部元素不会被直接访问。]
)

例如，一种基于顺序表的栈的实现方式如下：

```rust
pub trait Stack<T> {
    fn push(&mut self, value: T);
    fn pop(&mut self) -> Option<T>;
    fn peek(&self) -> Option<&T>;
    fn is_empty(&self) -> bool;
}
impl<T> Stack<T> for Vec<T> {
    fn push(&mut self, v: T) { Vec::push(self, v) }
    fn pop(&mut self) -> Option<T> { Vec::pop(self) }
    fn peek(&self) -> Option<&T> { self.last() }
    fn is_empty(&self) -> bool { Vec::is_empty(self) }
}
```

表达式求值、括号匹配、深度优先搜索等看似毫无关系的问题，实质上底层都需要保存“尚未处理完、稍后按相反顺序恢复”的状态，而这便是栈显露手脚的地方。

== 1. 顺序栈与链式栈

顺序栈以 `Vec` 尾部作为栈顶，`push` 对应 `Vec::push`，`pop` 对应 `Vec::pop`，两者摊还 $O(1)$ 且缓存友好，通常是首选。链式栈就是只在头部插删的单链表，每次操作最坏 $O(1)$，也不会因为扩容整体移动元素，但每个元素都需要一次独立分配。

#tufted.remark[调用栈与栈容器][
不要把“调用栈”与栈容器混为一谈。调用栈由编译器和运行时保存返回地址、局部变量与寄存器等函数帧，容量通常有限，递归过深会导致栈溢出；`Vec<T>` 实现的栈容器本身只在调用栈上保存三个机器字，真正的元素位于堆上。把递归 DFS 改成显式 `Vec` 栈，正是把不可控的调用栈消耗转化为可增长的堆内存。
]

== 2. 主流语言中栈的实现方式

Rust 通常直接使用 `Vec<T>`；C++ 的 `std::stack` 是容器适配器，默认底层为 `deque`；Java 的旧 `Stack` 继承 `Vector`，新代码通常以 `ArrayDeque` 实现 `Deque` 接口。共同趋势是保留栈接口、复用成熟顺序容器，而非单独维护链式栈。

#html.hr()

= 四、队列

若将刚才存入的元素依次记作 $a,b,c$，从栈中取出的次序便是 $c,b,a$。现在希望先存入的 $a$ 也先取出，仍从表尾插入，只将取出的位置移到表头即可。

队列提供先进先出的 `enqueue` 与 `dequeue`：新元素从队尾进入，旧元素从队首离开。操作系统的就绪任务、网络数据包和图的广度优先遍历都具有这种“先到先处理”的语义。

== 1. 顺序队列

=== a. 基本表示

最直接的顺序队列是在一段固定数组中连续存放元素，并维护队首下标 `front` 与下一个可写位置 `rear`。初始时二者都为零；入队把元素写入 `array[rear]`，再令 `rear += 1`；出队读取 `array[front]`，再令 `front += 1`。队列中的有效区间始终是半开区间 $["front", "rear")$，因而 `front == rear` 表示队空。只要队尾尚未抵达数组末端，入队和出队都只改一个下标，时间复杂度为 $O(1)$。

这种实现虽然简单，却没有真正解决数组空间的重复利用问题。设容量为 8，先入队 8 个元素，再出队前 5 个元素。此时下标 0 至 4 已经空闲，队列中实际上只剩 3 个元素；然而 `rear == 8`，队尾已经越过数组的最后一个槽位，新的元素仍然无法写入。队列“逻辑上未满、表示上却无法继续入队”的现象称为*假溢出*。

=== b. 为什么不能简单搬移元素

一种补救方法是在每次出队后，把余下元素整体向数组开头移动，使 `front` 重新变为零；这样确实能够回收前部空间，但一次出队需要移动 $n-1$ 个元素，复杂度从 $O(1)$ 退化为 $O(n)$。也可以等到 `rear` 抵达末端时再集中搬移，这只把成本推迟到了某一次入队，并没有消除搬移；在实时任务或延迟敏感的系统中，这种偶发的长停顿同样不可忽略。

真正需要改变的不是元素，而是“逻辑位置如何对应物理槽位”。当队尾抵达数组末端，而数组开头已经因出队出现空槽时，若允许队尾回到下标零继续写入，所有已释放空间便都能复用。由此自然得到环形队列。

== 2. 环形队列与链式队列

仔细想来，所谓数组末端已经没有位置了，实际上仅仅是说下标不能再增加 1 了。若先前已经从队首取出了若干个元素，那么数组开头的那几个位置恰好是空着的。将下标加 1 以后再对数组长度取余，原来排在最后一个位置后面的，便十分自然地又是第 0 个位置了。

=== a. 环形队列

环形队列把长度为 $m$ 的数组首尾视为相接：逻辑下标 $i$ 对应物理下标 $i mod m$。因此，推进队首使用 $("front"+1) mod m$，推进队尾也使用相同规则。所谓“环形”只是下标的解释方式发生回绕，内存中的数组本身仍是一段普通的连续空间；它以常数时间的下标计算消除了顺序队列的假溢出与元素搬移。

#figure(
  image("images/ring-queue.png", width: 58%, alt: "环形缓冲区的首尾位置与回绕"),
  caption: [逻辑队尾越过缓冲区末端后回到下标零；空槽仍属于已分配容量。]
)

```rust
pub struct RingQueue<T> {
    buf: Vec<Option<T>>, head: usize, len: usize,
}
impl<T> RingQueue<T> {
    pub fn with_capacity(cap: usize) -> Self {
        assert!(cap > 0);
        Self { buf: (0..cap).map(|_| None).collect(), head: 0, len: 0 }
    }
    pub fn enqueue(&mut self, x: T) -> Result<(), T> {
        if self.len == self.buf.len() { return Err(x); }
        let tail = (self.head + self.len) % self.buf.len();
        self.buf[tail] = Some(x); self.len += 1; Ok(())
    }
    pub fn dequeue(&mut self) -> Option<T> {
        if self.len == 0 { return None; }
        let x = self.buf[self.head].take();
        self.head = (self.head + 1) % self.buf.len(); self.len -= 1; x
    }
}
```

`Option<T>` 精确表示槽位是否已初始化，避免从未初始化内存读取 `T`。入队时先检查满，再计算尾位置并写入；出队时先检查空，通过 `take()` 取走元素并留下 `None`，最后推进头下标。更新次序看似无关紧要，但若将来把队列改造成并发结构，写入元素与发布新尾位置之间还必须建立正确的内存顺序。

不过，这样规定以后又出现了一件颇为有趣的事情。设数组长度为 5，起初队首与下一次写入的位置都在 0。连续写入 5 个元素，写入位置依次经过 1、2、3、4，最后竟又回到了 0。前后两次的下标完全相同，队列却一次是空的，一次是满的。

上面的程序还另外记下了 `len`，因而分别由 `len == 0` 与 `len == capacity` 就可以区别这两种情形。若不愿意另记长度，亦可以约定始终留出一个空位。这样 `front == rear` 就只表示空，而 `(rear + 1) % capacity == front` 表示满。代价是原本长为 5 的数组现在至多只能存放 4 个元素。

#tufted.remark[语言与实现][代码中的 `Option<T>` 与 `take()` 是 Rust 用来安全表示“槽位当前没有已初始化元素”的方式；它们服务于内存安全，并不是环形队列算法本身的必要组成。其他语言可以用长度、状态位或受控的未初始化存储表达同一算法。]

=== b. 链式队列

链式队列为每个元素分配一个节点，并同时保存头指针与尾指针。入队把新节点接到旧尾节点之后并更新尾指针；出队移走头节点并让头指针指向其后继。只要两个指针都被维护，两种操作都是 $O(1)$，而且不会出现固定数组意义上的“满”。当最后一个节点被移走时，头、尾必须同时恢复为空，否则尾指针会悬空。

链式表示以逐节点分配、额外指针和较差的缓存局部性换取了无需搬移、容量按节点增长以及节点地址稳定。它适合节点本来就属于其他链式结构，或必须长期保持地址稳定的场景；作为普通 FIFO 容器时，能够增长的环形缓冲区通常具有更好的常数性能。

== 3. 变体

=== a. 双端队列

双端队列允许两端插删。Rust 的 `VecDeque` 是可增长环形缓冲区，两端操作摊还 $O(1)$；由于发生回绕，元素可能分成两段，可用 `make_contiguous` 旋转成连续切片。

=== b. 优先队列

优先队列取出的不是最早进入者，而是优先级最高者。Rust 的 `BinaryHeap` 是最大二叉堆：查看堆顶 $O(1)$、插入和弹出 $O(log n)$。它将在#link("../树与堆/")[树与堆]中完整实现；此处只需记住，“队列”描述接口顺序，“堆”描述一种实现。

=== c. 阻塞队列

阻塞队列在空时让消费者等待、满时让生产者等待。它不只是一种容器，还包含并发同步协议。Rust 可用 `std::sync::mpsc::sync_channel` 获得有界通道，或用 `Mutex<VecDeque<T>> + Condvar` 实现；等待必须放在循环中重新检查条件，以防虚假唤醒。

== 4. 主流语言中队列的实现方式

容器的名称并不能说明其布局。判断一种队列属于顺序、环形还是链式实现，应继续查看它怎样存放元素、怎样复用队首释放的空间，以及扩容时是否需要重排元素。

// #table(
//   columns: 3,
//   table.header([语言], [常用队列类型], [实际布局]),
//   [Rust], [`VecDeque<T>`], [可增长环形缓冲区#footnote[元素存放在数组式缓冲区中，首尾下标可以回绕；逻辑序列因此可能分成缓冲区末尾与开头两段。两端插删为摊还 $O(1)$。]],
//   [Java], [`ArrayDeque<E>`], [可增长环形数组#footnote[它属于环形顺序存储而不是链表：队首、队尾下标在数组中回绕，容量不足时再扩容。普通单线程 FIFO 通常用它。]],
//   [Java], [`ArrayBlockingQueue<E>`], [定长环形数组#footnote[它属于环形顺序存储而不是链表：队首、队尾下标在数组中回绕，容量固定。多线程 FIFO 通常用它。]],
//   [Java], [`LinkedList<E>`、`LinkedBlockingQueue<E>`], [链式#footnote[前者以双向链表实现 `Deque`，后者以链节点组成可选有界的阻塞队列；它们承担节点分配与指针开销。]],
//   [C++], [`std::queue<T>`], [容器适配器，默认底层为 `std::deque<T>`#footnote[`queue` 本身不规定单独的存储结构，只把底层容器的 `push_back` 与 `pop_front` 暴露为 FIFO 接口；也可显式改用 `std::list<T>`。标准只规定 `deque` 的接口与复杂度，常见实现采用分块顺序存储，但具体布局属于实现细节。]],
// )

#table(
  columns: 3,
  table.header([语言], [常用队列类型], [实际布局]),
  [Rust], [`VecDeque<T>`], [可增长环形缓冲区],
  [Java], [`ArrayDeque<E>`], [可增长环形数组],
  [Java], [`ArrayBlockingQueue<E>`], [定长环形数组],
  [Java], [`LinkedList<E>`\ `LinkedBlockingQueue<E>`], [链式],
  [C++], [`std::queue<T>`], [容器适配器，默认底层为 `std::deque<T>`],
)

因此，Rust 的标准通用队列应归为*可增长环形顺序存储*，Java 同时提供数组式与链式选择，而 C++ 的 `std::queue` 应先看它适配的底层容器，不能脱离模板参数简单归类。#cite(<rust-vecdeque>)#cite(<java-arraydeque>)#cite(<java-arrayblockingqueue>)#cite(<cpp-queue>)

#html.hr()

= 五、总结

#table(
  columns: (1.2fr, 1fr, 1fr, 1fr, 1.6fr),
  table.header([结构], [随机访问], [端部插删], [中间插删], [优先场景]),
  [顺序表], [$O(1)$], [尾部摊还 $O(1)$], [$O(n)$], [默认选择、遍历密集],
  [链表], [$O(n)$], [已知节点 $O(1)$], [已知节点 $O(1)$], [稳定地址、拼接],
  [栈], [—], [$O(1)$], [—], [回溯、解析、调用帧模型],
  [环形队列], [$O(1)$], [摊还 $O(1)$], [$O(n)$], [任务缓冲、双端调度],
  [优先队列], [仅堆顶 $O(1)$], [$O(log n)$], [—], [调度、最短路],
)

选择结构时先写出需要的接口，再看数据规模、缓存局部性、地址稳定性与并发约束。大多数情况下，连续或分块连续的布局比“教科书上指针操作次数更少”的链表更快。

#set text(lang: "en")

#bibliography("reference.bib", style: "ieee", full: true)
