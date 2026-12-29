// 论文正文 main-en.typ，图示按正文示例与实验数据重绘。
#import "@preview/touying:0.8.0": *
#import themes.simple: simple-theme, slide
#import "@preview/fletcher:0.6.0": diagram, node, edge
#import "@preview/cetz:0.5.3": canvas, draw

#let ink = rgb("#163453")
#let sea = rgb("#00796c")
#let mint = rgb("#c1ede2")
#let muted = rgb("#506881")
#let pale = rgb("#e9f0f5")
#let rust = rgb("#bd492c")
#set document(title: "边缘 GPU 上的多模型实时推理调度")
#show: simple-theme.with(
  header: none, header-right: none, footer: none, footer-right: none,
  subslide-preamble: none,
  // 双屏演讲版：typst compile --input notes=true slides.typ slides-presenter.pdf
  config-common(
    notes-fn: touying-notes.with(
      header: none, fill: white,
      note-setting: note => pad(x: 36pt, y: 32pt, {
        set text(font: ("Arial", "Microsoft YaHei"), lang: "zh", size: 19pt, fill: ink)
        set par(leading: 0.55em, spacing: 0.8em)
        note
      }),
    ),
    show-notes-on-second-screen: if sys.inputs.at("notes", default: "false") == "true" { right } else { none },
  ),
  config-page(margin: (x: 40pt, y: 33pt)),
)
#set text(font: ("Arial", "Microsoft YaHei"), lang: "zh", fill: ink, size: 18pt)
#let title(body) = block(below: 22pt, text(30pt, weight: "bold", body))
#let sub = text.with(size: 15.5pt, fill: muted)
#let key = text.with(fill: sea, weight: "bold")
#let flow = diagram.with(node-stroke: none, node-fill: pale, node-inset: 12pt,
  edge-stroke: 1.6pt + muted, spacing: (34pt, 30pt))

// 时间轴统一以每个任务的实际耗时确定条宽。
#let timeline(limit, unit, stepwidth, rows, gap: 44, half: 17) = align(center, canvas(length: 1pt, {
  import draw: *
  let end = limit * stepwidth
  let base = -gap * (rows.len() - 1)
  for (i, (label, parts, result, col)) in rows.enumerate() {
    let y = -gap * i
    content((-18,y), text(16pt,label), anchor: "east")
    rect((0,y - half),(end,y + half), fill: pale, stroke: none)
    let x = 0
    for (n, name, color) in parts {
      let w = n * stepwidth
      rect((x,y - half),(x+w,y + half), fill: color, stroke: none)
      content((x+w/2 + (if limit == 12 and n == 10 and x > 0 {18} else {0}),y),text(15pt, if color == mint {ink} else {white},weight:"bold",name))
      x += w
    }
    content(((if limit == 12 {18} else {20}) * stepwidth + 14,y),text(16pt,col,weight:"bold",result),anchor:"west")
  }
  line((end,24),(end,base - 23),stroke:(paint:rust, thickness:1.6pt,dash:"dashed"))
  content((end,39),text(16pt,rust)[截止 #limit #unit])
}))

#set par(leading: 0.55em, justify: false)
#let band(body) = block(width:100%,fill:rgb("#e7f6f1"),inset:(x:14pt,y:11pt),body)
#let data = table.with(stroke: none, inset:(x:8pt,y:7pt), fill:(x,y)=>if y==0 {pale} else if calc.even(y) {rgb("#f4f8fa")}, align:(x,y)=>if x==0 {left} else {right})

// 封面和两页过渡共用深色背景。每段讲稿随放映版导出。
#let divider = slide.with(config: config-page(fill: ink))
#let section(name, lead) = divider[
  #align(left + horizon)[
    #text(43pt, fill:white, weight:"bold", name)
    #v(8pt)
    #text(21pt, fill:mint, lead)
  ]
]
#divider[
  #set text(fill:white)
  #v(1fr)
  #text(41pt,weight:"bold")[边缘 GPU 上的多模型实时推理调度]
  #v(14pt)
  #text(24pt,fill:mint)[RA-Pareto：基于负载风险的请求准入与提前退出策略]\
  #text(15pt,fill:mint)[Pantheon: Preemptible Multi-DNN Inference on Mobile Edge GPUs · MobiSys 2024]
  #v(14pt)
  #text(19pt)[王俊亚 · 26214394]
  #v(28pt)
  #align(center,canvas(length:1pt,{
    import draw: *
    for (i, widths) in ((105,63,154,92,48,118,97,42),(76,46,106,63,34,84,69,30),(76,46,106,63,34,84,69,30,88,60)).enumerate(){
      let x = 0
      for (j,w) in widths.enumerate(){
        let y = -32*i
        rect((x,y),(x+w,y+20),stroke:none,fill:if x+w>610 {rgb("#ed9a78")} else {(mint,rgb("#41bfa9"),rgb("#82a3c1")).at(calc.rem(j,3))})
        x += w+5
      }
    }
    line((610,37),(610,-80),stroke: (paint:white,thickness:1.6pt,dash:"dashed"))
  }))
  #v(1fr)
]
#speaker-note[
  这项工作研究多个神经网络共享一块边缘 GPU 时的调度问题。一次推理多占用几毫秒，就可能使排队的请求错过截止时间。我们从 Pantheon 在过载时的行为出发，讨论调度器可以怎样安排这些请求。
]

