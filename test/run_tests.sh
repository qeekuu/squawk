#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
#
# Runs every test program in test/ and compares what it prints, byte for
# byte, with test/expected/<name>.txt. For a program that exits with a code
# other than 0, the last line of that file is "exit code <n>".
#
#   bash test/run_tests.sh
#
# When a change to the output is intended, check the difference, then
# update the expected file:
#
#   goose run test/render.goose > test/expected/render.txt 2>&1

cd "$(dirname "$0")/.." || exit 2

# Colours would change the output, so turn them off (squawk will read
# NO_COLOR once it has colours).
export NO_COLOR=1

failures=0

for test in test/*.goose; do
    name=$(basename "$test" .goose)
    expected="test/expected/$name.txt"
    actual=$(mktemp)

    # 2>&1 adds stderr, where emit writes.
    goose run "$test" > "$actual" 2>&1
    status=$?
    if [ "$status" -ne 0 ]; then
        echo "exit code $status" >> "$actual"
    fi

    if [ ! -f "$expected" ]; then
        echo "FAIL $name: no $expected"
        failures=$((failures + 1))
    elif diff -u "$expected" "$actual"; then
        echo "ok   $name"
    else
        echo "FAIL $name: output differs from $expected"
        failures=$((failures + 1))
    fi

    rm -f "$actual"
done

if [ "$failures" -gt 0 ]; then
    echo "$failures failed"
    exit 1
fi
echo "all passed"
