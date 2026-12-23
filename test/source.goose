// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    let text = "ab\r\ncd\nef";
    for l in 5 {
        let line, found = squawk::line_text(text, l);
        print(l, ": ", found, " [", line, "]");
    }
}
