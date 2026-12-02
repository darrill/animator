//// Drawing a program: call its draw function on the shape slider's value and
//// convert the list it returns into the Paths the animator renders.
////
//// The user's integers become the Float fields the geometry needs.

import errors.{type EvalError, BadDrawing, PathLimit}
import evaluator.{type GlobalFrame, type Value, VData, VInt, VList}
import gleam/int
import gleam/list
import gleam/result
import limits
import shape.{
  type Path, type Point, type Shape, Circle, ColorLine, Line, Path, Point,
  SpinArc,
}
/// Call the program's draw function on shape_slider, returning its list of
/// paths or the evaluation error, so the app can show failures.
pub fn try_draw(
  shape_slider: Int,
  global: GlobalFrame,
) -> Result(List(Path), EvalError) {
  case evaluator.run("draw", [VInt(shape_slider)], global) {
    Ok(VList(items)) ->
      // The step allowance bounds what evaluation can build, but the
      // renderer redraws every path each frame, so a finished drawing is
      // also capped.
      case list.length(items) > limits.path_limit {
        True -> Error(PathLimit)
        False -> list.try_map(items, to_path)
      }
    Ok(_) -> Error(BadDrawing("return value of draw is not a list"))
    Error(err) -> Error(err)
  }
}

fn to_path(v: Value) -> Result(Path, EvalError) {
  case v {
    VData("Path", [shape, VInt(start), VInt(end), VInt(thickness)]) -> {
      use s <- result.try(to_shape(shape))
      Ok(Path(
        s,
        int.to_float(start),
        int.to_float(end),
        int.to_float(thickness),
      ))
    }
    _ -> Error(BadDrawing("some element is not a well-formed path"))
  }
}

fn to_shape(v: Value) -> Result(Shape, EvalError) {
  case v {
    VData("Line", [start, end]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      Ok(Line(a, b))
    }
    // ── Extension: colored lines, circles, and ball-flight arcs ──
    VData("ColorLine", [start, end, color]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      use c <- result.try(to_color(color))
      Ok(ColorLine(a, b, c))
    }
    VData("Circle", [center, radius, color]) -> {
      use p <- result.try(to_point(center))
      use r <- result.try(to_num(radius, "a Circle's radius"))
      use c <- result.try(to_color(color))
      Ok(Circle(p, r, c))
    }
    // An Arc is a SpinArc with no spin.
    VData("Arc", [start, end, height, color]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      use h <- result.try(to_num(height, "an Arc's height"))
      use c <- result.try(to_color(color))
      Ok(SpinArc(a, b, h, 0.0, c))
    }
    VData("SpinArc", [start, end, height, spin, color]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      use h <- result.try(to_num(height, "a SpinArc's height"))
      use s <- result.try(to_num(spin, "a SpinArc's spin"))
      use c <- result.try(to_color(color))
      Ok(SpinArc(a, b, h, s, c))
    }
    _ -> Error(BadDrawing("a Path's shape must be a recognized shape"))
  }
}

/// Rgb(r, g, b) with each channel 0–255, as a CSS color string.
fn to_color(v: Value) -> Result(String, EvalError) {
  case v {
    VData("Rgb", [VInt(r), VInt(g), VInt(b)]) ->
      Ok(
        "rgb("
        <> int.to_string(int.clamp(r, 0, 255))
        <> ", "
        <> int.to_string(int.clamp(g, 0, 255))
        <> ", "
        <> int.to_string(int.clamp(b, 0, 255))
        <> ")",
      )
    _ -> Error(BadDrawing("expected a color such as Rgb(255, 140, 0)"))
  }
}

/// An Int from user code as a Float, with a clear error if it isn't one.
fn to_num(v: Value, what: String) -> Result(Float, EvalError) {
  case v {
    VInt(n) -> Ok(int.to_float(n))
    _ -> Error(BadDrawing(what <> " must be an Int"))
  }
}

fn to_point(v: Value) -> Result(Point, EvalError) {
  case v {
    VData("Point", [VInt(x), VInt(y)]) ->
      Ok(Point(int.to_float(x), int.to_float(y)))
    _ -> Error(BadDrawing("expected a Point"))
  }
}
