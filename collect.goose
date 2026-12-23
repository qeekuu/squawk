// SPDX-License-Identifier: Apache-2.0
//
// Collects the diagnostics of one run: a program adds errors and warnings
// to a Diagnostics as it finds them, prints them all with emit, and exits
// with exit_code at the end.

namespace squawk;

import os;
import diag;
import source;
import color;
import render.text;

root struct Diagnostics {
    items:  Diagnostic[>..] = [],
    errors: i64             = 0,
}

fn error(diags: Diagnostics&, d: Diagnostic) {
    d.severity = Severity.Error;
    diags.items.push(copy(d));
    diags.errors += 1;
}

fn warning(diags: Diagnostics&, d: Diagnostic) {
    d.severity = Severity.Warning;
    diags.items.push(copy(d));
}

// The short forms, for a diagnostic that is only a message and its labels.
fn error(diags: Diagnostics&, message: const u8[:], labels: Label[] = []) {
    diags.items.push(Diagnostic { message: message, labels: copy(labels) });
    diags.errors += 1;
}

fn warning(diags: Diagnostics&, message: const u8[:], labels: Label[] = []) {
    diags.items.push(Diagnostic { severity: Severity.Warning, message: message, labels: copy(labels) });
}

fn exit_code(diags: const Diagnostics&) -> i64 {
    if diags.errors > 0 {
        return 1;
    }
    return 0;
}

// Prints every diagnostic to stderr, in the order they were added, with an
// empty line between them, as one write.
fn emit(diags: const Diagnostics&, sources: const Source[:]) {
    var out: u8[>..] = [];
    for d in diags.items {
        if out.len > 0 {
            out.push('\n');
        }
        render(out, d, sources, color_enabled());
    }
    write_stderr(out);
}

// Reports an error that stops the program, such as a file that cannot be
// read, and exits with code. Like exit, it never returns.
fn fatal(message: const u8[:], code: i64 = 2) {
    let d = Diagnostic { message: message };
    var out: u8[>..] = [];
    render(out, d, [], color_enabled());
    write_stderr(out);
    exit(code);
}
