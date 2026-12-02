//# sourceMappingURL=render.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import {
  setDrawing as set_drawing,
  setSpeed as set_speed,
  resetClock as reset_clock,
} from "./canvas.mjs";
import {
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  divideFloat,
} from "./gleam.mjs";
import * as $shape from "./shape.mjs";
import { Circle, ColorLine, Line, Point, SpinArc } from "./shape.mjs";

export { reset_clock, set_drawing, set_speed };

export class RenderPath extends $CustomType {
  constructor(points, thickness, color, start, end) {
    super();
    this.points = points;
    this.thickness = thickness;
    this.color = color;
    this.start = start;
    this.end = end;
  }
}
export const RenderPath$RenderPath = (points, thickness, color, start, end) =>
  new RenderPath(points, thickness, color, start, end);
export const RenderPath$isRenderPath = (value) => value instanceof RenderPath;
export const RenderPath$RenderPath$points = (value) => value.points;
export const RenderPath$RenderPath$0 = (value) => value.points;
export const RenderPath$RenderPath$thickness = (value) => value.thickness;
export const RenderPath$RenderPath$1 = (value) => value.thickness;
export const RenderPath$RenderPath$color = (value) => value.color;
export const RenderPath$RenderPath$2 = (value) => value.color;
export const RenderPath$RenderPath$start = (value) => value.start;
export const RenderPath$RenderPath$3 = (value) => value.start;
export const RenderPath$RenderPath$end = (value) => value.end;
export const RenderPath$RenderPath$4 = (value) => value.end;

const arc_segments = 40;

/**
 * A circle is drawn as a polyline with this many segments.
 * 
 * @ignore
 */
const circle_segments = 64;

const cos_step = 0.9951847266721969;

const sin_step = 0.0980171403295606;

function arc_loop(loop$a, loop$c, loop$b, loop$i, loop$acc) {
  while (true) {
    let a = loop$a;
    let c = loop$c;
    let b = loop$b;
    let i = loop$i;
    let acc = loop$acc;
    let t = divideFloat($int.to_float(i), $int.to_float(arc_segments));
    let u = 1.0 - t;
    let p = new Point(
      (((u * u) * a.x) + (((2.0 * u) * t) * c.x)) + ((t * t) * b.x),
      (((u * u) * a.y) + (((2.0 * u) * t) * c.y)) + ((t * t) * b.y),
    );
    let $ = i === arc_segments;
    if ($) {
      return $list.reverse(listPrepend(p, acc));
    } else {
      loop$a = a;
      loop$c = c;
      loop$b = b;
      loop$i = i + 1;
      loop$acc = listPrepend(p, acc);
    }
  }
}

/**
 * A quadratic Bezier curve from a to b. Its control point sits above the
 * midpoint (y points down on the canvas, so "above" subtracts) at twice the
 * height, which makes the curve peak `height` above the line. Spin slides
 * the control point along the direction of travel: forward for topspin (late
 * peak, steep dive), backward for backspin (early peak, floating finish).
 * 
 * @ignore
 */
function arc_points(a, b, height, spin) {
  let _block;
  let $ = b.x >= a.x;
  if ($) {
    _block = 1.0;
  } else {
    _block = -1.0;
  }
  let direction = _block;
  let control = new Point(
    ((a.x + b.x) / 2.0) + (spin * direction),
    ((a.y + b.y) / 2.0) - (2.0 * height),
  );
  return arc_loop(a, control, b, 0, $List$Empty$const);
}

function circle_loop(loop$center, loop$dx, loop$dy, loop$remaining, loop$acc) {
  while (true) {
    let center = loop$center;
    let dx = loop$dx;
    let dy = loop$dy;
    let remaining = loop$remaining;
    let acc = loop$acc;
    let p = new Point(center.x + dx, center.y + dy);
    if (remaining === 0) {
      return $list.reverse(listPrepend(p, acc));
    } else {
      loop$center = center;
      loop$dx = (dx * cos_step) - (dy * sin_step);
      loop$dy = (dx * sin_step) + (dy * cos_step);
      loop$remaining = remaining - 1;
      loop$acc = listPrepend(p, acc);
    }
  }
}

function circle_points(center, radius) {
  return circle_loop(center, radius, 0.0, circle_segments, $List$Empty$const);
}

export function render_path(path, color) {
  let _block;
  let $ = path.shape;
  if ($ instanceof Line) {
    let a = $.start;
    let b = $.end;
    _block = listPrepend(a, listPrepend(b, $List$Empty$const));
  } else if ($ instanceof ColorLine) {
    let a = $.start;
    let b = $.end;
    _block = listPrepend(a, listPrepend(b, $List$Empty$const));
  } else if ($ instanceof Circle) {
    let center = $.center;
    let radius = $.radius;
    _block = circle_points(center, radius);
  } else {
    let a = $.start;
    let b = $.end;
    let height = $.height;
    let spin = $.spin;
    _block = arc_points(a, b, height, spin);
  }
  let points = _block;
  let _block$1;
  let $1 = path.shape;
  if ($1 instanceof Line) {
    _block$1 = color;
  } else if ($1 instanceof ColorLine) {
    let c = $1.color;
    _block$1 = c;
  } else if ($1 instanceof Circle) {
    let c = $1.color;
    _block$1 = c;
  } else {
    let c = $1.color;
    _block$1 = c;
  }
  let color$1 = _block$1;
  return new RenderPath(points, path.thickness, color$1, path.start, path.end);
}
