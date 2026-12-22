// SPDX-License-Identifier: Apache-2.0
//
// Collects the diagnostics of one run: a program adds errors and warnings
// to a Diagnostics as it finds them, and exits with exit_code at the end.

namespace squawk;

import diag;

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

fn exit_code(diags: const Diagnostics&) -> i64 {
    if diags.errors > 0 {
        return 1;
    }
    return 0;
}