// 正文一
#slide[
  #set text(15.5pt)
  #show math.equation.where(block: true): set text(18pt)
  #title[Pantheon 在过载时仍会保留超时请求]
  #grid(columns:(0.96fr,1.04fr),gutter:26pt,align:horizon,[
    #text(18pt,weight:"bold",fill:sea)[原有调度策略]

    新请求到达后，Pantheon 先按截止时间检查完整运行的方案。若有请求会超时，就让准确率损失最小的模型提前退出，再重新检查。
  ],[
    #set text(15pt)
    #align(center,flow(spacing:(21pt,20pt),node-inset:9pt,
      node((0,0),[计算块 1]),edge("->"),node((1,0),[计算块 2]),edge("->"),
      node((2,0),[计算块 3]),edge("->"),node((3,0),[完整预测]),
      edge((0,0),(0,1),"->"),node((0,1),[出口 1],fill:mint),
      edge((1,0),(1,1),"->"),node((1,1),[出口 2],fill:mint)))
  ])
  #v(1fr)
  #text(18pt,weight:"bold",fill:sea)[三个请求同时到达时的调度结果]

  三个请求共用一块 GPU，时限均为 10 毫秒。即使都选最快的出口，三个请求也需要 18 毫秒。执行完 A 后只剩 2 毫秒，B 和 C 中的任何一个都来不及完成。
  #v(1fr)
  #timeline(10,"ms",23,(
    ([保留全部请求],((8,[A   8 ms],ink),(5,[B   5 ms],rust),(5,[C   5 ms],rust)),[仅 A 按时完成],rust),
    ([拒绝请求 A],((5,[B   5 ms],sea),(5,[C   5 ms],mint)),[B 和 C 按时完成],sea),
  ))
  #v(1fr)
  #band[调度器在执行前拒绝 A 就能腾出 8 毫秒，让 B 和 C 都按时完成。此时按时完成的请求数从 1 个增至 2 个。]
]
#speaker-note[
  Pantheon 在每次请求到达时先尝试完整运行所有模型，并按截止时间检查队列。如果有请求来不及完成，调度器就让其中一个模型提前退出。图中的三个请求都已经选了最快的出口。先执行 A 后只剩两毫秒，无法完成 B 或 C。拒绝 A 就能让 B 和 C 都按时完成。
]

#section[风险感知调度方法][请求准入、出口选择与 GPU 时间定价]
#speaker-note[
  前面的例子里，拒绝一个请求就能让另外两个按时完成。如果新请求随时可能到来，调度器怎样判断现在是否值得省下这几毫秒？下面先介绍判断依据，再用同一组请求走一遍两种调度策略。
]

