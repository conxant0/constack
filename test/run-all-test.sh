#!/usr/bin/env bash
# run-all-test.sh: run-all.sh runs every script and fails when one fails or skips. Prints FAIL lines, exit 1 on any.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d) || exit 1; trap 'rm -rf "$d"' EXIT
mkdir "$d/test"; cp "$repo/test/run-all.sh" "$d/test/"
echo 'echo OK' > "$d/test/a-test.sh"
out=$(bash "$d/test/run-all.sh") && [ "$out" = "ok   test/a-test.sh" ] || { echo "FAIL all passing: $out"; exit 1; }
echo 'exit 1' > "$d/test/b-test.sh"; echo 'echo "FAIL x"' > "$d/test/c-test.sh"; echo 'echo "SKIP x"' > "$d/test/d-test.sh"
out=$(bash "$d/test/run-all.sh") && { echo "FAIL a failing script passed: $out"; exit 1; }
[ "$(grep -c '^FAIL test/[bcd]-test.sh: .*Fix: run bash test/' <<<"$out")" = 3 ] || { echo "FAIL not every failure was reported: $out"; exit 1; }
