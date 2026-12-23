// SPDX-License-Identifier: Apache-2.0
//
// Where a diagnostic points in a source text: a byte range, a range of
// lines and columns, whole lines, or the file as a whole. Lines and columns
// count from 1, and a column counts bytes, as in the Goose compiler's own
// diagnostics (Goose's docs/command_line.md §6).

namespace squawk;

import std;

enum Loc {
    Bytes { start: i64, len: i64 },
    Range { line: i64, col: i64, end_line: i64, end_col: i64 },
    Lines { first: i64, last: i64 },
    File,
}

fn format(out: u8[>..]&, loc: Loc) {
    match loc {
        Bytes b => format(out, "bytes ", b.start, "..", b.start + b.len),
        Range r => format(out, r.line, ":", r.col, "-", r.end_line, ":", r.end_col),
        Lines l => {
            if l.first == l.last {
                format(out, "line ", l.first);
            } else {
                format(out, "lines ", l.first, "-", l.last);
            }
        },
        File => format(out, "whole file"),
    }
}

fn line_col(text: u8[:], offset: i64) -> i64, i64 {
    let end = clamp(offset, 0, text.len);
    var line_number = 1;
    var line_start = 0;

    for i in end {
        if text[i] == '\n' {
            line_number++;
            line_start = i + 1;
        }
    }
    let col = end - line_start + 1;

    return line_number, col;
}
