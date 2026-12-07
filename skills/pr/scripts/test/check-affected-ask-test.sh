#!/usr/bin/env bash
# check-affected-ask-test.sh: the feature table is still checked inside the Details fold, and each side effect is named under What I need from you.
set -u
t=$(cd "$(dirname "$0")" && pwd); c=$t/../check-affected
. "$t/lib-body.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

{ visible; fold '| CSV export | maybe | ran it |'; } > "$d/maybe.md"
expect "unknown change in the fold" 1 "$d/maybe.md:22: \"maybe\" is not one of: nothing, intended: <change>, side effect: <change>, unknown: <why>. Fix: use one of those." "$d/maybe.md"

side='| Step 3 quote | side effect: one more credit | `test_quote.py::test_dropped` snapshot diff |'
{ visible; fold "$side"; } > "$d/unasked.md"
expect "side effect not asked" 1 "$d/unasked.md: side effect on \"Step 3 quote\" is not in What I need from you. Fix: name Step 3 quote and its side effect in a question under ## What I need from you." "$d/unasked.md"

{ ASK='Is one more credit on Step 3 quote OK?' visible; fold "$side"; } > "$d/asked.md"
expect "side effect asked" 0 "" "$d/asked.md"

[ $fail = 0 ] && echo "OK check-affected-ask-test"; exit $fail
