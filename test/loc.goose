// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

var failures = 0;

fn check(text: u8[:], offset: i64, want_line: i64, want_col: i64) {
    let line, col = squawk::line_col(text, offset);
    if line != want_line || col != want_col {
        print("FAIL \"", text, "\" ", offset, ": got ", line, ":", col, ", want ", want_line, ":", want_col);
        failures++;
    }
}

fn main() {
    check("ab\ncd\n", 0, 1, 1);
    check("ab\ncd\n", 3, 2, 1);
    check("ab\ncd\n", 4, 2, 2);
    check("", 0, 1, 1);
    check("żó\nx", 2, 1, 3);
    check("żó\nx", 5, 2, 1);
    check("ab", 100, 1, 3);

    check("ab\r\ncd", 4, 2, 1);

    if failures > 0 {
        exit(1);
    } else {
        print("OK");
    }
}