// 正文二
#slide[
  #set text(15.5pt)
  #title[贪心准入与 Pareto 搜索的切换条件]
  RA-Pareto 根据到达风险和 GPU 负载，在#key[零价格贪心准入]和#key[正价格 Pareto 搜索]两条分支之间切换。
  #v(1fr)
  #align(center,flow(node-inset:10pt,spacing:(33pt,17pt),
    node((0,0),text(white,weight:"bold")[检查到达风险 $R$\ 和近期负载 $U$],fill:ink),
    edge("->"),node((1,0),[至少一项未超过阈值]),edge("->"),
    node((2,0),text(ink,weight:"bold")[贪心准入　$lambda = 0$]),
    edge((0,0),(0,1),(1,1),"->"),node((1,1),[$R > 0.0625$ 且 $U > 50%$],fill:mint),edge("->"),
    node((2,1),text(white,weight:"bold")[Pareto 搜索　$lambda = lambda_"max"$],fill:sea)))
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:32pt,[
    #text(18pt,weight:"bold",fill:sea)[到达风险 $R$]
    #v(7pt)
    #canvas(length:1pt,{
      import draw: *
      for (y,name,times,c) in ((0,[规律到达],range(5,100,step:10),muted),(-35,[集中到达],(4,7,10,14,42,46,72,76,79,82),sea)){
        content((-12,y),text(14pt,name),anchor:"east")
        line((0,y),(263,y),stroke:1pt+muted)
        for t in times {line((t*2.63,y - 10),(t*2.63,y+10),stroke:3pt+c)}
      }
      content((0,-60),text(13pt,muted)[0 ms],anchor:"west")
      content((263,-60),text(13pt,muted)[100 ms],anchor:"east")
    })
    #v(5pt)
    每条竖线代表一次请求。调度器用间隔方差除以平均间隔的平方，再对各条流取平均。
  ],[
    #text(18pt,weight:"bold",fill:sea)[近期负载 $U$]
    #v(7pt)
    #canvas(length:1pt,{
      import draw: *
      rect((0,-37),(340,0),fill:pale,stroke:none)
      rect((0,-37),(272,0),fill:sea,stroke:none)
      content((101,-18),text(16pt,white,weight:"bold")[预计用时 80 ms])
      content((306,-18),text(14pt,ink)[20 ms])
      line((170,-44),(170,7),stroke:(paint:ink,thickness:1.6pt,dash:"dashed"))
      content((170,-60),text(13pt,muted)[负载阈值 50%])
      content((340,-60),text(13pt,muted)[100 ms],anchor:"east")
    })
    #v(5pt)
    若最近 100 ms 的请求都选择准确率最高的出口，合计需要 80 ms，则负载为 80%。
  ])
  #v(1fr)
  #band[假设 $R$ 保持在 0.10。当负载从 80% 降至 50% 时，调度器就从 #key[Pareto 搜索] 切换到 #key[贪心准入]。]
]
#speaker-note[
  RA-Pareto 有两条调度分支，分别使用贪心准入和 Pareto 搜索。调度器先根据最近的请求判断是否需要给 GPU 时间定价。只有请求到达的间隔波动很大，同时 GPU 负载也高，才启用固定单价，选择 Pareto 分支。只要有一项没有超过阈值，就使用零价格的贪心分支。

  为什么要同时看两个指标？左图的两行各有十个请求。请求挤在一起时，后来的请求更容易排队。如果 GPU 有足够的空闲时间，通常就能消化这段额外的等待。负载也高时，当前请求多算几毫秒就可能让后续请求超时，这时提前退出更有价值。

  右图中，最近一百毫秒的请求如果都选准确率最高的出口，合计需要八十毫秒，负载就是百分之八十。假设到达风险为 0.10，两项都超过阈值。现在把负载降到百分之五十，保持到达风险不变。负载刚好等于阈值，所以调度器切换到贪心分支。

  固定单价由模型的出口数据预先算出。比较同一模型的两个出口，用较慢出口增加的得分除以额外用时，再取所有模型中的最大比值。

  两条分支共用一次快速检查。只要每个请求各自选出的最优方案合在一起能按时完成，调度器就直接返回。只有检查失败，才需要执行选中的算法。下一页用同一组请求说明这一步。
]

// 正文三
#slide[
  #set text(15.5pt)
  #title[请求准入与模型出口的联合选择]
  #grid(columns:(1fr,1.12fr),gutter:20pt,align:horizon,[
    #band[#align(center)[#text(19pt,weight:"bold")[净收益 $=$ 预测得分 $-$ #text(sea)[$lambda times$ GPU 用时]]]]
  ],[
    A、B、C 同时到达，时限均为 14 ms。每个请求可选完整运行、提前退出或拒绝。
  ])
  #v(1fr)
  #align(center,flow(spacing:(26pt,10pt),node-inset:7pt,
    node((0,1),[为每个请求选择\ 净收益最高的方案]),
    edge("->"),node((1,1),[检查各请求\ 能否按时完成],fill:ink.lighten(83%)),
    edge((1,1),(1,0),(2,0),"->"),node((2,0),[全部按时完成]),edge("->"),
    node((3,0),[直接采用当前方案]),
    edge((1,1),(2,1),"->"),node((2,1),[超时且未定价\ （$lambda = 0$）]),edge("->"),
    node((3,1),[贪心准入]),
    edge((1,1),(1,2),(2,2),"->"),node((2,2),[超时且已定价\ （$lambda =$ 固定单价）],fill:mint),edge("->"),
    node((3,2),text(white,weight:"bold")[Pareto 剪枝与选择],fill:sea)))
  #v(1fr)
  #grid(columns:(1fr,1.05fr),gutter:24pt,align:horizon,[
    #text(17pt,weight:"bold",fill:sea)[提前退出示例] #h(1fr)#text(14pt,muted)[单价约 0.0213 分/ms]
    #v(3pt)
    #data(columns:(1fr,1fr,1fr,1fr),inset:(x:8pt,y:5pt),
      [请求],[用时],[预测得分],[净收益],
      [A],[8 ms],[0.97],[0.800],
      [B],[6 ms],[0.99],[0.862],
      [C],[4 ms],[0.91],[0.825])
  ],[
    #text(17pt,weight:"bold",fill:sea)[启用定价后仍超时 4 ms]
    #v(2pt)
    完整运行各需 10 ms，得 1 分，净收益约为 0.787。即使都提前退出也需 18 ms。
    #v(5pt)
    #align(center,canvas(length:1pt,{
      import draw: *
      for (x,w,label,c) in ((0,8,[A   8 ms],ink),(8,6,[B   6 ms],sea),(14,4,[C   4 ms],rust)){
        rect((x*19,0),((x+w)*19,26),fill:c,stroke:none)
        content(((x+w/2)*19,13),text(14pt,white,weight:"bold",label))
      }
      line((266,-6),(266,34),stroke:(paint:rust,thickness:1.2pt,dash:"dashed"))
      content((266,-16),text(14pt,rust)[截止 14 ms])
    }))
  ])

]
#speaker-note[
  现在有三个请求同时排队，截止时间都是第十四毫秒。我们按 A、B、C 的顺序检查。对每个请求，可以拒绝、提前退出或完整运行。拒绝不占用后续 GPU 时间，得分为零。完整运行各需十毫秒，得一分。提前退出的相对得分和用时列在左下表。

  先按正价格算一次。以 B 为例，提前退出能得 0.99 分，用时六毫秒。扣掉约 0.128 分，净收益约为 0.862。完整运行的净收益只有 0.787，所以 B 会选择提前退出。A 和 C 也一样，但三个最快出口加起来仍需十八毫秒。

  调度器先做这次独立检查，因为各请求最高净收益的总和给出了当前队列的上界。如果能按时完成，就可以直接返回。本例连最快的组合都超时。下面先假设近期到达规律，看看零价格时会怎样安排，再回到启用定价的情形。
]

