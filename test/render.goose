// SPDX-License-Identifier: Apache-2.0

import squawk from "..";
import os;

fn main() {
    var out: u8[>..] = [];
    let sources = [squawk::Source {
        name: "song.txt",
        text: "[Intro]\ne|---0---|\nB|---1---|\nG|---0---|\nD|--2---|\n",
    }];

    // A whole line: "file:line: error: message", then the line itself.
    let at_line = squawk::Diagnostic {
        message: "length 9, expected 10",
        labels:  [squawk::at_line(5)],
    };
    squawk::render(out, at_line, sources);

    // The file as a whole: no line number.
    let whole_file = squawk::Diagnostic {
        message: "cannot read file",
        labels:  [squawk::Label { loc: squawk::Loc.File }],
    };
    squawk::render(out, whole_file, sources);

    // No label: the severity and the message only.
    let no_label = squawk::Diagnostic {
        severity: squawk::Severity.Warning,
        message:  "something went wrong",
    };
    squawk::render(out, no_label, []);

    write_stdout(out);
}
