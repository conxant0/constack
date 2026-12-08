#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-helper-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-helper-full-test) || { echo "$py"; exit 1; }
fail=0
r=$d/r
bad() { echo "FAIL check-red-green-helper-full-test: $1"; echo "Fix: $2"; fail=1; }

named() { printf '# imports %s\nexit 0\n' "$1"; }

full() { # full <name> <hf_case args...>
  local name=$1; shift
  hf_case US-1.AC2 "$@"
  [ $rc = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}" <<<"$out" ||
    bad "US-1.AC2 $name: exit $rc, want 0 and the line OK   green HEAD ${head:0:8} with nothing after it: $out" \
      "when a changed test-folder file cannot be traced to the tests that need it, run the whole Test command at HEAD and print today's OK green line."
  grep -qE '^OK   red US-1.AC2 [0-9a-f]{8}: ' <<<"$out" || bad "US-1.AC2 $name: no OK red line: $out" \
    "judge the red commit by the whole Test command when it changes a file the check cannot trace to its tests."
  [ "$(fe_lines "$FE_COUNT")" = 2 ] || bad "US-1.AC2 $name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 2 (the red commit and HEAD)" \
    "run the whole Test command for the red commit and for HEAD when a changed test-folder file is a helper the check cannot narrow on."
}

a=$(fe_test a.test.ts 2)
full "no test file names the helper" \
  pkg/web/__tests__/orphan.ts 1 -- pkg/web/__tests__/orphan.ts 2 pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "the changed helper is an index file" \
  pkg/web/__tests__/index.ts 1 pkg/web/e.test.ts "$(named index)" -- pkg/web/__tests__/index.ts 2 pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "an index file is on the way from the helper to a test file" \
  pkg/web/__tests__/leaf.ts 1 pkg/web/__tests__/index.ts '// leaf' pkg/web/f.test.ts "$(named leaf)" -- pkg/web/__tests__/leaf.ts 2 pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "the changed helper is an __init__ module" \
  pkg/tests/__init__.py '' pkg/tests/test_n.py $'# __init__\ndef test_n():\n    assert True' -- pkg/tests/__init__.py '# changed' pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "the changed file is a backend shared-fixture file" \
  pkg/tests/conftest.py '' pkg/tests/test_n.py $'def test_n():\n    assert True' -- pkg/tests/conftest.py '# changed' pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "the changed file is a frontend test setup file" \
  pkg/web/__tests__/setup.ts 1 pkg/web/h.test.ts "$(named setup)" -- pkg/web/__tests__/setup.ts 2 pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "the changed file is a data file" \
  pkg/web/__tests__/data.json '{}' pkg/web/j.test.ts "$(named data)" -- pkg/web/__tests__/data.json '{"a": 1}' pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2
full "a shell test names the helper" \
  pkg/web/__tests__/shared.ts 1 pkg/web/s.test.ts "$(named shared)" pkg/tests/check.sh '# uses shared' -- pkg/web/__tests__/shared.ts 2 pkg/web/a.test.ts "$a" -- pkg/web/app.txt 2

[ $fail = 0 ] && echo "OK check-red-green-helper-full-test"
exit $fail
