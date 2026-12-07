#!/usr/bin/env bash
# check-affected-ask-section-test.sh: a side effect named only under What this does is still not asked.
set -u
t=$(cd "$(dirname "$0")" && pwd); c=$t/../check-affected
. "$t/lib-body.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

side='| Step 3 quote | side effect: one more credit | `test_quote.py::test_dropped` snapshot diff |'
{ visible | awk '{ print } NR == 2 { print "Step 3 quote now charges one more credit." }'; fold "$side"; } > "$d/elsewhere.md"
expect "side effect named only under What this does" 1 "$d/elsewhere.md: side effect on \"Step 3 quote\" is not in What I need from you. Fix: name Step 3 quote and its side effect in a question under ## What I need from you." "$d/elsewhere.md"

[ $fail = 0 ] && echo "OK check-affected-ask-section-test"; exit $fail
