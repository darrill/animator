//// Convert each shape into a list of points called a RenderPath.
import gleam/int
import gleam/list
import shape.{type Path, type Point, Circle, ColorLine, Line, Point, SpinArc}
/// One path as canvas.mjs setDrawing consumes it (field by field): the
/// polyline, stroke colour/width, and the start and end times (in tenths of a second)
/// between which the reveal runs — so the renderer's clock needs no shape
/// knowledge.
pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

// ── The canvas (canvas.mjs) ───────────────────────────────────────────────────

/// Replace the drawing being animated in the page's
/// `<canvas id="animation-canvas">` element. If that element doesn't appear within
/// about 10 seconds, this logs an error to the browser console. This keeps the
/// current time, so a drawing that replaces a finished one appears complete. To
/// animate it from the start, also call reset_clock.
@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

/// Set the animation's speed, as a multiple of its normal speed: 1.0 is normal and
/// is where it starts, 0.0 pauses, and a negative rate plays it backward.
/// Time stops at the start of the drawing and when its last path finishes, so
/// playing a finished drawing again takes a call to reset_clock.
@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

/// Jump the animation back to its start, where the canvas is empty.
@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

pub fn render_path(path: Path, color: String) -> RenderPath {
  let points = case path.shape {
    Line(a, b) -> [a, b]
    ColorLine(a, b, _) -> [a, b]
    Circle(center, radius, _) -> circle_points(center, radius)
    SpinArc(a, b, height, spin, _) -> arc_points(a, b, height, spin)
  }
  // Plain lines use the app's default color; the new shapes carry their own.
  let color = case path.shape {
    Line(_, _) -> color
    ColorLine(_, _, c) | Circle(_, _, c) | SpinArc(_, _, _, _, c) -> c
  }
  RenderPath(points, path.thickness, color, path.start, path.end)
}

// ── Circles ──────────────────────────────────────────────────

/// A circle is drawn as a polyline with this many segments.
const circle_segments = 64

// cos and sin of 360° / 64. Gleam's standard library has no trig functions,
// so each next point is found by rotating the previous one by this angle.
const cos_step = 0.9951847266721969

const sin_step = 0.0980171403295606

fn circle_points(center: Point, radius: Float) -> List(Point) {
  circle_loop(center, radius, 0.0, circle_segments, [])
}

fn circle_loop(
  center: Point,
  dx: Float,
  dy: Float,
  remaining: Int,
  acc: List(Point),
) -> List(Point) {
  let p = Point(center.x +. dx, center.y +. dy)
  case remaining {
    0 -> list.reverse([p, ..acc])
    _ ->
      circle_loop(
        center,
        dx *. cos_step -. dy *. sin_step,
        dx *. sin_step +. dy *. cos_step,
        remaining - 1,
        [p, ..acc],
      )
  }
}

// ── Ball flight arcs ─────────────────────────────────────────

const arc_segments = 40

/// A quadratic Bezier curve from a to b. Its control point sits above the
/// midpoint (y points down on the canvas, so "above" subtracts) at twice the
/// height, which makes the curve peak `height` above the line. Spin slides
/// the control point along the direction of travel: forward for topspin (late
/// peak, steep dive), backward for backspin (early peak, floating finish).
fn arc_points(a: Point, b: Point, height: Float, spin: Float) -> List(Point) {
  let direction = case b.x >=. a.x {
    True -> 1.0
    False -> -1.0
  }
  let control =
    Point(
      { a.x +. b.x } /. 2.0 +. spin *. direction,
      { a.y +. b.y } /. 2.0 -. 2.0 *. height,
    )
  arc_loop(a, control, b, 0, [])
}

fn arc_loop(
  a: Point,
  c: Point,
  b: Point,
  i: Int,
  acc: List(Point),
) -> List(Point) {
  let t = int.to_float(i) /. int.to_float(arc_segments)
  let u = 1.0 -. t
  let p =
    Point(
      u *. u *. a.x +. 2.0 *. u *. t *. c.x +. t *. t *. b.x,
      u *. u *. a.y +. 2.0 *. u *. t *. c.y +. t *. t *. b.y,
    )
  case i == arc_segments {
    True -> list.reverse([p, ..acc])
    False -> arc_loop(a, c, b, i + 1, [p, ..acc])
  }
}