// 正文四
#slide[
  #set text(15.5pt)
  #title[零价格下的贪心准入]
  当 $lambda=0$ 时，A、B、C 都倾向于完整运行，合计需要 30 ms。调度器先确定 14 ms 内最多能接收几个请求。
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:30pt,[
    #text(18pt,weight:"bold",fill:sea)[按最快出口确定准入名单]
    #v(6pt)
    #canvas(length:1pt,{
      import draw: *
      for (i,label,parts) in ((0,[加入 A],((8,[A  8],ink),)),(1,[加入 B],((8,[A  8],ink),(6,[B  6],sea))),(2,[加入 C],((8,[A  8],ink),(6,[B  6],sea),(4,[C  4],rust))),(3,[移除 A],((6,[B  6],sea),(4,[C  4],ink)))) {
        let y = -36*i
        content((-10,y),text(14pt,label),anchor:"east")
        rect((0,y - 12),(210,y+12),fill:pale,stroke:none)
        let x = 0
        for (n,name,c) in parts {
          rect((x,y - 12),(x+n*15,y+12),fill:c,stroke:none)
          content((x+n*7.5,y),text(14pt,white,weight:"bold",name))
          x += n*15
        }
      }
      line((210,18),(210,-126),stroke:(paint:rust,thickness:1.4pt,dash:"dashed"))
      content((210,32),text(14pt,rust)[截止 14 ms])
    })
    #v(6pt)
    加入 C 后，最短总用时达到 18 ms。移除耗时最长的 A 后，B 和 C 最快只需 10 ms。
  ],[
    #text(18pt,weight:"bold",fill:sea)[为 B 和 C 重新选择出口]
    #v(8pt)
    先尝试完整运行。若会超时，就优先让每节省 1 ms 损失分数最少的请求提前退出。
    #v(4pt)
    #data(columns:(auto,1fr,1fr,1.35fr),inset:(x:6pt,y:7pt),
      [请求],[节省用时],[得分损失],[每毫秒损失],
      key[B],[4 ms],[0.01],key[0.0025],
      [C],[6 ms],[0.09],[0.0150])
    #v(9pt)
    #align(center,flow(node-inset:6pt,spacing:(18pt,10pt),
      node((0,0),[均完整运行\ *20 ms*]),edge("->"),
      node((1,0),[B 提前退出\ *16 ms*]),edge("->"),
      node((2,0),[C 也提前退出\ *10 ms*],fill:mint)))
  ])
  #v(1fr)
  #band[#key[贪心选择的代价]　B 和 C 都提前退出，合计得 1.90 分。只让 C 提前退出就能按时完成，得分为 1.91。]
]
#speaker-note[
  假设同样的三个请求来自规律到达的请求流，时间单价为零。单独看，每个请求都偏好完整运行，合计需要三十毫秒，超过了十四毫秒的时限。贪心准入先用最快出口计算最多能接收几个请求。A 占八毫秒，加入 B 后正好十四毫秒。再加上 C 就超出四毫秒。调度器从已经检查过的请求中移除用时最长的 A，留下 B 和 C。

  准入确定后，调度器重新从完整模型出口开始选。B 和 C 都完整运行需要二十毫秒，必须节省至少六毫秒。B 提前退出会少得 0.01 分，节省四毫秒。C 提前退出会少得 0.09 分，节省六毫秒。换算到每节省一毫秒，B 的损失更小，因此先调整 B。此时仍需十六毫秒，只能再调整 C。

  这个例子也说明贪心策略的局限。只让 C 提前退出本来就能满足时限，得分是 1.91。贪心策略按单位时间损失依次调整，最后得到 1.90。它优先保证接收数量，不保证总得分最高。
]

