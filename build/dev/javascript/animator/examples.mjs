//# sourceMappingURL=examples.mjs.map
import { List$Empty$const as $List$Empty$const, prepend as listPrepend } from "./gleam.mjs";

export const all = /* @__PURE__ */ listPrepend(
  [
    "fan",
    "fn draw(shape_slider: Int) -> List(Path) {\n  fan(30, Point(-200, -200))\n}\n\nfn fan(n: Int, start: Point) -> List(Path) {\n  case n > 0 {\n    True -> [Path(Line(start, Point(n * 10, 200)), 0, 30, 3), ..fan(n - 1, start)]\n    False -> []\n  }\n}\n",
  ],
  listPrepend(
    [
      "square_spiral",
      "fn draw(shape_slider: Int) -> List(Path) {\n  let turns = 20 + shape_slider / 4\n  spiral(Point(0, 0), Point(1, 0), 0, turns)\n}\n\nfn spiral(p: Point, d: Point, i: Int, n: Int) -> List(Path) {\n  case i == n {\n    True -> []\n    False -> {\n      let len = { i / 2 + 1 } * 24\n      let q = Point(p.x + d.x * len, p.y + d.y * len)\n      [\n        Path(Line(p, q), i * 3, i * 3 + 3, 3),\n        ..spiral(q, Point(0 - d.y, d.x), i + 1, n)\n      ]\n    }\n  }\n}\n",
    ],
    listPrepend(
      [
        "string_art",
        "fn draw(shape_slider: Int) -> List(Path) {\n  let n = 8 + shape_slider / 10\n  list.flatten([\n    quadrant(1, 1, n, 0),\n    quadrant(-1, 1, n, n + 1),\n    quadrant(-1, -1, n, { n + 1 } * 2),\n    quadrant(1, -1, n, { n + 1 } * 3),\n  ])\n}\n\nfn quadrant(sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {\n  strings(0, sx, sy, n, base)\n}\n\nfn strings(i: Int, sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {\n  case i > n {\n    True -> []\n    False -> {\n      let a = Point(sx * 420 * i / n, 0)\n      let b = Point(0, sy * 420 * { n - i } / n)\n      let t = { base + i } * 2\n      [Path(Line(a, b), t, t + 8, 2), ..strings(i + 1, sx, sy, n, base)]\n    }\n  }\n}\n",
      ],
      listPrepend(
        [
          "tree",
          "fn draw(shape_slider: Int) -> List(Path) {\n  let depth = 4 + shape_slider / 20\n  branch(Point(0, 420), Point(0, -220), 0, depth)\n}\n\nfn branch(p: Point, d: Point, level: Int, depth: Int) -> List(Path) {\n  case level == depth {\n    True -> []\n    False -> {\n      let q = Point(p.x + d.x, p.y + d.y)\n      let left = Point({ d.x - d.y } / 2, { d.y + d.x } / 2)\n      let right = Point({ d.x + d.y } / 2, { d.y - d.x } / 2)\n      [\n        Path(Line(p, q), level * 4, level * 4 + 4, depth - level),\n        ..list.append(\n          branch(q, left, level + 1, depth),\n          branch(q, right, level + 1, depth),\n        )\n      ]\n    }\n  }\n}\n",
        ],
        listPrepend(
          [
            "rally",
            "fn draw(shape_slider: Int) -> List(Path) {\n  let shots = 2 + shape_slider / 10\n  list.append(table(), rally(0, shots, Point(0 - 440, 60)))\n}\n\nfn table() -> List(Path) {\n  let blue = Rgb(30, 90, 200)\n  let gray = Rgb(90, 90, 90)\n  [\n    Path(ColorLine(Point(0 - 400, 150), Point(400, 150), blue), 0, 0, 12),\n    Path(ColorLine(Point(0 - 360, 150), Point(0 - 360, 380), gray), 0, 0, 8),\n    Path(ColorLine(Point(360, 150), Point(360, 380), gray), 0, 0, 8),\n    Path(ColorLine(Point(0, 150), Point(0, 80), Rgb(40, 40, 40)), 0, 0, 4),\n  ]\n}\n\nfn rally(i: Int, n: Int, p: Point) -> List(Path) {\n  case i == n {\n    True -> []\n    False -> {\n      let k = i - { i / 4 } * 4\n      let side = case p.x > 0 {\n        True -> 0 - 1\n        False -> 1\n      }\n      let q = Point(side * { 100 + k * 80 }, 150)\n      let t = i * 10\n      [\n        Path(SpinArc(p, q, 110 + k * 30, k * 50 - 70, Rgb(255, 140, 0)), t, t + 8, 5),\n        Path(Circle(q, 10, Rgb(220, 30, 30)), t + 8, t + 9, 3),\n        ..rally(i + 1, n, q)\n      ]\n    }\n  }\n}\n",
          ],
          $List$Empty$const,
        ),
      ),
    ),
  ),
);
