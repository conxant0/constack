#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-frontend-snapshot-test) || { echo "$py"; exit 1; }
fail=0

for f in __tests__/__snapshots__/a.test.ts.snap; do
  r=$d/r
  fe_repo "$r" bun
  fx_commit "$r" 'test(US-1.AC3): red' pkg/web/a.test.ts "$(fe_test a.test.ts 2)" "pkg/web/$f" 'exit 0' >/dev/null
  fx_commit "$r" 'feat(US-1.AC3): green' pkg/web/app.txt 2 >/dev/null
  out=$("$s/check-red-green.sh" "$r" "$base" "$(fe_verify "$py" "$(fe_step "bun run test")")" 2>&1); rc=$?
  bad() { printf 'FAIL check-red-green-frontend-snapshot-test %s: %s\n%s\n' "$f" "$1" "$out"; fail=1; }
  [ $rc = 0 ] || bad "exit $rc, want 0"
  grep -qE '^OK   red US-1.AC3 [0-9a-f]{8}: expected 2 in app.txt \(a.test.ts\)$' <<<"$out" || bad "no OK red line with the test's failure"
  [ "$(fe_lines "$FE_COUNT")" = 2 ] || bad "the full Test command ran $(fe_lines "$FE_COUNT") times, want 2 (the red commit and HEAD): $f is not a frontend test file, so the commit is not narrowed"
  [ "$(cat "$FE_LOG" 2>/dev/null)" = $'web:\nweb:' ] || bad "runner calls were [$(cat "$FE_LOG" 2>/dev/null)], want two full runs [web: web:]"
done

[ $fail = 0 ] && echo "OK check-red-green-frontend-snapshot-test"; exit $fail
