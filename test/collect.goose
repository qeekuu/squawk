// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    var diags = squawk::Diagnostics { .. };
    print(diags.exit_code());

    // A warning alone does not make the run fail.
    diags.warning(squawk::Diagnostic { message: "careful" });
    print(diags.exit_code());

    diags.error(squawk::Diagnostic { message: "length 9" });
    diags.error(squawk::Diagnostic { message: "second" });
    print(diags.exit_code());

    for d in diags.items {
        print(d);
    }
}
