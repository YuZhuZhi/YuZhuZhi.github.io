#import "../index.typ": template, butterfly-template, tufted
#show: butterfly-template.with(
  title: "文章列表",
  tag-index: "/Docs/",
  description: "一些科普文章、一些教程、一些笔记",
)

#set footnote(numbering: "*")

// #tufted.full-width[
//   #image("../imgs/albion-2.png")
//   _--霜天夜雨落花残，墨色浮生总孑然。寒尽春生始流转，万千思缕剪不断。\
//   她笑语盈盈：且莫叹。回首我处，为君灯火阑珊。--_
// ]

#html.elem(
  "div",
  attrs: (class: "docs-tabs"),
)[
  #html.elem("input", attrs: (class: "docs-tab-input", type: "radio", name: "docs-tab", id: "docs-tab-quantum", checked: "checked"))
  #html.elem("input", attrs: (class: "docs-tab-input", type: "radio", name: "docs-tab", id: "docs-tab-math"))
  #html.elem("input", attrs: (class: "docs-tab-input", type: "radio", name: "docs-tab", id: "docs-tab-physics"))
  #html.elem("input", attrs: (class: "docs-tab-input", type: "radio", name: "docs-tab", id: "docs-tab-computer"))
  #html.elem("input", attrs: (class: "docs-tab-input", type: "radio", name: "docs-tab", id: "docs-tab-essay"))

  #html.elem(
    "div",
    attrs: (class: "docs-tab-buttons", role: "tablist", aria-label: "文章分类"),
  )[
    #html.elem("label", attrs: (class: "docs-tab-button", "for": "docs-tab-quantum", role: "tab"))[量子计算]
    #html.elem("label", attrs: (class: "docs-tab-button", "for": "docs-tab-math", role: "tab"))[数学]
    #html.elem("label", attrs: (class: "docs-tab-button", "for": "docs-tab-physics", role: "tab"))[物理]
    #html.elem("label", attrs: (class: "docs-tab-button", "for": "docs-tab-computer", role: "tab"))[计算机]
    #html.elem("label", attrs: (class: "docs-tab-button", "for": "docs-tab-essay", role: "tab"))[杂文]
  ]

  #html.elem("section", attrs: (class: "docs-tab-panel docs-tab-panel-quantum"))[
    = 量子算法

    + #link("量子计算/前置知识/")[前置知识]
    + #link("量子计算/量子态与量子门/")[量子态与量子门]
    + #link("量子计算/布洛赫球/")[布洛赫球]
    + #link("量子计算/超密编码与量子隐形传态/")[超密编码与量子隐形传态]
    + #link("量子计算/Deutsch-Jozsa算法与Simon算法/")[Deutsch-Jozsa算法与Simon算法]
    + #link("量子计算/量子傅里叶变换与相位估计/")[量子傅里叶变换与相位估计]
    + #link("量子计算/振幅放大与振幅估计/")[振幅放大与振幅估计]
    + #link("量子计算/QAOA量子近似优化算法/")[QAOA量子近似优化算法]
    + #link("量子计算/BB84协议/")[BB84协议]

    #html.hr()
  
    = 量子纠错
  ]

  #html.elem("section", attrs: (class: "docs-tab-panel docs-tab-panel-math"))[
    = *高等数学*

    #html.hr()

    = *线性代数*

    #html.hr()

    = *概率论与数理统计* #footnote[盛骤, 谢式千, 潘承毅. 概率论与数理统计[M]. 5版. 北京: 高等教育出版社, 2019.]
      + #link("数学/概率论/概率论(一)——一维随机变量的分布、期望与方差/")[一维随机变量的分布、期望与方差]
      + #link("数学/概率论/概率论(二)——二维随机变量/")[二维随机变量]
      + #link("数学/概率论/概率论(三)——大数定律与中心极限定理/")[大数定律与中心极限定理]
      + #link("数学/概率论/概率论(四)——抽样分布/")[抽样分布]
      + #link("数学/概率论/概率论(五)——参数估计/")[参数估计]
      + #link("数学/概率论/概率论(六)——假设检验/")[假设检验]

    #html.hr()

    = *信号与系统* #footnote[Oppenheim A V, Willsky A S, Nawab S H. 信号与系统[M]. 2版. 刘树棠, 译. 北京: 电子工业出版社, 2013.]
      + #link("数学/信号系统/简单信号与系统的性质/")[简单信号与系统的性质]
      + #link("数学/信号系统/单位冲激函数与卷积/")[单位冲激函数与卷积]
      + #link("数学/信号系统/连续时间傅里叶/")[连续时间傅里叶]
      + #link("数学/信号系统/离散时间傅里叶/")[离散时间傅里叶]
      + #link("数学/信号系统/拉普拉斯变换/")[拉普拉斯变换]
      + #link("数学/信号系统/Z变换/")[Z变换]
      + #link("数学/信号系统/积分变换与微分方程/")[积分变换与微分方程]
      + #link("数学/信号系统/滤波，采样与调制/")[滤波，采样与调制]

    #html.hr()

    = *离散数学* #footnote[周晓聪, 乔海燕. 离散数学基础[M]. 北京: 清华大学出版社, 2021.]
      + #link("数学/离散数学/命题，逻辑公式与推理论证/")[命题，逻辑公式与推理论证]
      + #link("数学/离散数学/一阶逻辑/")[一阶逻辑]
      + #link("数学/离散数学/集合与计数/")[集合与计数]
      + #link("数学/离散数学/关系/")[关系]
      + #link("数学/离散数学/函数/")[函数]
      + #link("数学/离散数学/排列组合与数列递推/")[排列组合与数列递推]
      + #link("数学/离散数学/代数系统/")[代数系统]
      + #link("数学/离散数学/图和树/")[图和树]

    #html.hr()

    = *代数结构* 
      + #link("数学/代数结构/群/")[群]
      + #link("数学/代数结构/环/")[环]

    #html.hr()

    = *泛函分析* #footnote[刘炳初. 泛函分析[M]. 3版. 北京: 科学出版社, 2015.]
      + #link("数学/泛函分析/距离空间/")[距离空间]
      + #link("数学/泛函分析/拓扑空间/")[拓扑空间]
      + #link("数学/泛函分析/赋范线性空间/")[赋范线性空间]
  ]

  #html.elem("section", attrs: (class: "docs-tab-panel docs-tab-panel-physics"))[
    = 力学
      + #link("物理/理论力学(1)——拉格朗日方程与最速降线/")[理论力学(1)——拉格朗日方程与最速降线]
      + #link("物理/理论力学(2)——引力与开普勒定律/")[理论力学(2)——引力与开普勒定律]
      + #link("物理/理论力学(3)——拉格朗日方程的推导与悬链线/")[理论力学(3)——拉格朗日方程的推导与悬链线]
      + #link("物理/竖直平面内的圆周运动(轻绳)/")[竖直平面内的圆周运动（轻绳）]
      + #link("物理/简谐运动及振动的动力学解/")[简谐运动及振动的动力学解]

    #html.hr()

    = 电磁学
      + #link("物理/电场/")[电场]
      + #link("物理/磁场/")[磁场]
      + #link("物理/电磁场/")[电磁场]
      + #link("物理/电磁感应中几种模型的定量分析/")[电磁感应中几种模型的定量分析]
      + #link("物理/磁场中带电粒子运动轨迹的动力学解/")[磁场中带电粒子运动轨迹的动力学解]
  ]

  #html.elem("section", attrs: (class: "docs-tab-panel docs-tab-panel-computer"))[
    = *数据结构与算法（Rust 演示）*
      + #link("计算机/数据结构与算法/顺序表与链表，栈与队列/")[顺序表与链表，栈与队列]
      + #link("计算机/数据结构与算法/哈希表/")[哈希表]
      + #link("计算机/数据结构与算法/树与堆/")[树与堆]
      + #link("计算机/数据结构与算法/排序算法/")[排序算法]
      + #link("计算机/数据结构与算法/查找算法/")[查找算法]
      + #link("计算机/数据结构与算法/图与并查集/")[图与并查集]
      + #link("计算机/数据结构与算法/字符串算法/")[字符串算法]
      + #link("计算机/数据结构与算法/高精度数与大数乘法/")[高精度数与大数乘法]

    #html.hr()

    = *数字图像处理* #footnote[Gonzalez R C, Woods R E. 数字图像处理[M]. 3版. 阮秋琦, 阮宇智, 译. 北京: 电子工业出版社, 2020.]
      + #link("计算机/数字图像处理/数字图像基础/")[数字图像基础]
      + #link("计算机/数字图像处理/灰度变换/")[灰度变换]
      + #link("计算机/数字图像处理/空间滤波/")[空间滤波]
      + #link("计算机/数字图像处理/傅里叶变换/")[傅里叶变换]
      + #link("计算机/数字图像处理/频域滤波/")[频域滤波]
      + #link("计算机/数字图像处理/图像复原/")[图像复原]
      + #link("计算机/数字图像处理/彩色图像/")[彩色图像]
      + #link("计算机/数字图像处理/形态学图像处理/")[形态学图像处理]
      + #link("计算机/数字图像处理/图像分割/")[图像分割]
      + #link("计算机/数字图像处理/特征提取与图像拼接/")[特征提取与图像拼接]

    #html.hr()

    = *计算机图形学 · 光线追踪（Rust 实现的路径追踪）*
      + #link("计算机/计算机图形学/光线追踪（一）——射线与摄像机/")[射线与摄像机]
      + #link("计算机/计算机图形学/光线追踪（二）——球体、材质与景深/")[球体、材质与景深]
      + #link("计算机/计算机图形学/光线追踪（三）——BVH加速结构/")[BVH 加速结构]
      + #link("计算机/计算机图形学/光线追踪（四）——运动模糊与纹理映射/")[运动模糊与纹理映射]
      + #link("计算机/计算机图形学/光线追踪（五）——四边形与光源/")[四边形与光源]

    // = *计算机组成原理 · MIPS*
    //   + #link("计算机/计算机组成原理·MIPS/单周期 MIPS CPU/")[单周期 MIPS CPU]
    //   + #link("计算机/计算机组成原理·MIPS/多周期 MIPS CPU/")[多周期 MIPS CPU]
  ]

  #html.elem("section", attrs: (class: "docs-tab-panel docs-tab-panel-essay"))[
    = 诗语词云
      - #link("杂文/临江仙乱心听江潮/")[临江仙 · 乱心听江潮]
      - #link("杂文/咏树/")[咏树]
      - #link("杂文/水调歌头忆往昔/")[水调歌头 · 忆往昔]
  ]

]

#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()
#html.br()

#tufted.full-width[
  #image("../imgs/albion-5.jpg") \
  _--霜天夜雨落花残，墨色浮生总孑然。寒尽春来始流转，万千思缕剪不断。\
  她笑语盈盈：且莫叹。回首我处，为君灯火阑珊。--_
]