// 正文五
#let frontier-chart(final) = canvas(length:1pt,{
  import draw: *
  let p(t,j) = (t*22,j*80)
  let ab = (14,1.662276)
  let bc = (10,1.68734)
  let b = (6,0.862404)
  let keep = if final {((0,0),(4,0.824936),b,bc)} else {((0,0),b,ab)}
  let cut = if final {((10,0.78734),ab)} else {((8,0.799872),(10,0.78734))}
  for (t,j) in keep.slice(1) {
    rect(p(t,0),(323,j*80),fill:rgb("#fcf0e9"),stroke:none)
  }
  for j in (0.5,1,1.5) {
    line((0,j*80),(323,j*80),stroke:0.8pt+pale.darken(10%))
    content((-8,j*80),text(12pt,muted,str(j)),anchor:"east")
  }
  line((0,155),(0,0),(323,0),stroke:1.1pt+muted)
  content((0,169),text(13pt,ink)[累计净收益],anchor:"west")
  content((323,-31),text(13pt,muted)[累计用时（ms）],anchor:"east")
  for x in (0,4,6,8,10,14) {
    content((x*22,-12),text(13pt,muted,str(x)))
  }
  for (i,pt) in keep.enumerate(){
    let (x,y) = pt
    if i>0 {
      let (a,j) = keep.at(i - 1)
      line(p(a,j),p(x,j),p(x,y),stroke:(paint:sea,thickness:2pt,dash:"dashed"))
    }
    circle(p(x,y),radius:5.4,fill:sea,stroke:none)
  }
  for (t,j) in cut {
    let (x,y) = p(t,j)
    circle((x,y),radius:7.5,fill:white,stroke:1pt+rust)
    for d in (-4,4) {line((x - 4,y - d),(x+4,y+d),stroke:1.8pt+rust)}
  }
  let focus = if final {bc} else {b}
  circle(p(..focus),radius:10,stroke:1.6pt+sea)
  content((119,88),text(14pt,sea,weight:"bold")[B  0.862])
  if final {
    content((49,48),text(13pt,sea)[C  0.825])
    content((213,155),text(15pt,sea,weight:"bold")[B + C  1.687])
    content((315,112),text(14pt,rust)[A + B  1.662],anchor:"east")
    content((222,46),text(13pt,rust)[C 完整运行])
    line((141,76),(208,126),stroke:1.6pt+ink,mark:(end:">"))
    content((153,123),text(14pt,ink)[加入 C])
  } else {
    content((292,146),text(14pt,sea,weight:"bold")[A + B  1.662],anchor:"east")
    content((164,47),text(13pt,rust)[A  0.800])
    content((268,47),text(13pt,rust)[B 完整运行])
  }
})
#slide[
  #set text(15.5pt)
  #title[正价格下的 Pareto 剪枝]
  拒绝请求时，累计用时和净收益 $(T,J)$ 不变。若出口用时为 $t$、得分为 $r$，状态就更新为 $(T+t,J+r-lambda t)$。
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:32pt,[
    #text(18pt,weight:"bold",fill:ink)[处理完 A 和 B 后] #h(1fr) #text(14pt,sea)[● 保留]　#text(14pt,rust)[× 剪去]
    #v(6pt)
    #align(center,frontier-chart(false))
    #v(3pt)
    只接收 B 比只接收 A 少用 2 ms，净收益也更高。剪掉只接收 A 的分支，可少检查三种组合。
  ],[
    #text(18pt,weight:"bold",fill:ink)[加入 C 后] #h(1fr) #text(14pt,muted)[时限 14 ms]
    #v(6pt)
    #align(center,frontier-chart(true))
    #v(3pt)
    从 B 的状态加入 C，用时增加 4 ms，净收益增加 0.825。新组合比 A 和 B 更快，净收益也更高。
  ])
  #v(1fr)
  #key[最终选择]　拒绝 A，让 B 和 C 都提前退出。预测得分 1.90，扣除 10 ms 的时间成本后，净收益为 #key[1.687]。
]
#speaker-note[
  回到请求到达间隔波动大且负载高的情形。每个状态记录累计用时 T 和总净收益 J。初始状态是原点。拒绝请求时保留原点或原来的状态。选定出口后，把剩余用时和净收益分别加到两个坐标上。超过截止时间的点直接舍弃。

  从左图看，只接收 B 提前退出比只接收 A 提前退出少用两毫秒，净收益还高约 0.063 分。只要 A 分支能完成后面的任务，B 分支也能完成。因此可以剪掉只接收 A 的分支，省去与 C 的三种组合。A 和 B 一起执行的方案仍留在前沿上。

  看右图的箭头。从 B 的状态接收 C 并提前退出，累计用时从六毫秒增加到十毫秒，净收益从 0.862 增加到 1.687。A 和 B 的组合用时十四毫秒，净收益只有 1.662，因而被剪掉。沿最高收益点回溯，就得到拒绝 A、让 B 和 C 提前退出的选择。两种策略在本例中碰巧选了相同的出口。零价格下的 1.90 是预测得分，扣除十毫秒的成本后，净收益约为 1.687。下一部分用所有请求的实际预测得分评价各策略。
]
#section[实验结果分析][总体表现与突发负载下的收益]
#speaker-note[
  接下来用同一组请求轨迹比较五种策略。我们先看总体结果，再分析在突发负载下提前退出如何改变按时完成的请求数和预测准确率。
]

