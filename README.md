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

> **Status: early development.** There is no usable code here yet. The output and API below show the design and may change before v0.1.

## Why

Goose programs tend to build error messages by hand, each in its own way, and the position of the error often gets lost inside a string such as `"at byte 5"`. squawk keeps the position as data and prints it in a form Goose users already know.

## What it will look like

A guitar tab checker reports a line of the wrong length:

```
song.txt:5: error: tab line has length 9, expected 10
    D|--2---|
    ^~~~~~~~~ this line
song.txt:2: note: block starts here
    e|---0---|
```

The code behind it:

```goose
var diags = squawk::Diagnostics { .. };

diags.error(squawk::Diagnostic {
    message: str("tab line has length ", line.len, ", expected ", expected),
    labels: [
        squawk::at_line(5, "this line"),
        squawk::at_line(2, "block starts here", false),
    ],
});

diags.emit([squawk::Source { name: path, text: text }]);
exit(diags.exit_code());
```

## Design

- **Compiler format.** Text output follows `goose` itself, and JSON output will use the schema of `goose check --diagnostics json`, so tools that read one can read the other.
- **Positions as data.** A label points at a byte range, a line and column range, or whole lines.
- **Errors and warnings are collected**, then printed to stderr together, with an exit code to match.
- **Safe output.** Control characters from the input are escaped before they reach the terminal.
- **No dependencies.** The core uses only the standard library and no FFI, so it works under `goose run`.

squawk does not define an error type or propagate errors. Goose already has `return ... from` and the `exception` module for that.

## Roadmap

- [ ] **v0.1**: positions, text output, collecting errors and warnings
- [ ] **v0.2**: JSON output, colors
- [ ] **v0.3**: adapters for errors from other libraries, such as the standard `csv` module
- [ ] **v0.4**: graphical output with several labels per line

The first user will be [tabfmt](https://github.com/qeekuu/tabfmt), a guitar tab tool.

## Compiler version

Goose changes quickly, so squawk is developed against one release, named in [`GOOSE_REVISION`](GOOSE_REVISION).

## Not to be confused with

[squawk](https://github.com/sbdchd/squawk), a linter for PostgreSQL migrations. The two projects are unrelated.

## License

[Apache-2.0](LICENSE), the same as Goose.
