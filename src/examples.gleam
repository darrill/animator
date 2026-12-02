//// The drawings that a browser with no saved library starts with: each one's
//// name and source.

pub const all = [
  #(
    "fan",
    "fn draw(shape_slider: Int) -> List(Path) {
  fan(30, Point(-200, -200))
}

fn fan(n: Int, start: Point) -> List(Path) {
  case n > 0 {
    True -> [Path(Line(start, Point(n * 10, 200)), 0, 30, 3), ..fan(n - 1, start)]
    False -> []
  }
}
",
  ),
  #(
    "square_spiral",
    "fn draw(shape_slider: Int) -> List(Path) {
  let turns = 20 + shape_slider / 4
  spiral(Point(0, 0), Point(1, 0), 0, turns)
}

fn spiral(p: Point, d: Point, i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let len = { i / 2 + 1 } * 24
      let q = Point(p.x + d.x * len, p.y + d.y * len)
      [
        Path(Line(p, q), i * 3, i * 3 + 3, 3),
        ..spiral(q, Point(0 - d.y, d.x), i + 1, n)
      ]
    }
  }
}
",
  ),
  #(
    "string_art",
    "fn draw(shape_slider: Int) -> List(Path) {
  let n = 8 + shape_slider / 10
  list.flatten([
    quadrant(1, 1, n, 0),
    quadrant(-1, 1, n, n + 1),
    quadrant(-1, -1, n, { n + 1 } * 2),
    quadrant(1, -1, n, { n + 1 } * 3),
  ])
}

fn quadrant(sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  strings(0, sx, sy, n, base)
}

fn strings(i: Int, sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  case i > n {
    True -> []
    False -> {
      let a = Point(sx * 420 * i / n, 0)
      let b = Point(0, sy * 420 * { n - i } / n)
      let t = { base + i } * 2
      [Path(Line(a, b), t, t + 8, 2), ..strings(i + 1, sx, sy, n, base)]
    }
  }
}
",
  ),
  #(
    "tree",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 4 + shape_slider / 20
  branch(Point(0, 420), Point(0, -220), 0, depth)
}

fn branch(p: Point, d: Point, level: Int, depth: Int) -> List(Path) {
  case level == depth {
    True -> []
    False -> {
      let q = Point(p.x + d.x, p.y + d.y)
      let left = Point({ d.x - d.y } / 2, { d.y + d.x } / 2)
      let right = Point({ d.x + d.y } / 2, { d.y - d.x } / 2)
      [
        Path(Line(p, q), level * 4, level * 4 + 4, depth - level),
        ..list.append(
          branch(q, left, level + 1, depth),
          branch(q, right, level + 1, depth),
        )
      ]
    }
  }
}
",
  ),
  #(
    "rally",
    "fn draw(shape_slider: Int) -> List(Path) {
  let shots = 2 + shape_slider / 10
  list.append(table(), rally(0, shots, Point(0 - 440, 60)))
}

fn table() -> List(Path) {
  let blue = Rgb(30, 90, 200)
  let gray = Rgb(90, 90, 90)
  [
    Path(ColorLine(Point(0 - 400, 150), Point(400, 150), blue), 0, 0, 12),
    Path(ColorLine(Point(0 - 360, 150), Point(0 - 360, 380), gray), 0, 0, 8),
    Path(ColorLine(Point(360, 150), Point(360, 380), gray), 0, 0, 8),
    Path(ColorLine(Point(0, 150), Point(0, 80), Rgb(40, 40, 40)), 0, 0, 4),
  ]
}

fn rally(i: Int, n: Int, p: Point) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let k = i - { i / 4 } * 4
      let side = case p.x > 0 {
        True -> 0 - 1
        False -> 1
      }
      let q = Point(side * { 100 + k * 80 }, 150)
      let t = i * 10
      [
        Path(SpinArc(p, q, 110 + k * 30, k * 50 - 70, Rgb(255, 140, 0)), t, t + 8, 5),
        Path(Circle(q, 10, Rgb(220, 30, 30)), t + 8, t + 9, 3),
        ..rally(i + 1, n, q)
      ]
    }
  }
}
",
  ),
]