// SPDX-License-Identifier: Apache-2.0
//
// Text made safe to print on a terminal. Bytes below 32, except the tab,
// and 127 are commands to a terminal rather than text: they can move the
// cursor or change colours. sanitize writes each of them as \xNN instead.

namespace squawk;

import std;

// How many columns a byte that sanitize escapes takes on the screen: it is
// printed as \xNN, four characters in place of one byte.
const ESCAPED_WIDTH = 4;

// Whether b is a control byte, which sanitize escapes: any but the tab.
fn control(b: u8) -> bool { b != '\t' && (b < 32 || b == 127) }

fn sanitize(out: u8[>..]&, s: const u8[:]) {
    for b in s {
        if control(b) {
            out.append("\\x");
            format_int(out, b, 16, 2, '0');
        } else {
            out.push(b);
        }
    }
}
