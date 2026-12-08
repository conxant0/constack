#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-helper-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-helper-narrow-test) || { echo "$py"; exit 1; }
fail=0
r=$d/r
bad() { echo "FAIL check-red-green-helper-narrow-test: $1"; echo "Fix: $2"; fail=1; }

narrow() { # narrow <name> <want frontend runner log> <want backend log> <hf_case args...>
  local name=$1 fe=$2 be=$3; shift 3
  hf_case US-1.AC1 "$@"
  [ $rc = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}: part tests only" <<<"$out" ||
    bad "US-1.AC1 $name: exit $rc, want 0 and the line OK   green HEAD ${head:0:8}: part tests only: $out" \
      "when a part changes a helper in a test folder, run at HEAD the part's test files plus the test files that name the helper, not the whole Test command."
  grep -qE '^OK   red US-1.AC1 [0-9a-f]{8}: ' <<<"$out" ||
    bad "US-1.AC1 $name: no OK red line: $out" "judge a red commit that changes a helper by a narrowed run over the test files that name it."
  [ "$(fe_lines "$FE_COUNT")" = 0 ] || bad "US-1.AC1 $name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 0" \
    "never run the whole Test command when every changed helper is named by a test file."
  [ "$(cat "$FE_LOG" 2> /dev/null)" = "$fe" ] || bad "US-1.AC1 $name: frontend runner calls were [$(cat "$FE_LOG" 2> /dev/null)], want [$fe]" \
    "pass the frontend runner the part's test files and the test files that name a changed helper, once for the red commit and once for HEAD."
  [ "$(sort "$BE_LOG" 2> /dev/null | tr '\n' ' ')" = "$be" ] || bad "US-1.AC1 $name: backend tests ran [$(sort "$BE_LOG" 2> /dev/null | tr '\n' ' ')], want [$be]" \
    "pass pytest the part's test files and the test files that name a changed helper, once for the red commit and once for HEAD."
}

narrow "a frontend helper named by two test files" $'web:a.test.ts b.test.ts\nweb:a.test.ts b.test.ts' '' \
  pkg/web/__tests__/helper.ts 1 pkg/web/b.test.ts "$(hf_fe_test helper __tests__/helper.ts)" -- \
  pkg/web/__tests__/helper.ts 2 pkg/web/a.test.ts "$(hf_fe_test helper __tests__/helper.ts)" -- pkg/web/app.txt 2

narrow "a backend module named by import and by from-import" '' 'test_a test_a test_b test_b ' \
  pkg/tests/support.py 'VALUE = 5' pkg/tests/test_b.py "$(hf_be_test 'from support import VALUE' b 'VALUE == 5')" -- \
  pkg/tests/support.py $'VALUE = 5\nOTHER = 2' pkg/tests/test_a.py "$(hf_be_test $'import src\nimport support' a 'support.OTHER == src.X')" -- pkg/src.py 'X = 2'

narrow "a helper named only by a second helper" $'web:c.test.ts\nweb:c.test.ts' '' \
  pkg/web/__tests__/inner.ts 1 pkg/web/__tests__/outer.ts '// uses inner' pkg/web/c.test.ts "$(hf_fe_test outer '__tests__/inn*.ts')" -- \
  pkg/web/__tests__/inner.ts 2 -- pkg/web/app.txt 2

narrow "a test file naming the helper only in a comment" $'web:d.test.ts\nweb:d.test.ts' '' \
  pkg/web/__tests__/hh.ts 1 pkg/web/d.test.ts "$(hf_fe_test hh '__tests__/h?.ts')" -- \
  pkg/web/__tests__/hh.ts 2 -- pkg/web/app.txt 2

[ $fail = 0 ] && echo "OK check-red-green-helper-narrow-test"
exit $fail
