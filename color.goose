// SPDX-License-Identifier: Apache-2.0
//
// Colors for diagnostics on a terminal. use_color decides whether to use
// them, by the rules the Goose compiler follows.

namespace squawk;

import os;
import diag;

// Whether stderr is a terminal. Stays false unless the program calls
// detect_terminal from squawk.term.tty.
var stderr_terminal = false;

const BOLD = "\x1b[1m";
const GREEN = "\x1b[1;32m";
const RESET = "\x1b[0m";

fn use_color(no_color: const u8[:], force: const u8[:], terminal: bool) -> bool {
    if no_color.len > 0 {
        return false;
    }

    if force.len > 0 && force != "0" {
        return true;
    }
    return terminal;
}

fn color_enabled() -> bool {
    var no_color: u8[>..] = [];
    var force:    u8[>..] = [];

    env("NO_COLOR", no_color);
    env("CLICOLOR_FORCE", force);

    return use_color(no_color, force, stderr_terminal);
}

fn severity_color(s: Severity) -> const u8[:] {
    return match s {
        Error => "\x1b[1;31m",
        Warning => "\x1b[1;38;5;205m",
        Note => "\x1b[1;36m",
    };
}

fn paint(out: u8[>..]&, code: const u8[:], color: bool) {
    if color {
        out.append(code);
    }
}
