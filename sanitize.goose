// SPDX-License-Identifier: Apache-2.0
//
// Text made safe to print on a terminal. Control characters, except the tab,
// are commands to a terminal rather than text: they can move the cursor or
// change colors. sanitize writes each of their bytes as \xNN instead.

namespace squawk;

import std;

// How many columns a byte that sanitize escapes takes on the screen: it is
// printed as \xNN, four characters in place of one byte.
const ESCAPED_WIDTH = 4;

// Whether s[i] is part of a control character, which sanitize escapes: any
// but the tab. UTF-8 writes U+0080 to U+009F as 0xC2 and one more byte.
fn control(s: const u8[:], i: i64) -> bool {
    let b = s[i];
    if b == 0xC2 {
        return i + 1 < s.len && s[i + 1] >= 0x80 && s[i + 1] < 0xA0;
    }
    if b >= 0x80 && b < 0xA0 {
        return i > 0 && s[i - 1] == 0xC2;
    }
    return b != '\t' && (b < 32 || b == 127);
}

fn sanitize(out: u8[>..]&, s: const u8[:]) {
    for b, i in s {
        if control(s, i) {
            out.append("\\x");
            format_int(out, b, 16, 2, '0');
        } else {
            out.push(b);
        }
    }
}
