// SPDX-License-Identifier: Apache-2.0
//
// Diagnostics as text, in the layout the Goose compiler prints its own
// errors and warnings in (Goose's docs/command_line.md §6): a "file:line:
// error: message" header, then the line of source it is about.

namespace squawk;

import std;
import loc;
import diag;
import source;
import sanitize;
import color;

fn first_line(loc: Loc, text: const u8[:]) -> i64 {
    match loc {
        Lines l => l.first,
        Range r => r.line,
        Bytes b => {
            let line, _ = line_col(text, b.start);
            line
        },
        File => -1,
    }
}

fn underline(out: u8[>..]&, line: const u8[:], col: i64, end_col: i64, text: const u8[:], color: bool = false) {
    // A place outside the line is moved to its nearest end. The "\n" of a CRLF
    // line is one, as `line` comes without its "\r".
    let start = clamp(col, 1, line.len + 1);
    let end = clamp(end_col, start, line.len + 1);

    for b, i in line[..start - 1] {
        if b == '\t' {
            out.push('\t');
        } else if control(line, i) {
            for j in ESCAPED_WIDTH {
                out.push(' ');
            }
        } else if (b & 0xC0) != 0x80 {
            out.push(' ');
        }
    }

    var chars = 0;

    for b, i in line[start - 1..end - 1] {
        if control(line, start - 1 + i) {
            chars += ESCAPED_WIDTH;
        } else if (b & 0xC0) != 0x80 {
            chars++;
        }
    }
    paint(out, GREEN, color);
    out.push('^');

    for i in chars - 1 {
        out.push('~');
    }

    if text.len > 0 {
        out.push(' ');
        sanitize(out, text);
    }
    paint(out, RESET, color);
    out.push('\n');
}

fn columns(loc: Loc, text: const u8[:], line: const u8[:]) -> i64, i64 {
    match loc {
        // Without the indentation, where a "~" is narrower than a tab.
        Lines l => { return line.len - trim_start(line).len + 1, line.len + 1; },
        Range r => {
            if r.end_line == r.line {
                return r.col, min(r.end_col, line.len + 1);
            }
            return r.col, line.len + 1;
        },
        Bytes b => {
            let _, col = line_col(text, b.start);
            return col, min(col + b.len, line.len + 1);
        },
        File => { return 1, 1; },
    };
}

fn render(out: u8[>..]&, diag: const Diagnostic&, sources: const Source[:], color: bool = false) {
    // Without a source there is no file or line to show, only the message.
    var line = -1;
    for l in diag.labels {
        if l.primary && sources.len > 0 {
            line = first_line(l.loc, sources[0].text);
            paint(out, BOLD, color);
            sanitize(out, sources[0].name);
            if line != -1 {
                format(out, ":", line);
            }
            format(out, ": ");
            paint(out, RESET, color);
            break;
        }
    }

    paint(out, severity_color(diag.severity), color);
    format(out, diag.severity, ": ");
    paint(out, RESET, color);
    paint(out, BOLD, color);
    sanitize(out, diag.message);
    paint(out, RESET, color);
    out.push('\n');

    // The first primary label is shown with its line of source, if the file has
    // that line. Every other label is listed below it.
    var shown = -1;
    for l, i in diag.labels {
        if l.primary && sources.len > 0 {
            let code, found = line_text(sources[0].text, line);
            if found {
                shown = i;
                sanitize(out, code);
                out.push('\n');
                let col, end_col = columns(l.loc, sources[0].text, code);
                underline(out, code, col, end_col, l.text, color);
            }
            break;
        }
    }

    for l, i in diag.labels {
        if i != shown && sources.len > 0 {
            let label_line = first_line(l.loc, sources[0].text);
            // Nothing to add to the header: the same line, and no note.
            if label_line == line && l.text.len == 0 {
                continue;
            }
            out.append("  ");
            sanitize(out, sources[0].name);
            if label_line != -1 {
                format(out, ":", label_line);
            }
            out.append(": ");
            sanitize(out, l.text);
            out.push('\n');
        }
    }

    if diag.help.len > 0 {
        out.append("  help: ");
        sanitize(out, diag.help);
        out.push('\n');
    }
}
