// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    print(squawk::at_line(3, "this line"));
    print(squawk::at_bytes(14, 5));
    print(squawk::at_lines(3, 5));

    var text: u8[>..] = [];
    text.append("ab\n\ncd");
    print(squawk::at_slice(text, text[4..6], "cd"));
    print(squawk::at_slice(text, text[3..3]));
}
