// SPDX-License-Identifier: Apache-2.0

import squawk from "..";
import squawk.term.tty;

fn main() {
    print(squawk::stderr_terminal);

    // The test script sends stderr to a file, so this stays false there.
    squawk::detect_terminal();
    print(squawk::stderr_terminal);
}
