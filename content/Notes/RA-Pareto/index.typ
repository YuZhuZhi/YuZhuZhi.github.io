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
// 讲稿 这项工作研究多个神经网络共享一块边缘 GPU 时的调度问题。一次推理多占用几毫秒，就可能使排队的请求错过截止时间。我们从 Pantheon 在过载时的行为出发，讨论调度器可以怎样安排这些请求。
#divider[
  #set text(fill:white)
  #v(1fr)
  #text(41pt,weight:"bold")[边缘 GPU 上的多模型实时推理调度]
  #v(14pt)
  #text(24pt,fill:mint)[RA-Pareto：基于负载风险的请求准入与提前退出策略]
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

// 正文一
// 讲稿 Pantheon 在每次请求到达时先尝试完整运行所有模型，并按截止时间检查队列。如果有请求来不及完成，调度器就让其中一个模型提前退出。图中的三个请求都已经选了最快的出口。先执行 A 后只剩两毫秒，无法完成 B 或 C。拒绝 A 就能让 B 和 C 都按时完成。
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

// 讲稿 我们把拒绝请求加入可选操作。调度器既要考虑各请求能否按时完成，也要比较各个出口的预测准确率。考虑到新的请求可能随时到达，我们进一步给 GPU 时间定价。
#section[风险感知调度方法][请求准入、出口选择与 GPU 时间定价]

// 正文二
// 讲稿 这是一个演示算法的假设例子。三个请求同时到达，截止时间都是第十四毫秒，同期限按 A、B、C 的顺序处理。假设到达间隔波动和负载都已超过阈值，采用论文的固定单价，每毫秒扣 0.021266 分。单价来自同一模型不同出口之间增加的相对得分与额外耗时之比，取所有模型中这类比值的最大值。每项请求都有拒绝、提前退出、完整运行三种选择。拒绝得零分。完整运行均需十毫秒，得一分，扣除时间成本后约为 0.787 分。三个提前出口的净收益都比这个值高，因此分别选择时都会提前退出。但是三个请求合计需要十八毫秒，超过共同的时限，调度器必须进入联合搜索。
#slide[
  #set text(15.5pt)
  #title[请求准入与模型出口的联合选择]
  #grid(columns:(1fr,1.12fr),gutter:20pt,align:horizon,[
    #band[#align(center)[#text(19pt,weight:"bold")[净收益 $=$ 预测得分 $-$ #text(sea)[$lambda times$ GPU 用时]]]]
  ],[
    只有到达间隔的波动和 GPU 负载都超过阈值时，调度器才会给 GPU 时间定价。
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
    完整运行各需 10 ms，净收益约为 0.787。三个请求都提前退出仍需 18 ms，因此进入联合搜索。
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

// 正文三
// 讲稿 两张图使用同一组坐标。原点表示暂时拒绝所有请求。图中除标明完整运行的点外，各请求都提前退出。左图中，单独接收 B 比单独接收 A 少用两毫秒，净收益也更高。因此只接收 A 的分支可以剪掉，不必再检查它和 C 的三种组合。只完整运行 B 的方案也被剪掉。右图只从左图三个保留点出发。原点可以新增单独接收 C 的方案。只接收 B 的分支加入 C 后，累计用时从六毫秒增至十毫秒，净收益从 0.862 提高到 1.687。左图的 A 和 B 组合已经用完十四毫秒，只能拒绝 C。现在 B 和 C 组合比它快四毫秒，净收益也更高，因此 A 和 B 的组合被剪掉。队列中已没有其他请求，调度器选取净收益最高的点，回溯得到拒绝 A、让 B 和 C 提前退出的方案。
// 各阶段只从上一轮保留的状态扩展。坐标取未舍入的净收益。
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
  #title[用 Pareto 剪枝缩小搜索范围]
  若另一方案用时更短且净收益不低，或用时相同但净收益更高，就可以剪掉当前分支。
  #v(1fr)
  #grid(columns:(1fr,1fr),gutter:32pt,[
    #text(18pt,weight:"bold",fill:ink)[处理完 A 和 B 后] #h(1fr) #text(14pt,sea)[● 保留]　#text(14pt,rust)[× 剪去]
    #v(6pt)
    #align(center,frontier-chart(false))
    #v(3pt)
    只接收 B 比只接收 A 少用 2 ms，净收益也更高。剪掉 A 单独执行的分支后，可少检查三种组合。
  ],[
    #text(18pt,weight:"bold",fill:ink)[加入 C 后] #h(1fr) #text(14pt,muted)[时限 14 ms]
    #v(6pt)
    #align(center,frontier-chart(true))
    #v(3pt)
    接收 B 和 C 比接收 A 和 B 少用 4 ms，净收益从 1.662 升至 #key[1.687]。因此可以剪掉 A 和 B 的组合。
  ])
  #v(1fr)
  #key[最终选择]　拒绝 A，让 B 和 C 都提前退出。两项共用 10 ms，在时限内取得最高净收益。
]
// 讲稿 接下来用同一组请求轨迹比较五种策略。我们先看总体结果，再分析在突发负载下提前退出如何改变按时完成的请求数和预测准确率。
#section[实验结果分析][总体表现与突发负载下的收益]

