//# sourceMappingURL=shape.mjs.map
import { CustomType as $CustomType } from "./gleam.mjs";

export class Point extends $CustomType {
  constructor(x, y) {
    super();
    this.x = x;
    this.y = y;
  }
}
export const Point$Point = (x, y) => new Point(x, y);
export const Point$isPoint = (value) => value instanceof Point;
export const Point$Point$x = (value) => value.x;
export const Point$Point$0 = (value) => value.x;
export const Point$Point$y = (value) => value.y;
export const Point$Point$1 = (value) => value.y;

export class Line extends $CustomType {
  constructor(start, end) {
    super();
    this.start = start;
    this.end = end;
  }
}
export const Shape$Line = (start, end) => new Line(start, end);
export const Shape$isLine = (value) => value instanceof Line;
export const Shape$Line$start = (value) => value.start;
export const Shape$Line$0 = (value) => value.start;
export const Shape$Line$end = (value) => value.end;
export const Shape$Line$1 = (value) => value.end;

export class ColorLine extends $CustomType {
  constructor(start, end, color) {
    super();
    this.start = start;
    this.end = end;
    this.color = color;
  }
}
export const Shape$ColorLine = (start, end, color) =>
  new ColorLine(start, end, color);
export const Shape$isColorLine = (value) => value instanceof ColorLine;
export const Shape$ColorLine$start = (value) => value.start;
export const Shape$ColorLine$0 = (value) => value.start;
export const Shape$ColorLine$end = (value) => value.end;
export const Shape$ColorLine$1 = (value) => value.end;
export const Shape$ColorLine$color = (value) => value.color;
export const Shape$ColorLine$2 = (value) => value.color;

export class Circle extends $CustomType {
  constructor(center, radius, color) {
    super();
    this.center = center;
    this.radius = radius;
    this.color = color;
  }
}
export const Shape$Circle = (center, radius, color) =>
  new Circle(center, radius, color);
export const Shape$isCircle = (value) => value instanceof Circle;
export const Shape$Circle$center = (value) => value.center;
export const Shape$Circle$0 = (value) => value.center;
export const Shape$Circle$radius = (value) => value.radius;
export const Shape$Circle$1 = (value) => value.radius;
export const Shape$Circle$color = (value) => value.color;
export const Shape$Circle$2 = (value) => value.color;

export class SpinArc extends $CustomType {
  constructor(start, end, height, spin, color) {
    super();
    this.start = start;
    this.end = end;
    this.height = height;
    this.spin = spin;
    this.color = color;
  }
}
export const Shape$SpinArc = (start, end, height, spin, color) =>
  new SpinArc(start, end, height, spin, color);
export const Shape$isSpinArc = (value) => value instanceof SpinArc;
export const Shape$SpinArc$start = (value) => value.start;
export const Shape$SpinArc$0 = (value) => value.start;
export const Shape$SpinArc$end = (value) => value.end;
export const Shape$SpinArc$1 = (value) => value.end;
export const Shape$SpinArc$height = (value) => value.height;
export const Shape$SpinArc$2 = (value) => value.height;
export const Shape$SpinArc$spin = (value) => value.spin;
export const Shape$SpinArc$3 = (value) => value.spin;
export const Shape$SpinArc$color = (value) => value.color;
export const Shape$SpinArc$4 = (value) => value.color;

export class Path extends $CustomType {
  constructor(shape, start, end, thickness) {
    super();
    this.shape = shape;
    this.start = start;
    this.end = end;
    this.thickness = thickness;
  }
}
export const Path$Path = (shape, start, end, thickness) =>
  new Path(shape, start, end, thickness);
export const Path$isPath = (value) => value instanceof Path;
export const Path$Path$shape = (value) => value.shape;
export const Path$Path$0 = (value) => value.shape;
export const Path$Path$start = (value) => value.start;
export const Path$Path$1 = (value) => value.start;
export const Path$Path$end = (value) => value.end;
export const Path$Path$2 = (value) => value.end;
export const Path$Path$thickness = (value) => value.thickness;
export const Path$Path$3 = (value) => value.thickness;