// 正文六
#slide[
  #set text(15.5pt)
  #show math.equation.where(block: true): set text(18pt)
  #title[五种调度策略的总体表现]
  #grid(columns:(1.15fr,1fr),gutter:28pt,align:horizon,[
    #text(18pt,weight:"bold",fill:sea)[有效准确率]

    实验对 21 条轨迹中的 65,113 个请求取平均。按时完成的请求按出口准确率与完整模型准确率之比计分，超时或被拒绝的请求记零分。
  ],[
    $ "有效准确率" = frac(sum_(i in T) r_i (x_i), N) $
    #align(center,sub[$T$ 为按时完成的请求集合，$N$ 为请求总数。])
  ])
  #v(1fr)
  #set text(17pt)
  #data(columns:(1.5fr,1fr,1fr,1fr,1fr),inset:(x:11pt,y:8pt),
    [调度策略],[有效准确率],[未按时完成],[拒绝率],[平均调度用时],
    [Pantheon 本地实现],[55.25%],[44.40%],[0.00%],[11.39 μs],
    [贪心准入],[70.45%],[29.38%],[29.38%],[17.67 μs],
    [零价格 Pareto],[69.37%],[30.51%],[30.27%],[41.43 μs],
    [固定价格 Pareto],[71.12%],key[28.24%],[28.24%],[11.84 μs],
    key[RA-Pareto],key[71.36%],[28.31%],[28.31%],[18.34 μs])
  #v(1fr)
  #set text(15.5pt)
  #grid(columns:(1fr,1fr),gutter:25pt,align:horizon,[
    #text(16.5pt,weight:"bold",fill:sea)[最终超时的请求占用的 GPU 时间比例]
    #v(5pt)
    #canvas(length:1pt,{
      import draw: *
      for (label,y,p,c) in (([Pantheon],0,25.34,muted),([RA-Pareto],-24,0.76,sea)){
        content((-10,y),label,anchor:"east")
        line((0,y - 8),(0,y+8),stroke:0.7pt+muted)
        rect((0,y - 7),(p*7,y+7),fill:c,stroke:none)
        content((218,y),text(c,weight:"bold")[#p%],anchor:"west")
      }
    })
  ],[
    与本地 Pantheon 相比，RA-Pareto 的有效准确率提高了 #key[16.11 个百分点]。仅采用贪心准入就能提高 15.19 个百分点，因为提前拒绝请求能减少 GPU 在超时预测上花费的时间。
  ])
]
#speaker-note[
  实验在交通、机器人和无人机三类应用的 21 条轨迹上回放了 65,113 个请求。仿真采用历史 GPU 性能数据估算推理时间，并计入实测的 CPU 调度时间。请求遭拒或超时都记零分，所以只提高按时预测的准确率未必会提高总分。采用贪心准入后，未按时完成的请求比例从 44.40% 降至 29.38%。这解释了总体提升中最大的一部分。与本地 Pantheon 相比，RA-Pareto 同时改变了准入和出口选择，因此图中的 GPU 时间变化反映了两种调整的共同作用。零价格 Pareto 只优化当前队列的得分，可能给后续请求留下更少时间，因此比贪心准入低 1.08 个百分点。差值均在四舍五入之前计算。
]

