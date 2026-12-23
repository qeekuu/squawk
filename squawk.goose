// SPDX-License-Identifier: Apache-2.0
//
// squawk: readable error reports for Goose programs, in the format the
// Goose compiler uses for its own errors and warnings. Importing squawk
// brings in the core modules.

namespace squawk;

import loc;
import diag;
import source;
import sanitize;
import color;
import collect;
import render.text;
