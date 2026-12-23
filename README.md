<div align="center">

# 🪿 squawk

**When something is wrong, geese make noise.**

Readable error reports for programs written in [Goose](https://aardappel.github.io/goose/),<br>
in the same format the Goose compiler uses for its own errors.

![Goose](https://img.shields.io/badge/made%20for-Goose-orange)
![License](https://img.shields.io/badge/license-Apache--2.0-blue)
![Status](https://img.shields.io/badge/status-early%20development-yellow)

</div>

---

> **Status: early development.** v0.2 works and is used by [tabfmt](https://github.com/qeekuu/tabfmt), but the API may still change before v1.0.

## Why

Goose programs tend to build error messages by hand, each in its own way, and the position of the error often gets lost inside a string such as `"at byte 5"`. squawk keeps the position as data and prints it in a form Goose users already know.

## Example

A guitar tab checker finds a line of the wrong length:

```goose
import squawk from "qeekuu/squawk@v0.2.1";
import os;

fn main() {
    let text = "[Verse]\ne|---0----|\nB|---1----|\nG|---0----|\nD|--2---|\n";
    var diags = squawk::Diagnostics { .. };

    diags.error("length 9, expected 10", [
        squawk::at_line(5, "this line"),
        squawk::at_line(2, "block starts here", false),
    ]);

    diags.emit([squawk::Source { name: "song.txt", text: text }]);
    exit(diags.exit_code());
}
```

It prints this to stderr and exits with code 1:

```
song.txt:5: error: length 9, expected 10
D|--2---|
^~~~~~~~~ this line
  song.txt:2: block starts here
```

## Install

Add one line to the main file of your program:

```goose
import squawk from "qeekuu/squawk@v0.2.1";
```

The compiler fetches the package with git the first time you run or build the program.

## API

### Collecting diagnostics

Create a collector with `var diags = squawk::Diagnostics { .. };`, then:

| Call | What it does |
|---|---|
| `diags.error(message, labels)` | Adds an error. `labels` may be left out. |
| `diags.warning(message, labels)` | Adds a warning, which does not affect the exit code. |
| `diags.emit([source])` | Prints everything collected to stderr, in order. |
| `diags.exit_code()` | Returns 1 if there were errors, otherwise 0. |

For a help line, pass a whole `Diagnostic`:

```goose
diags.error(squawk::Diagnostic {
    message: "length 9, expected 10",
    help:    "make every line of the block the same length",
    labels:  [squawk::at_line(5, "this line")],
});
```

A `Source` is the name and the text of the file the labels point into. For now, squawk reports on one file at a time.

### Pointing at a place

| Call | Points at |
|---|---|
| `at_line(line)` | a whole line, counted from 1 |
| `at_lines(first, last)` | several lines; the first one is shown |
| `at_bytes(start, len)` | a range of bytes, counted from 0 |
| `at_slice(text, part)` | a slice of `text`, such as one from `each_split`; `text` must be the array itself, not a slice of it |

Each takes two more arguments: a note to print next to the place, and `primary`. The first primary label is shown with its line of source. The others, and those with `primary` set to `false`, are listed below it with their file and line.

### Stopping at once

`squawk::fatal(message)` prints `error: message` to stderr and exits with code 2, for problems such as a file that cannot be read. Pass another exit code as the second argument.

### Colors

Diagnostics can be in color on a terminal: errors in red, warnings in pink, and the underline with its note in green. To turn this on, import one more module and call `detect_terminal` at the start of `main`:

```goose
import squawk from "qeekuu/squawk@v0.2.1";
import squawk.term.tty;

fn main() {
    squawk::detect_terminal();
    // ...
}
```

Output to a file or a pipe stays plain. As with the compiler, a non-empty `NO_COLOR` turns color off, and a `CLICOLOR_FORCE` other than 0 turns it on wherever the output goes, even without this module.

The module calls `isatty` from the C library and has been tested on Linux only. Without the import, squawk calls no C code of its own.

## Design

- **Compiler format.** Each message follows the layout `goose` itself uses, and JSON output will use the schema of `goose check --diagnostics json`, so tools that read one can read the other.
- **Positions as data.** A label points at a range of bytes or at whole lines, and squawk works out the line and column.
- **Errors and warnings are collected**, then printed to stderr together, with an exit code to match.
- **Safe output.** Control characters from the input are escaped before they reach the terminal.
- **No dependencies.** squawk uses only the standard library, and everything works under `goose run`. Only the optional terminal detection calls the C library.

squawk does not define an error type or propagate errors. Goose already has `return ... from` and the `exception` module for that.

## Roadmap

- [x] **v0.1**: positions, text output, collecting errors and warnings
- [x] **v0.2**: colors

Later, when a program needs them:

- JSON output
- adapters for errors from other libraries, such as the standard `csv` module
- graphical output with several labels per line

The first user is [tabfmt](https://github.com/qeekuu/tabfmt), a guitar tab tool.

## Compiler version

Goose changes quickly, so squawk is developed against one release, named in [`GOOSE_REVISION`](GOOSE_REVISION).

## Not to be confused with

[squawk](https://github.com/sbdchd/squawk), a linter for PostgreSQL migrations. The two projects are unrelated.

## License

[Apache-2.0](LICENSE), the same as Goose.