// 正文七
#slide[
  #set text(15.5pt)
  #show math.equation.where(block: true): set text(18pt)
  #title[不同到达模式下的有效准确率]
  在 9 条突发轨迹上，相比贪心准入，RA-Pareto 每百个请求多按时完成约 2.4 个，弥补了精度损失。
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:27pt,[
    #text(18pt,weight:"bold",fill:sea)[突发负载下的预测结果]
    #v(9pt)
    #set text(15pt)
    #data(columns:(1fr,auto,auto),inset:(x:7pt,y:10pt),
      [指标],[贪心准入],[RA-Pareto],
      [未按时完成的比例],[33.49%],key[31.08%],
      [按时预测的相对准确率],[99.63%],[99.15%],
      [有效准确率],[66.27%],key[68.33%])
  ],[
    #text(18pt,weight:"bold",fill:sea)[相对两种基线的有效准确率变化]
    #v(9pt)
    #set text(15pt)
    #text(sea)[相对贪心准入] #h(10pt) #text(ink)[相对固定价格] #h(1fr) #text(muted)[百分点]
    #v(5pt)
    #canvas(length:1pt,{
      import draw: *
      line((0,13),(0,-99),stroke:1pt+muted)
      for (i,(label,a,b)) in (([突发轨迹],"+2.06","−0.08"),([其余轨迹],"−0.04","+0.52"),([全部轨迹],"+0.92","+0.25")).enumerate(){
        let y = -39*i
        content((-62,y - 6),label,anchor:"east")
        for (s,j,c) in ((a,2,sea),(b,-15,ink)){
          let x = float(s.replace("−","-"))*85
          rect((0,y+j - 5),(x,y+j + 5),fill:c,stroke:none)
          content((x+if x>0 {5} else {-5},y+j),text(14pt,c,s),anchor:if x>0 {"west"}else{"east"})
        }
      }
    })
  ])
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:27pt,align:horizon,[
    #text(17pt,weight:"bold",fill:sea)[固定平均负载下的交通应用实验]

    在另一组实验中，平均负载保持在 90%。随着请求集中到达，RA-Pareto 相对贪心准入的优势逐渐缩小。高峰期即使提前退出，省下的时间也可能不足以再完成一个请求。
  ],[
    #align(center,canvas(length:1pt,{
      import draw: *
      let rows = csv("burst-sweep.csv",row-type:dictionary).filter(r=>r.scenario=="traffic")
      let pts = (1,2,3,5).map(m=>{
        let value(k) = float(rows.find(r=>float(r.level)==m and r.algorithm==k).effectivePct)
        ((m - 1)*64,(value("value_fast_fixed") - value("admission_greedy"))*12)
      })
      content((0,91),text(14pt,muted)[相对贪心准入的提升（百分点）],anchor:"west")
      line((-13,0),(328,0),stroke:0.8pt+muted)
      line(..pts,stroke:2pt+sea)
      for (x,y) in pts {
        circle((x,y),radius:4,fill:sea,stroke:none)
        content((x,y+15),text(14pt,sea,weight:"bold",str(calc.round(y/12,digits:2))))
        content((x,-15),text(14pt)[#int(x/64+1) 倍])
      }
      content((285,-15),text(14pt,muted)[突发倍率],anchor:"west")
    }))
  ])
]
#speaker-note[
  在突发负载下，RA-Pareto 在 95.58% 的调度决策中启用了定价。每一百个请求平均多出约 2.4 个按时返回的预测，足以弥补平均相对准确率的下降。固定价格策略在这组轨迹中得分最高。其余十二条轨迹没有触发定价，RA-Pareto 在不计调度开销时与贪心准入的结果完全一致。计入开销后，每次调度多用约四微秒，导致这组轨迹上的有效准确率比贪心准入低 0.04 个百分点。下图来自另一组实验。平均负载固定为 0.90，每个周期前 75 毫秒的到达率按倍率提高，随后降下来。倍率为一时，泊松过程的到达率恒定，请求间隔仍然随机。三类应用都在倍率为一时获得最大提升。请求过于集中时，提前退出节省的时间可能不足以再完成一个请求。
]
#divider[
  #align(center + horizon)[
    #text(43pt,fill:white,weight:"bold")[谢谢]
  ]
]
#speaker-note[
  谢谢。
]

