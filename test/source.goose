// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    let text = "ab\r\ncd\nef";
    for l in 5 { print(l, ": [", squawk::line_text(text, l), "]"); }
}
