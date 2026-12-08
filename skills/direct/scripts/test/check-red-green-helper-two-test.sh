#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-helper-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-helper-two-test) || { echo "$py"; exit 1; }
fail=0
r=$d/r
bad() { echo "FAIL check-red-green-helper-two-test: $1"; echo "Fix: $2"; fail=1; }

hf_case US-1.AC2 \
  pkg/web/__tests__/named.ts 1 pkg/web/__tests__/orphan.ts 1 pkg/web/n.test.ts "$(printf '# imports named\nexit 0\n')" -- \
  pkg/web/__tests__/named.ts 2 pkg/web/__tests__/orphan.ts 2 pkg/web/a.test.ts "$(fe_test a.test.ts 2)" -- pkg/web/app.txt 2
[ $rc = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}" <<<"$out" ||
  bad "US-1.AC2 two changed helpers, one named by a test and one by none: exit $rc, want 0 and the line OK   green HEAD ${head:0:8}: $out" \
    "judge each changed helper on its own: a helper no test names runs the whole Test command even when another changed helper is named."
[ "$(fe_lines "$FE_COUNT")" = 2 ] || bad "US-1.AC2 two changed helpers: the full Test command ran $(fe_lines "$FE_COUNT") times, want 2 (the red commit and HEAD)" \
  "start the 'a test names it' flag again for each changed helper."

[ $fail = 0 ] && echo "OK check-red-green-helper-two-test"
exit $fail
