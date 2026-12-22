// SPDX-License-Identifier: Apache-2.0
//
// What a diagnostic says about a place in a source text: a Label is a
// location with an optional note, such as "this line", and the at_*
// functions build one for each kind of location.

namespace squawk;

import loc;
import sanitize;

enum Severity {
    Error,
    Warning,
    Note,
}

struct Label {
    loc:     Loc,
    primary: bool = true,
    text:    u8[] = "",
}

struct Diagnostic {
    severity: Severity = Severity.Error,
    message:  u8[],
    help:     u8[]    = "",
    labels:   Label[] = [],
}

fn at_line(line: i64, text: const u8[:] = "", primary: bool = true) -> Label {
    return Label {
        loc:     Loc.Lines { first: line, last: line },
        primary: primary,
        text:    str(text),
    };
}

fn at_bytes(start: i64, len: i64, text: const u8[:] = "", primary: bool = true) -> Label {
    return Label {
        loc:     Loc.Bytes { start: start, len: len },
        primary: primary,
        text:    str(text),
    };
}

fn at_lines(first: i64, last: i64, text: const u8[:] = "", primary: bool = true) -> Label {
    return Label {
        loc:     Loc.Lines { first: first, last: last },
        primary: primary,
        text:    str(text),
    };
}

fn at_slice(src, part: const u8[:], text: const u8[:] = "", primary: bool = true) -> Label {
    let loc: Loc = if part.len == 0 {
        Loc.File
    } else {
        Loc.Bytes { start: src.range_index(part, "squawk: at_slice: the slice is not part of this source"), len: part.len }
    };

    return Label {
        loc:     loc,
        primary: primary,
        text:    str(text),
    };
}

fn format(out: u8[>..]&, s: Severity) {
    let name = match s {
        Error => "error",
        Warning => "warning",
        Note => "note",
    };
    out.append(name);
}

fn format(out: u8[>..]&, d: const Diagnostic&) {
    format(out, d.severity, ": ");
    sanitize(out, d.message);
}
