#!/usr/bin/env bash
# check-affected-block-test.sh: a pseudocode block in the visible part holds at most 12 lines; blocks in the fold are not limited.
set -u
t=$(cd "$(dirname "$0")" && pwd); c=$t/../check-affected
. "$t/lib-body.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

{ STEPS=13 visible; fold; } > "$d/long.md"
expect "13-line block" 1 "$d/long.md:6: pseudocode block has 13 lines, limit 12. Fix: cut it to 12 numbered plain-English steps or fewer." "$d/long.md"

{ STEPS=12 visible; fold; } > "$d/twelve.md"
expect "12-line block" 0 "" "$d/twelve.md"

{ visible; DIFF_LINES=40 fold; } > "$d/diff.md"
expect "40-line block inside the fold" 0 "" "$d/diff.md"

[ $fail = 0 ] && echo "OK check-affected-block-test"; exit $fail
