//// The library of saved drawings. A drawing is a name and the source of its draw
//// function.

import examples
import gleam/list
import gleam/result
import gleam/string

// ── localStorage (data_ffi.mjs) ──────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── Drawing library ──────────────────────────────────────────

/// All saved drawings (name, source) and the name of the one that's open.
pub type Library {
  Library(current: String, drawings: List(#(String, String)))
}

/// Everything is stored as one string under this localStorage key.
const key = "animator-library"

// Separators that never appear in typed code: ASCII record/unit separators.
const record_sep = "\u{1E}"

const field_sep = "\u{1F}"

/// Load the library from localStorage, or start with the examples.
pub fn load_library() -> Library {
  case storage_get(key) {
    Ok(text) -> result.unwrap(decode(text), default_library())
    Error(Nil) -> default_library()
  }
}

/// Save the library to localStorage.
pub fn save_library(library: Library) -> Nil {
  storage_set(key, encode(library))
}

/// The source of the drawing that's currently open.
pub fn current_source(library: Library) -> String {
  list.key_find(library.drawings, library.current) |> result.unwrap("")
}

/// Replace the source of the drawing that's currently open.
pub fn set_source(library: Library, source: String) -> Library {
  Library(
    ..library,
    drawings: list.key_set(library.drawings, library.current, source),
  )
}

/// Open a drawing; add it with the given source if it doesn't exist yet.
pub fn add_drawing(library: Library, name: String, source: String) -> Library {
  case list.key_find(library.drawings, name) {
    Ok(_) -> Library(..library, current: name)
    Error(Nil) ->
      Library(
        current: name,
        drawings: list.append(library.drawings, [#(name, source)]),
      )
  }
}

fn default_library() -> Library {
  case examples.all {
    [#(first, _), ..] -> Library(current: first, drawings: examples.all)
    [] -> Library(current: "", drawings: [])
  }
}

// Format: current <RS> name <US> source <RS> name <US> source ...
fn encode(library: Library) -> String {
  [
    library.current,
    ..list.map(library.drawings, fn(d) { d.0 <> field_sep <> d.1 })
  ]
  |> string.join(record_sep)
}

fn decode(text: String) -> Result(Library, Nil) {
  case string.split(text, record_sep) {
    [current, ..entries] -> {
      let drawings =
        list.filter_map(entries, fn(e) { string.split_once(e, field_sep) })
      case drawings, list.key_find(drawings, current) {
        [], _ -> Error(Nil)
        _, Ok(_) -> Ok(Library(current: current, drawings: drawings))
        [#(first, _), ..], Error(Nil) ->
          Ok(Library(current: first, drawings: drawings))
      }
    }
    [] -> Error(Nil)
  }
}