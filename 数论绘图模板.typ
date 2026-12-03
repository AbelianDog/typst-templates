#let gcd2(a, b) = if b == 0 { a } else { gcd2(b, calc.rem(a, b)) }
#let units-of(n) = range(1, n).filter(i => gcd2(i, n) == 1)
#let order-of(n, g) = {
  let cur = 1
  for k in range(1, n + 1) {
    cur = calc.rem(cur * g, n)
    if cur == 1 { return k }
  }
  n
}
#let primitive(n) = {
  let m = units-of(n).len()
  let g = units-of(n).find(x => order-of(n, x) == m)
  if g == none { 1 } else { g }
}

#let _geom(n, radius) = {
  let r = if radius == auto {
    (if n <= 3 { 1.4 } else if n <= 6 { 1.8 } else { 1.2 + n * 0.12 }) * 1cm / 1pt
  } else if type(radius) in (int, float) { radius * 1cm / 1pt } else { radius / 1pt }
  let fs = if n <= 10 { 11pt } else if n <= 20 { 9pt } else { 7pt }
  let nr = fs / 1pt * 0.85
  let size = 2 * (r + nr + 3)
  (r: r, fs: fs, nr: nr, size: size, c: (x: size / 2, y: size / 2),
    pos: i => {
      let a = 90deg - i * 360deg / n
      (x: r * calc.cos(a), y: -r * calc.sin(a))
    })
}

#let _node(p, body, r, fill, stroke, size, color: black) = {
  place(center + horizon, dx: p.x * 1pt, dy: p.y * 1pt, circle(radius: r * 1pt, fill: fill, stroke: stroke))
  place(center + horizon, dx: p.x * 1pt, dy: p.y * 1pt, text(size: size, fill: color)[#body])
}

#let _arrow(g, a, b, color: black, width: 0.8pt, trim: 0) = {
  let dx = b.x - a.x
  let dy = b.y - a.y
  let l = calc.sqrt(dx * dx + dy * dy)
  let ex = dx / l
  let ey = dy / l
  let s = (x: a.x + ex * trim, y: a.y + ey * trim)
  let e = (x: b.x - ex * trim, y: b.y - ey * trim)
  let bx = e.x - ex * 4.2
  let by = e.y - ey * 4.2
  place(dx: 0pt, dy: 0pt, line(
    start: ((g.c.x + s.x) * 1pt, (g.c.y + s.y) * 1pt),
    end: ((g.c.x + bx) * 1pt, (g.c.y + by) * 1pt),
    stroke: width + color,
  ))
  place(dx: 0pt, dy: 0pt, polygon(
    ((g.c.x + e.x) * 1pt, (g.c.y + e.y) * 1pt),
    ((g.c.x + bx - ey * 1.8) * 1pt, (g.c.y + by + ex * 1.8) * 1pt),
    ((g.c.x + bx + ey * 1.8) * 1pt, (g.c.y + by - ex * 1.8) * 1pt),
    fill: color,
  ))
}

#let _frame(g, body) = align(center, block(breakable: false, width: g.size * 1pt, height: g.size * 1pt, body))


#let mod-circle(n, radius: auto) = {
  let g = _geom(n, radius)
  _frame(g, {
    place(center + horizon, circle(radius: g.r * 1pt, stroke: 0.8pt + rgb("#cccccc")))
    for i in range(n) { _arrow(g, (g.pos)(i), (g.pos)(calc.rem(i + 1, n)), trim: g.nr + 1) }
    for i in range(n) { _node((g.pos)(i), [$#str(i)$], g.nr, white, 0.6pt + gray, g.fs) }
  })
}

// 方案 A：缩系高亮 + 从 1 出发不断乘 g 的幂轨道
#let mod-cycle(n, g: auto, radius: auto) = {
  let g = if g == auto { primitive(n) } else { g }
  let us = units-of(n)
  let orb = ()
  let cur = 1
  for _ in range(us.len()) { orb.push(cur); cur = calc.rem(cur * g, n) }
  let geom = _geom(n, radius)
  _frame(geom, {
    place(center + horizon, circle(radius: geom.r * 1pt, stroke: 0.8pt + rgb("#cccccc")))
    for k in range(orb.len()) {
      _arrow(geom, (geom.pos)(orb.at(k)), (geom.pos)(orb.at(calc.rem(k + 1, orb.len()))),
        color: rgb("#1f6feb"), width: 1.1pt, trim: geom.nr + 1)
    }
    for i in range(n) {
      let u = us.contains(i)
      _node((geom.pos)(i), [$#str(i)$], geom.nr,
        if u { rgb("#d0ebff") } else { white },
        if u { 0.7pt + rgb("#1f6feb") } else { 0.5pt + rgb("#dee2e6") },
        geom.fs, color: if u { black } else { rgb("#adb5bd") })
    }
  })
}