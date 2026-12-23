// SPDX-License-Identifier: Apache-2.0

import squawk from "..";
import os;

fn main() {
    var out: u8[>..] = [];

    // underline: a whole line with a label, one character, a tab before the
    // place, and a column range over letters of two bytes each.
    squawk::underline(out, "D|--2---|", 1, 10, "this line");
    squawk::underline(out, "D|--2---|", 5, 6, "");
    squawk::underline(out, "\tlet x = 1;", 6, 7, "x");
    squawk::underline(out, "x = \"żółw\";", 5, 14, "");

    // columns: where each kind of location starts and ends on its line.
    let code = "ab\nD|--2---|\n";
    let c1, e1 = squawk::columns(squawk::Loc.Bytes { start: 7, len: 1 }, code, "D|--2---|");
    let c2, e2 = squawk::columns(squawk::Loc.Lines { first: 2, last: 2 }, code, "D|--2---|");
    let c3, e3 = squawk::columns(squawk::Loc.Range { line: 2, col: 3, end_line: 4, end_col: 2 }, code, "D|--2---|");
    format(out, c1, " ", e1, " / ", c2, " ", e2, " / ", c3, " ", e3, "\n");

    let sources = [squawk::Source {
        name: "song.txt",
        text: "[Intro]\ne|---0---|\nB|---1---|\nG|---0---|\nD|--2---|\n",
    }];

    // A whole line: "file:line: error: message", the line, and its underline.
    let at_line = squawk::Diagnostic {
        message: "length 9, expected 10",
        labels:  [squawk::at_line(5, "this line")],
    };
    squawk::render(out, at_line, sources);

    // A few bytes: only that place is underlined, here the fret "2".
    let at_bytes = squawk::Diagnostic {
        message: "fret out of range",
        labels:  [squawk::at_bytes(45, 1)],
    };
    squawk::render(out, at_bytes, sources);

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

    // A second place that explains the first, and advice on what to do.
    let with_notes = squawk::Diagnostic {
        message: "length 9, expected 10",
        help:    "make every line of the block the same length",
        labels: [
            squawk::at_line(5, "this line"),
            squawk::at_line(2, "block starts here", false),
        ],
    };
    squawk::render(out, with_notes, sources);

    // Control bytes from the file are printed as \xNN, and the underline
    // still lands under the "y" after them.
    let unsafe_sources = [squawk::Source { name: "tab.txt", text: "x\x1b[2Jy := 5\n" }];
    let control = squawk::Diagnostic {
        message: "unexpected \x1b[2J",
        labels:  [squawk::at_bytes(5, 1, "here")],
    };
    squawk::render(out, control, unsafe_sources);

    // The "\n" of a CRLF line: the underline goes right after the line, as
    // the "\r" is not shown.
    let crlf_sources = [squawk::Source { name: "crlf.txt", text: "ab\r\ncd" }];
    let line_break = squawk::Diagnostic {
        message: "line break",
        labels:  [squawk::at_bytes(3, 1)],
    };
    squawk::render(out, line_break, crlf_sources);

    // A place before the text: its first byte is shown instead.
    let before = squawk::Diagnostic {
        message: "before the text",
        labels:  [squawk::at_bytes(-1, 1)],
    };
    squawk::render(out, before, crlf_sources);

    // Columns that make no sense still give an underline: a negative length,
    // and a range past the end of its line.
    let negative = squawk::Diagnostic {
        message: "negative length",
        labels:  [squawk::at_bytes(1, -3)],
    };
    squawk::render(out, negative, crlf_sources);

    let past = squawk::Diagnostic {
        message: "past the line",
        labels:  [squawk::Label { loc: squawk::Loc.Range { line: 1, col: 9, end_line: 1, end_col: 12 } }],
    };
    squawk::render(out, past, crlf_sources);

    // Two primary labels: the second one is listed, not lost.
    let two = squawk::Diagnostic {
        message: "repeated string",
        labels:  [squawk::at_line(5, "here"), squawk::at_line(2, "first here")],
    };
    squawk::render(out, two, sources);

    // A line the file does not have: no source, but the note stays.
    let missing = squawk::Diagnostic {
        message: "no such line",
        labels:  [squawk::at_line(99, "this line")],
    };
    squawk::render(out, missing, sources);

    // A note about the file as a whole.
    let file_note = squawk::Diagnostic {
        message: "empty",
        labels:  [squawk::Label { loc: squawk::Loc.File, text: "nothing in it" }],
    };
    squawk::render(out, file_note, sources);

    // An indented line: the underline starts at its text.
    let more_sources = [squawk::Source { name: "more.txt", text: "\t\tfoo\nx\xc2\x9b31my\n" }];
    let indented = squawk::Diagnostic {
        message: "indented",
        labels:  [squawk::at_line(1, "this line")],
    };
    squawk::render(out, indented, more_sources);

    // U+009B is one control character of two bytes, both escaped, and the
    // underline still lands under the "y" after it.
    let two_bytes = squawk::Diagnostic {
        message: "unexpected \xc2\x9b2J",
        labels:  [squawk::at_bytes(12, 1, "here")],
    };
    squawk::render(out, two_bytes, more_sources);

    write_stdout(out);
}
