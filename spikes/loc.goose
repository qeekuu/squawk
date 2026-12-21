// SPDX-License-Identifier: Apache-2.0

import std;

enum Loc {
    Bytes { start: i64, len: i64 },
    Range { line: i64, col: i64, end_line: i64, end_col: i64 },
    Lines { first: i64, last: i64 },
    File,
}

fn format_loc(out: u8[>..]&, loc: Loc) {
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

fn main() {
    let locs: Loc[] = [Loc.Bytes { start: 14, len: 5 }, Loc.Range { line: 3, col: 1, end_line: 3, end_col: 6 }, Loc.Lines { first: 3, last: 3 }, Loc.Lines { first: 3, last: 5 }, Loc.File];

    for l in locs {
        var out: u8[>..] = [];
        format_loc(out, l);
        print(out);
    }
}
