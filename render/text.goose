// SPDX-License-Identifier: Apache-2.0
//
// Diagnostics as text, in the layout the Goose compiler prints its own
// errors and warnings in (docs/command_line.md §6): a "file:line: error:
// message" header, then the line of source it is about.

namespace squawk;

import loc;
import diag;
import source;

fn first_line(loc: Loc, text: const u8[:]) -> i64 {
    match loc {
        Lines l => { return l.first },
        Range r => { return r.line },
        Bytes b => {
            let line, col = line_col(text, b.start);
            return line;
        },
        File => { return -1 },
    }
}

fn render(out: u8[>..]&, diag: const Diagnostic&, sources: const Source[:]) {
    var line = -1;
    for l in diag.labels {
        if l.primary {
            line = first_line(l.loc, sources[0].text);
            format(out, sources[0].name);
            if line != -1 {
                format(out, ":", line);
            }
            format(out, ": ");
            break;
        }
    }

    let name = match diag.severity {
        Error => "error",
        Warning => "warning",
        Note => "note",
    };
    format(out, name, ": ", diag.message, "\n");

    if line != -1 {
        format(out, line_text(sources[0].text, line), "\n");
    }
}
