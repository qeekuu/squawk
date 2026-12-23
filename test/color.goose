// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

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
}
