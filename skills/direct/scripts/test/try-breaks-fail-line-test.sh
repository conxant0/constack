#!/usr/bin/env bash
# US-1.AC1: only the word FAIL or FAILED followed by a colon or space counts as a test failure.
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
cd "$d" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
echo v=1 > app.txt; git add -A && git commit -qm base
echo v=2 > app.txt; git diff -- app.txt > p.diff; git checkout -q -- app.txt; git add -A && git commit -qm patch
out=$("$tool" "if grep -q v=2 app.txt; then echo '=== FAILURES ==='; echo 'OLDFAIL: x'; echo boom; exit 1; fi" p.diff 2>/dev/null); rc=$?
[ $rc = 1 ] && [ "$out" = "crashed p.diff: boom" ] || { printf 'FAIL AC1: FAILURES and OLDFAIL are not the word FAIL, got exit %s:\n%s\n' "$rc" "$out"; fail=1; }
out=$("$tool" "if grep -q v=2 app.txt; then echo 'FAILURES'; echo 'FAILED tests/t.py::t - AssertionError'; echo 'FAIL: second'; exit 1; fi" p.diff 2>/dev/null); rc=$?
[ $rc = 0 ] && [ "$out" = "caught p.diff: FAILED tests/t.py::t - AssertionError" ] || { printf 'FAIL AC1: the first FAILED line is named, got exit %s:\n%s\n' "$rc" "$out"; fail=1; }
[ -z "$(git status --short)" ] || { echo "FAIL AC1: tree not clean"; fail=1; }
[ $fail = 0 ] && echo "OK try-breaks-fail-line-test"
exit $fail
