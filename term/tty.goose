// SPDX-License-Identifier: Apache-2.0
//
// Optional: finds out whether stderr is a terminal, so that diagnostics are
// in color there and plain in a file or a pipe. It calls the C library, which
// the rest of squawk does not, so a program that wants it imports it itself.

namespace squawk;

import os;
import color;

extern "libc" {
    fn isatty(fd: i32) -> i32;
}

// Call once, at the start of main. 2 is the file descriptor of stderr, and
// a "dumb" terminal shows no colors.
fn detect_terminal() {
    var term: u8[>..] = [];
    env("TERM", term);
    stderr_terminal = isatty(2) != 0 && term != "dumb";
}
