#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-frontend-ext-test) || { echo "$py"; exit 1; }
fail=0

for f in a.test.tsx a.spec.tsx a.test.jsx a.spec.js; do
  r=$d/$f
  fe_repo "$r" bun
  fx_commit "$r" 'test(US-1.AC1): red' "pkg/web/$f" "$(fe_test "$f" 2)" >/dev/null
  fx_commit "$r" 'feat(US-1.AC1): green' pkg/web/app.txt 2 >/dev/null
  out=$("$s/check-red-green.sh" "$r" "$base" "$(fe_verify "$py" "$(fe_step "bun run test")")" 2>&1); rc=$?
  bad() { printf 'FAIL check-red-green-frontend-ext-test %s: %s\n%s\n' "$f" "$1" "$out"; fail=1; }
  [ $rc = 0 ] || bad "exit $rc, want 0"
  grep -E '^OK   red US-1.AC1 [0-9a-f]{8}: ' <<<"$out" | grep -qF "expected 2 in app.txt ($f)" ||
    bad "the OK red line does not hold the failure from $f"
  [ "$(fe_lines "$FE_COUNT")" = 1 ] || bad "the full Test command ran $(fe_lines "$FE_COUNT") times, want 1 (HEAD only): $f is a frontend test file"
  [ "$(head -n 1 "$FE_LOG" 2>/dev/null)" = "web:$f" ] || bad "the first runner call was [$(head -n 1 "$FE_LOG" 2>/dev/null)], want [web:$f]"
done

[ $fail = 0 ] && echo "OK check-red-green-frontend-ext-test"; exit $fail
