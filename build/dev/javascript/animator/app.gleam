//// Animator -- an application for program-generated drawings.

import builtins
import data
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = "https://darrill.github.io/animator/"

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = "https://drive.google.com/file/d/1TRWFRIqdH10kNSq8GfMfmbHE6qQFgxce/view"

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const default_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

// ── Model ────────────────────────────────────────────────────

pub type Model {
  Model(
    // The code in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    output: String,
    // The value passed to draw(shape_slider).
    shape_slider: Int,
    // Animation speed: 1.0 is normal, 0.0 pauses, negative plays backward.
    speed: Float,
    // Every saved drawing, and which one is open.
    library: data.Library,
  )
}

pub type Msg {
  SetCode(String)
  SetShapeSlider(String)
  SetSpeed(String)
  SelectDrawing(String)
  NewDrawing(String)

  // Layout controls
  ToggleCode
}

// ── Init ─────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  // Restore the library (or the examples) and open the last drawing.
  let library = data.load_library()
  let source = data.current_source(library)
  #(
    Model(
      source: "",
      code_open: True,
      output: "",
      shape_slider: 10,
      speed: 1.0,
      library: library,
    ),
    effect.batch([
      editor.mount(source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(source)) }),
    ]),
  )
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      // Convert Error(EvalError) to Error(String) with a useful error message.
      |> result.map_error(errors.error_message)
  }
}

// ── Update ───────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    // Each keystroke: save the code into the library, then evaluate it.
    SetCode(text) -> {
      let library = data.set_source(model.library, text)
      let #(model, eff) =
        evaluate(Model(..model, source: text, library: library))
      #(model, effect.batch([save(library), eff]))
    }

    // Moving the shape slider re-runs draw with the new value.
    SetShapeSlider(s) ->
      case int.parse(s) {
        Ok(n) -> evaluate(Model(..model, shape_slider: n))
        Error(Nil) -> #(model, effect.none())
      }

    // Moving the speed slider changes how fast the animation plays.
    SetSpeed(s) ->
      case parse_number(s) {
        Ok(rate) -> #(
          Model(..model, speed: rate),
          effect.from(fn(_dispatch) { render.set_speed(rate) }),
        )
        Error(Nil) -> #(model, effect.none())
      }

    // The last option in the menu asks for a name for a new drawing.
    SelectDrawing("__new__") -> #(
      model,
      effect.from(fn(dispatch) {
        dispatch(NewDrawing(data.prompt_drawing_name()))
      }),
    )
    SelectDrawing(name) ->
      open_drawing(
        Model(..model, library: data.Library(..model.library, current: name)),
      )

    // An empty name means the user cancelled.
    NewDrawing("") -> #(model, effect.none())
    NewDrawing(name) ->
      open_drawing(
        Model(
          ..model,
          library: data.add_drawing(model.library, name, default_code),
        ),
      )
  }
}

/// Evaluate the current code with the current slider value.
/// On an error, show the message and draw nothing.
fn evaluate(model: Model) -> #(Model, Effect(Msg)) {
  case run_source(model.shape_slider, model.source) {
    Ok(paths) -> #(Model(..model, output: ""), draw(paths))
    Error(msg) -> #(
      Model(..model, output: msg),
      effect.from(fn(_dispatch) { render.set_drawing([]) }),
    )
  }
}

/// Show the library's current drawing in the editor and evaluate it.
fn open_drawing(model: Model) -> #(Model, Effect(Msg)) {
  let source = data.current_source(model.library)
  let #(model, eff) = evaluate(Model(..model, source: source))
  #(
    model,
    effect.batch([save(model.library), editor.mount(source, SetCode), eff]),
  )
}

/// An effect that saves the library to localStorage.
fn save(library: data.Library) -> Effect(Msg) {
  effect.from(fn(_dispatch) { data.save_library(library) })
}

/// An effect that converts the paths to RenderPaths and hands them to the canvas.
fn draw(paths: List(Path)) -> Effect(Msg) {
  effect.from(fn(_dispatch) {
    paths
    |> list.map(render.render_path(_, "white"))
    |> render.set_drawing
  })
}

/// Slider values arrive as strings like "1" or "0.5"; float.parse rejects "1",
/// so fall back to parsing an Int.
fn parse_number(s: String) -> Result(Float, Nil) {
  case float.parse(s) {
    Ok(f) -> Ok(f)
    Error(Nil) -> int.parse(s) |> result.map(int.to_float)
  }
}

// ── View ─────────────────────────────────────────────────────
//
// Two side-by-side panes: the code editor on the left and its rendered output on
// the right. The code column can be hidden to expand the right pane.

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  // The code column still exists even when hidden (CSS collapses it) so the
  // mounted CodeMirror editor keeps its state across show/hide.
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    html.div([attr.class("controls")], [
      view_drawing_select(model),
      view_sliders(model),
    ]),
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    html.pre([attr.class("output")], [html.text(model.output)]),
  ])
}

fn view_drawing_select(model: Model) -> Element(Msg) {
  let options =
    list.map(model.library.drawings, fn(d) {
      html.option(
        [attr.value(d.0), attr.selected(d.0 == model.library.current)],
        d.0,
      )
    })
  html.select(
    [
      attr.attribute("data-test-id", "drawing-select"),
      event.on_change(SelectDrawing),
    ],
    list.append(options, [
      html.option([attr.value("__new__")], "New drawing…"),
    ]),
  )
}

fn view_sliders(model: Model) -> Element(Msg) {
  html.div([attr.class("sliders")], [
    html.label([], [
      html.text("shape_slider: " <> int.to_string(model.shape_slider)),
      html.input([
        attr.type_("range"),
        attr.min("0"),
        attr.max("100"),
        attr.step("1"),
        attr.value(int.to_string(model.shape_slider)),
        attr.attribute("data-test-id", "shape-slider"),
        event.on_input(SetShapeSlider),
      ]),
    ]),
    html.label([], [
      html.text("speed: " <> float.to_string(model.speed)),
      html.input([
        attr.type_("range"),
        attr.min("-3"),
        attr.max("3"),
        attr.step("0.1"),
        attr.value(float.to_string(model.speed)),
        attr.attribute("data-test-id", "speed-slider"),
        event.on_input(SetSpeed),
      ]),
    ]),
  ])
}

// The button that brings the code column back, overlaid on the top-left of the
// right pane. Nothing is rendered while the column is already showing (its own
// header holds the button that hides it).
fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("❯")],
      )
  }
}

// ── Main ─────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}