// 正文四
// 讲稿 实验在交通、机器人和无人机三类应用的 21 条轨迹上回放了 65,113 个请求。仿真采用历史 GPU 性能数据估算推理时间，并计入实测的 CPU 调度时间。请求遭拒或超时都记零分，所以只提高按时预测的准确率未必会提高总分。采用贪心准入后，未按时完成的请求比例从 44.40% 降至 29.38%。这解释了总体提升中最大的一部分。与本地 Pantheon 相比，RA-Pareto 同时改变了准入和出口选择，因此图中的 GPU 时间变化反映了两种调整的共同作用。零价格 Pareto 只优化当前队列的得分，可能给后续请求留下更少时间，因此比贪心准入低 1.08 个百分点。差值均在四舍五入之前计算。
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

// 正文五
// 讲稿 在突发负载下，RA-Pareto 在 95.58% 的调度决策中启用了定价。每一百个请求平均多出约 2.4 个按时返回的预测，足以弥补平均相对准确率的下降。固定价格策略在这组轨迹中得分最高。其余十二条轨迹没有触发定价，RA-Pareto 在不计调度开销时与贪心准入的结果完全一致。计入开销后，每次调度多用约四微秒，导致这组轨迹上的有效准确率比贪心准入低 0.04 个百分点。下图来自另一组实验。平均负载固定为 0.90，每个周期前 75 毫秒的到达率按倍率提高，随后降下来。倍率为一时，泊松过程的到达率恒定，请求间隔仍然随机。三类应用都在倍率为一时获得最大提升。请求过于集中时，提前退出节省的时间可能不足以再完成一个请求。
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
// 讲稿 谢谢。
#divider[
  #align(center + horizon)[
    #text(43pt,fill:white,weight:"bold")[谢谢]
  ]
]

// 附录 B 依据 replay-en.typ 的设备对照表、首帧明细和逐帧下界。
// 讲稿 原论文图 9 给出的是 Jetson Xavier NX 上的实测值。为排除合成负载的影响，我们只回放三条公开轨迹，并核对了全部 9,905 个请求的到达时间、截止时间、模型和所属数据流。用机器人首帧做一次最宽松的估算。即使四个请求同时到达，切换也不耗时，最短总用时依然超过最后一个截止时间。对每一帧都做同样的检查，就能给出历史耗时下任何串行调度器都无法突破的下界。更换准确率归一化的分母不会改变同一方案的超时次数。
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

// 附录 B 机器人轨迹的零开销回放取自 publishedGap.csv。时间戳为假设示例。
// 讲稿 即使取消 CPU 调度开销，机器人轨迹的超时率也有 42.44%。将所有执行耗时缩短两成后，回放中没有请求超时。这说明实际部署的耗时值得核查。另一个疑点来自在线程序的计时方式。公开代码在 forward 返回后立即读取主机时间，但 forward 内部可能已经同步。要确认偏差，需对同一批请求同时记录主机返回和 GPU 完成时间，再按两种时间戳分别统计超时率。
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























