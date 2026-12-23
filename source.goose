// SPDX-License-Identifier: Apache-2.0
//
// A source text and its name, as a diagnostic shows them: Source holds
// slices of text that its owner keeps, and line_text finds the line a
// diagnostic quotes.

namespace squawk;

import std;

struct Source {
    name: const u8[:],
    text: const u8[:],
}

// The line without its line break, and whether text has that line. The place
// after a final "\n" is an empty line, as in the Goose compiler's diagnostics.
fn line_text(text: const u8[:], line: i64) -> const u8[:], bool {
    var line_number = 1;
    var line_start = 0;

    for i in text.len {
        if text[i] == '\n' {
            if line_number == line {
                let l = text[line_start..i];
                if ends_with(l, "\r") {
                    return l[..l.len - 1], true;
                } else {
                    return l, true;
                }
            }
            line_number++;
            line_start = i + 1;
        }
    }

    if line_number == line {
        return text[line_start..], true;
    } else {
        return "", false;
    }
}
