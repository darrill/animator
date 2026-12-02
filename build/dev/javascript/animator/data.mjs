//# sourceMappingURL=data.mjs.map
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  storageGet as storage_get,
  storageSet as storage_set,
  promptDrawingName as prompt_drawing_name,
} from "./data_ffi.mjs";
import * as $examples from "./examples.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
} from "./gleam.mjs";

export { prompt_drawing_name, storage_get, storage_set };

export class Library extends $CustomType {
  constructor(current, drawings) {
    super();
    this.current = current;
    this.drawings = drawings;
  }
}
export const Library$Library = (current, drawings) =>
  new Library(current, drawings);
export const Library$isLibrary = (value) => value instanceof Library;
export const Library$Library$current = (value) => value.current;
export const Library$Library$0 = (value) => value.current;
export const Library$Library$drawings = (value) => value.drawings;
export const Library$Library$1 = (value) => value.drawings;

const field_sep = "\u{1F}";

const record_sep = "\u{1E}";

/**
 * Everything is stored as one string under this localStorage key.
 * 
 * @ignore
 */
const key = "animator-library";

function default_library() {
  let $ = $examples.all;
  if ($ instanceof $Empty) {
    return new Library("", $List$Empty$const);
  } else {
    let first = $.head[0];
    return new Library(first, $examples.all);
  }
}

function decode(text) {
  let $ = $string.split(text, record_sep);
  if ($ instanceof $Empty) {
    return new Error(undefined);
  } else {
    let current = $.head;
    let entries = $.tail;
    let drawings = $list.filter_map(
      entries,
      (e) => { return $string.split_once(e, field_sep); },
    );
    let $1 = $list.key_find(drawings, current);
    if (drawings instanceof $Empty) {
      return new Error(undefined);
    } else if ($1 instanceof Ok) {
      return new Ok(new Library(current, drawings));
    } else {
      let first = drawings.head[0];
      return new Ok(new Library(first, drawings));
    }
  }
}

/**
 * Load the library from localStorage, or start with the examples.
 */
export function load_library() {
  let $ = storage_get(key);
  if ($ instanceof Ok) {
    let text = $[0];
    return $result.unwrap(decode(text), default_library());
  } else {
    return default_library();
  }
}

function encode(library) {
  let _pipe = listPrepend(
    library.current,
    $list.map(library.drawings, (d) => { return (d[0] + field_sep) + d[1]; }),
  );
  return $string.join(_pipe, record_sep);
}

/**
 * Save the library to localStorage.
 */
export function save_library(library) {
  return storage_set(key, encode(library));
}

/**
 * The source of the drawing that's currently open.
 */
export function current_source(library) {
  let _pipe = $list.key_find(library.drawings, library.current);
  return $result.unwrap(_pipe, "");
}

/**
 * Replace the source of the drawing that's currently open.
 */
export function set_source(library, source) {
  return new Library(
    library.current,
    $list.key_set(library.drawings, library.current, source),
  );
}

/**
 * Open a drawing; add it with the given source if it doesn't exist yet.
 */
export function add_drawing(library, name, source) {
  let $ = $list.key_find(library.drawings, name);
  if ($ instanceof Ok) {
    return new Library(name, library.drawings);
  } else {
    return new Library(
      name,
      $list.append(
        library.drawings,
        listPrepend([name, source], $List$Empty$const),
      ),
    );
  }
}
