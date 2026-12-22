// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    let text = "e|---0---|\nB|--1---|\nG|--0----|\n";
    var diags = squawk::Diagnostics { .. };

    // Nothing collected yet, so this prints nothing.
    diags.emit([squawk::Source { name: "song.txt", text: text }]);

    diags.error(squawk::Diagnostic {
        message: "length 9, expected 10",
        labels:  [squawk::at_line(2, "this line")],
    });
    diags.warning(squawk::Diagnostic {
        message: "no title",
        labels:  [squawk::at_line(1)],
    });
    diags.emit([squawk::Source { name: "song.txt", text: text }]);
}
