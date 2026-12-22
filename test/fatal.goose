// SPDX-License-Identifier: Apache-2.0

import squawk from "..";

fn main() {
    print("before");
    squawk::fatal("cannot read song.txt");
    print("after");
}
