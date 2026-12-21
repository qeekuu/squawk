// SPDX-License-Identifier: Apache-2.0

import std;

fn line_col(text: u8[:], offset: i64) -> i64, i64 {
    let end = min(offset, text.len);
    var line_number = 1;
    var line_start = 0;

    for i in end {
        if text[i] == '\n' {
            line_number++;
            line_start = i + 1;
        }
    }
    let column = end - line_start + 1;

    return line_number, column;
}

fn main() {
    let line, col = line_col("ab\ncd\n", 3);
    print(line, ":", col);
}
