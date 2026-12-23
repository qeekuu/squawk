// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    let text = "e|---0---|\nB|--1---|\nG|--0----|\n";
    var diags = squawk::Diagnostics { .. };

    // Nothing collected yet, so this prints nothing.
    diags.emit([squawk::Source { name: "song.txt", text: text }]);

    diags.error("length 9, expected 10", [squawk::at_line(2, "this line")]);
    diags.warning("no title", [squawk::at_line(1)]);
    diags.emit([squawk::Source { name: "song.txt", text: text }]);

    // Without a source the places cannot be shown, but the messages are.
    var no_source = squawk::Diagnostics { .. };
    no_source.error(squawk::Diagnostic {
        message: "no source",
        help:    "pass the file to emit",
        labels:  [squawk::at_line(5, "this line"), squawk::at_line(2, "block starts here", false)],
    });
    no_source.emit([]);
}
