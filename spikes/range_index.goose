// SPDX-License-Identifier: Apache-2.0
//
// Can squawk find where a line is in a file, given only the slice
// that each_split handed to the parser?
//
//   goose run spikes/range_index.goose            -- cases that should work
//   goose run spikes/range_index.goose -- foreign -- a slice from elsewhere

import std;
import os;

// What at_slice would do: the byte offset of `part` inside `src`.
// range_index is not available on a slice (const u8[:]): the first try
// failed to compile. `src` is left untyped, so it is the caller's array.
fn offset_in(src, part: const u8[:]) -> i64 {
    return src.range_index(part);
}

fn main() {
    // A growable array, as read_file fills it in tabfmt.
    var text: u8[>..] = [];
    text.append("first\nsecond\n\nfourth");

    // 1. Every line from each_split, including the empty third one.
    each_split(text, '\n') {
        print("offset ", offset_in(text, it), " len ", it.len, " \"", it, "\"");
    };

    // 2. A slice of a slice: "cond" inside "second".
    let second = text[6..12];
    print("cond at ", offset_in(text, second[2..]));

    // 3. A slice of some other text. The docs say this aborts.
    let a = args();
    if a.len > 1 && a[1] == "foreign" {
        let other = "something else";
        print("foreign at ", offset_in(text, other[0..4]));
    }
}
