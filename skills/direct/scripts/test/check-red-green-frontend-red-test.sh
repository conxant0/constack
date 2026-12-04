#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-frontend-red-test) || { echo "$py"; exit 1; }
fail=0
bad() { printf 'FAIL check-red-green-frontend-red-test %s\n%s\n' "$1" "$out"; fail=1; }

red() { # red <name> <runner> <want OK red text> <want runner log> <want backend runs> <green pairs: file content ...> -- <red pairs>
  local name=$1 runner=$2 text=$3 log=$4 be=$5 green=() r=$d/r; shift 5
  while [ "$1" != -- ]; do green+=("$1" "$2"); shift 2; done; shift
  fe_repo "$r" "$runner"
  fx_commit "$r" 'test(US-1.AC1): red' "$@" >/dev/null
  fx_commit "$r" 'feat(US-1.AC1): green' "${green[@]}" >/dev/null
  out=$("$s/check-red-green.sh" "$r" "$base" "$(fe_verify "$py" "$(fe_step "$runner run test")")" 2>&1); rc=$?
  [ $rc = 0 ] || bad "$name: exit $rc, want 0"
  grep -q '^OK   green HEAD' <<<"$out" || bad "$name: no OK green line"
  grep -E '^OK   red US-1.AC1 [0-9a-f]{8}: ' <<<"$out" | grep -qF "$text" || bad "$name: the OK red line does not hold \"$text\""
  [ "$(fe_lines "$FE_COUNT")" = 1 ] || bad "$name: the full Test command ran $(fe_lines "$FE_COUNT") times, want 1 (HEAD only)"
  [ "$(cat "$FE_LOG" 2>/dev/null)" = "$log" ] || bad "$name: runner calls were [$(cat "$FE_LOG" 2>/dev/null)], want [$log]"
  [ "$(fe_lines "$BE_LOG")" = "$be" ] || bad "$name: the new backend test ran $(fe_lines "$BE_LOG") times, want $be"
}

red "one frontend file" bun "expected 2 in app.txt (a.test.ts)" $'web:a.test.ts\nweb:' 0 \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$(fe_test a.test.ts 2)"
red "one frontend file, pnpm" pnpm "expected 2 in app.txt (a.test.ts)" $'web:a.test.ts\nweb:' 0 \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$(fe_test a.test.ts 2)"
red "two frontend files in one package" bun "expected 2 in app.txt (b.test.ts)" $'web:a.test.ts sub/b.test.ts\nweb:' 0 \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$(fe_test a.test.ts 2)" pkg/web/sub/b.test.ts "$(fe_test b.test.ts 2)"
red "frontend and backend, the frontend fails" bun "expected 2 in app.txt (a.test.ts)" $'web:a.test.ts\nweb:' 2 \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$(fe_test a.test.ts 2)" pkg/tests/test_new.py "$(be_test 1)"
red "frontend and backend, the backend fails" bun "test_new" $'web:a.test.ts\nweb:' 2 \
  pkg/src.py 'X = 2' -- pkg/web/a.test.ts "$(fe_test a.test.ts 1)" pkg/tests/test_new.py "$(be_test 2)"

[ $fail = 0 ] && echo "OK check-red-green-frontend-red-test"; exit $fail
