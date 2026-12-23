// SPDX-License-Identifier: Apache-2.0
//
// Diagnostics as text, in the layout the Goose compiler prints its own
// errors and warnings in (docs/command_line.md §6): a "file:line: error:
// message" header, then the line of source it is about.

namespace squawk;

import std;
import loc;
import diag;
import source;
import sanitize;
import color;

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

fn underline(out: u8[>..]&, line: const u8[:], col: i64, end_col: i64, text: const u8[:], color: bool = false) {
    for b in line[..col - 1] {
        if b == '\t' {
            out.push('\t');
        } else if b < 32 || b == 127 {
            for i in ESCAPED_WIDTH {
                out.push(' ');
            }
        } else if (b & 0xC0) != 0x80 {
            out.push(' ');
        }
    }

    var chars = 0;

    for b in line[col - 1..end_col - 1] {
        if b != '\t' && (b < 32 || b == 127) {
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
        Lines l => { return 1, line.len + 1; },
        Range r => {
            if r.end_line == r.line {
                return r.col, min(r.end_col, line.len + 1);
            }
            return r.col, line.len + 1;
        },
        Bytes b => {
            let l, col = line_col(text, b.start);
            return col, min(col + b.len, line.len + 1);
        },
        File => { return 1, 1; },
    };
}

fn render(out: u8[>..]&, diag: const Diagnostic&, sources: const Source[:], color: bool = false) {
    var line = -1;
    for l in diag.labels {
        if l.primary {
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

    if line != -1 {
        let code = line_text(sources[0].text, line);
        sanitize(out, code);
        out.push('\n');
        for l in diag.labels {
            if l.primary {
                let col, end_col = columns(l.loc, sources[0].text, code);
                underline(out, code, col, end_col, l.text, color);
                break;
            }
        }
    }

    for l in diag.labels {
        if !l.primary {
            let label_line = first_line(l.loc, sources[0].text);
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
