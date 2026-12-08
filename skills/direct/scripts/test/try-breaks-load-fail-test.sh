#!/usr/bin/env bash
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
cd "$d" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
echo v=1 > app.txt; git add -A && git commit -qm base
echo v=2 > app.txt; git diff -- app.txt > p.diff; git checkout -q -- app.txt; git add -A && git commit -qm patch
FIX='Fix: in skills/direct/scripts/try-breaks, skip vitest load lines (FAIL <file> [ <file> ]) and lines starting FAILED ( when looking for a test failure.'
case_() {
  local name=$1 body=$2 wrc=$3 wout=$4
  out=$("$tool" "if grep -q v=2 app.txt; then $body; exit 1; fi" p.diff 2>/dev/null); rc=$?
  [ "$rc" = "$wrc" ] && [ "$out" = "$wout" ] || { printf 'FAIL AC7: %s, got exit %s:\n%s\nwant (exit %s):\n%s\n%s\n' "$name" "$rc" "$out" "$wrc" "$wout" "$FIX"; fail=1; }
}
case_ "a vitest file that could not load is crashed" \
  "echo ' FAIL  src/calc.test.ts [ src/calc.test.ts ]'; echo 'Error: Failed to load url ./calc'" \
  1 "crashed p.diff: Error: Failed to load url ./calc"
case_ "unittest FAILED (errors=1) alone is crashed" \
  "echo 'ImportError: cannot import name x'; echo 'FAILED (errors=1)'" \
  1 "crashed p.diff: FAILED (errors=1)"
case_ "unittest FAILED (errors=1, skipped=1) alone is crashed" \
  "echo 'Ran 0 tests'; echo 'FAILED (errors=1, skipped=1)'" \
  1 "crashed p.diff: FAILED (errors=1, skipped=1)"
case_ "unittest FAILED (failures=1) alone is crashed" \
  "echo 'Ran 1 test'; echo 'FAILED (failures=1)'" \
  1 "crashed p.diff: FAILED (failures=1)"
case_ "unittest FAILED (unexpected successes=1) alone is crashed" \
  "echo 'Ran 1 test'; echo 'FAILED (unexpected successes=1)'" \
  1 "crashed p.diff: FAILED (unexpected successes=1)"
case_ "unittest FAIL: above FAILED (failures=1) is caught" \
  "echo 'FAIL: test_limit (t.T)'; echo 'FAILED (failures=1)'" \
  0 "caught p.diff: FAIL: test_limit (t.T)"
case_ "a vitest test failure beside a load failure is caught" \
  "echo ' FAIL  src/a.test.ts [ src/a.test.ts ]'; echo ' FAIL  src/calc.test.ts > allowed > limit'" \
  0 "caught p.diff:  FAIL  src/calc.test.ts > allowed > limit"
[ -z "$(git status --short)" ] || { echo "FAIL AC7: tree not clean"; fail=1; }
[ $fail = 0 ] && echo "OK try-breaks-load-fail-test"
exit $fail
