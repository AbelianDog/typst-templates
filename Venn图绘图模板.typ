// 绘制2或3个集合的Venn图

#let venn(
  ..names,
  radius: 44,
  colors: (rgb("#4dabf7"), rgb("#ff8787"), rgb("#69db7c")),
  notes: (:),
  note-size: 9pt,
  label-size: 11pt,
) = {
  let ns = names.pos()
  let k = ns.len()
  assert(k == 2 or k == 3, message: "venn 只支持 2 或 3 个集合")
  let r = radius

  // 圆心与各区域形心（单位：r）
  let cs = if k == 2 {
    ((-0.55, 0.0), (0.55, 0.0))
  } else {
    ((0.0, -0.55), (-0.476, 0.275), (0.476, 0.275))
  }
  let anchors = if k == 2 {
    ("a": (-0.829, 0.0), "ab": (0.0, 0.0), "b": (0.829, 0.0))
  } else {
    ("a": (0.0, -1.045), "b": (-0.905, 0.522), "c": (0.905, 0.522),
     "ab": (-0.598, -0.345), "ac": (0.598, -0.345), "bc": (0.0, 0.69),
     "abc": (0.0, 0.0))
  }

  let ext = 2.05
  let half = ext * r + 18
  align(center, block(breakable: false, width: half * 2pt, height: half * 2pt, {
    // 三个/两个圆：半透明填充，交叠处自动混色
    for (i, c) in cs.enumerate() {
      place(center + horizon,
        dx: c.at(0) * r * 1pt, dy: c.at(1) * r * 1pt,
        circle(radius: r * 1pt,
          fill: colors.at(i).transparentize(80%),
          stroke: 0.9pt + colors.at(i).darken(25%)))
    }
    // 集合名：放在圆的外侧
    for (i, c) in cs.enumerate() {
      let len = calc.sqrt(c.at(0) * c.at(0) + c.at(1) * c.at(1))
      let d = (len + 1.35) * r
      place(center + horizon,
        dx: c.at(0) / len * d * 1pt, dy: c.at(1) / len * d * 1pt,
        text(size: label-size, weight: "bold")[#ns.at(i)])
    }
    // 区域注记
    for (key, pt) in anchors {
      if key in notes {
        place(center + horizon,
          dx: pt.at(0) * r * 1pt, dy: pt.at(1) * r * 1pt,
          text(size: note-size)[#notes.at(key)])
      }
    }
  }))
}

//#import "Venn图.typ": venn

// 两个集合
//#venn("A", "B")

// 两集合 + 区域注记
// #venn("A", "B", notes: (
//   "a": [仅 $A$],
//   "b": [仅 $B$],
//   "ab": [$A inter B$],
// ))

// 三个集合,7 个区域都能注记
// #venn("A", "B", "C", notes: (
//   "a": [$A$], "b": [$B$], "c": [$C$],
//   "ab": [$A inter B$], "ac": [$A inter C$], "bc": [$B inter C$],
//   "abc": [$A inter B inter C$],
// ))