// SPDX-License-Identifier: Apache-2.0

import squawk from "..";
import std;

fn show(s: squawk::Severity, color: bool) {
    var out: u8[>..] = [];
    squawk::paint(out, squawk::severity_color(s), color);
    out.append("text");
    squawk::paint(out, squawk::RESET, color);

    // sanitize makes the escape codes visible.
    var visible: u8[>..] = [];
    squawk::sanitize(visible, out);
    print(visible);
}

fn main() {
    // With neither variable set, the terminal decides.
    print(squawk::use_color("", "", false));
    print(squawk::use_color("", "", true));

    // NO_COLOR wins over everything.
    print(squawk::use_color("1", "1", true));

    // CLICOLOR_FORCE turns color on without a terminal, unless it is 0.
    print(squawk::use_color("", "1", false));
    print(squawk::use_color("", "0", true));

    show(squawk::Severity.Error, true);
    show(squawk::Severity.Warning, true);
    show(squawk::Severity.Note, true);

    // Without color, only the text is left.
    show(squawk::Severity.Error, false);

    // A whole diagnostic: the place, the severity, the message and the
    // underline are painted, the source and the other labels are not.
    let d = squawk::Diagnostic {
        message: "length 9",
        help:    "add a dash",
        labels:  [squawk::at_line(2, "this line"), squawk::at_line(1, "first", false)],
    };
    var out: u8[>..] = [];
    squawk::render(out, d, [squawk::Source { name: "song.txt", text: "ab\ncd\n" }], true);
    each_split(out, '\n') {
        var visible: u8[>..] = [];
        squawk::sanitize(visible, it);
        print(visible);
    };
}