// 附录 B 依据 replay-en.typ 的设备对照表、首帧明细和逐帧下界。
#slide[
  #set text(15.5pt)
  #title[公开数据与原论文的超时率差异]
  Han 等人在原论文图 9 中报告，机器人应用在 Jetson Xavier NX 上的超时率为 0.8%。我们用公开轨迹和历史耗时数据回放 Pantheon，计入 CPU 调度时间后得到的超时率为 #key[42.52%]。
  #v(1fr)
  #text(18pt,weight:"bold",fill:sea)[机器人首帧的时间预算]
  #h(1fr)#sub[各请求均选择最快出口，单位为毫秒]
  #align(center,canvas(length:1pt,{
    import draw: *
    let u = 18
    let x = 0
    for (label,d,c) in (([年龄分类],10.332,ink),([性别分类],6.624,sea),([人脸检测],14.061,ink),([表情分类],7.372,sea)){
      let w = d*u
      rect((x,0),(x+w,46),fill:c,stroke:none)
      content((x+w/2,31),text(15pt,white,label))
      content((x+w/2,13),text(15pt,white,weight:"bold",str(d)))
      x += w
    }
    let cut = 31.805*u
    rect((0,-10),(cut,-5),fill:mint,stroke:none)
    rect((cut,-10),(x,-5),fill:rust,stroke:none)
    line((cut,-15),(cut,56),stroke:(paint:rust,thickness:2pt,dash:"dashed"))
    content((cut,68),text(15pt,rust)[最晚截止时间 31.805])
    content((0,-26),[首次到达 0],anchor:"west")
    content((cut - 12,-26),text(15pt,muted)[最短总用时 38.389],anchor:"east")
    content(((cut+x)/2,-26),text(15pt,rust,weight:"bold")[超出 6.584])
  }))
  #v(1fr)
  #grid(columns:(1fr,1.06fr),gutter:25pt,align:horizon,[
    #text(18pt,weight:"bold",fill:sea)[从单帧推算超时率下界]

    即使 GPU 从第一个请求到达时就连续串行运行，首帧也至少有一个请求会超时。

    机器人轨迹的 900 个完整帧都存在这种冲突，因此 3,603 个请求中至少有 900 个会超时，超时率至少为 #key[24.98%]。
  ],[
    #set text(15pt)
    #data(columns:(1fr,auto,auto,auto),inset:(x:8pt,y:8pt),
      [应用],[原论文],[回放下界],[本地回放],
      [交通],[0.40%],[21.24%],[21.29%],
      key[机器人],[0.80%],key[24.98%],key[42.52%],
      [无人机],[1.10%],[33.33%],[53.80%])
    #v(3pt)
    #text(14pt,muted)[下界按历史耗时计算，假设调度和切换均不耗时。]
  ])
]
#speaker-note[
  原论文图 9 给出的是 Jetson Xavier NX 上的实测值。为排除合成负载的影响，我们只回放三条公开轨迹，并核对了全部 9,905 个请求的到达时间、截止时间、模型和所属数据流。用机器人首帧做一次最宽松的估算。即使四个请求同时到达，切换也不耗时，最短总用时依然超过最后一个截止时间。对每一帧都做同样的检查，就能给出历史耗时下任何串行调度器都无法突破的下界。更换准确率归一化的分母不会改变同一方案的超时次数。
]

// 附录 B 机器人轨迹的零开销回放取自 publishedGap.csv。时间戳为假设示例。
#slide[
  #set text(15.5pt)
  #title[执行耗时与完成时间的核查]
  按历史数据，机器人首帧的总用时至少要缩短 #key[17.15%] 才能满足最后一个截止时间。要解释实机与回放的差距，首先需要核对原论文实验所用的模型耗时。
  #v(1fr)
  #grid(columns:(0.97fr,1.03fr),gutter:32pt,[
    #text(18pt,weight:"bold",fill:sea)[改变执行耗时的回放实验]

    我们保持机器人请求的到达时间和时限不变，按相同比例缩短各计算块和预测头的耗时，回放时不计 CPU 调度开销。
    #v(6pt)
    #data(columns:(1fr,auto,auto),inset:(x:8pt,y:7pt),
      [执行耗时],[超时率],[有效准确率],
      [历史记录值],[42.44%],[57.06%],
      [缩短 10%],[24.98%],[74.38%],
      key[缩短 20%],key[0.00%],key[99.27%])
    #v(5pt)
    缩短 20% 后，首帧只需约 30.71 毫秒。原实验设备实际用了多长时间，仍需查验当时的运行记录。
  ],[
    #text(18pt,weight:"bold",fill:sea)[异步执行可能造成的计时偏差]

    在线程序在模型调用返回时记录主机时间。如果 GPU 此时还在计算，日志就可能把超时的预测计为按时完成。
    #v(7pt)
    #align(center,canvas(length:1pt,{
      import draw: *
      line((0,0),(324,0),stroke:2pt+muted)
      for (x,name,t,c) in ((45,[主机返回],[29 ms],sea),(162,[截止时间],[30 ms],ink),(279,[GPU 完成],[31 ms],rust)){
        circle((x,0),radius:5,fill:c,stroke:none)
        content((x,21),text(15pt,c,name))
        content((x,-21),text(15pt,c,weight:"bold",t))
      }
    }))
    #align(center,text(14pt,muted)[假设示例，时间从请求到达时算起])
    如果模型调用内部已等待 GPU 完成，就不会出现图中的偏差。验证时需对同一请求同时记录这两个时刻。
  ])
  #v(1fr)
  #let repo = "https://github.com/PantheonInfer/Pantheon/blob/1caa4321fe9f9902ffacb78978f11a32a7a62f64/"
  #band[在 Pantheon 的#link(repo + "online/src/runtime.cpp#L153-L155",key[在线程序])中，`forward` 返回后就调用 `NOW()`。#link(repo + "experiments/logs/scheduling/state_overall.py#L47-L106",key[统计脚本])用这个时间判断是否超时。]
]
#speaker-note[
  即使取消 CPU 调度开销，机器人轨迹的超时率也有 42.44%。将所有执行耗时缩短两成后，回放中没有请求超时。这说明实际部署的耗时值得核查。另一个疑点来自在线程序的计时方式。公开代码在 forward 返回后立即读取主机时间，但 forward 内部可能已经同步。要确认偏差，需对同一批请求同时记录主机返回和 GPU 完成时间，再按两种时间戳分别统计超时率。
]




