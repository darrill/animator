//// The drawing Path types produced by the evaluator and rendered by the
//// animator.
////
//// The canvas maps a 1000-wide box centred on the origin onto its full size, and
//// x, y, and thickness are all in those units.

/// A point in world coordinates.
pub type Point {
  Point(x: Float, y: Float)
}

pub type Shape {
  Line(start: Point, end: Point)
  // A line in a CSS color such as "rgb(255, 0, 0)".
  ColorLine(start: Point, end: Point, color: String)
  // A circle around center.
  Circle(center: Point, radius: Float, color: String)
  // A ball's flight: a curve rising `height` above the line from start to end.
  // Positive spin (topspin) peaks late and dives; negative (backspin) floats.
  SpinArc(start: Point, end: Point, height: Float, spin: Float, color: String)
}

pub type Path {
  // start and end are the times (in tenths of a second) between which the path is
  // drawn: the reveal runs linearly from nothing at start to the complete shape at
  // end. A path with end <= start appears complete the moment it starts.
  Path(shape: Shape, start: Float, end: Float, thickness: Float)
}
