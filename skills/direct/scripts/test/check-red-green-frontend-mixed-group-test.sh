#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-frontend-mixed-group-test) || { echo "$py"; exit 1; }
printf 'guard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
bad() { printf 'FAIL check-red-green-frontend-mixed-group-test %s\n%s\n' "$1" "$out"; fail=1; }

grouped_verify() {
  printf 'echo x >> %s; PY=%s && export PATH=%s:$PATH && cd pkg && { $PY -m pytest tests/ -q -p no:cacheprovider 2>&1 | tail -40; $PY -c pass; } && cd web && bun run test 2>&1 | tail -40' "$FE_COUNT" "$py" "$FE_BIN"
}

old_repo() {
  r=$d/r; fe_repo "$r"
  fx_commit "$r" 'chore: old frontend test' pkg/web/old.test.ts "exit 0" >/dev/null
  base=$(git -C "$r" rev-parse HEAD)
}

no_old() {
  ! grep -q old.test.ts "$FE_LOG" 2>/dev/null || bad "$1: the runner got old.test.ts, want only the commit's frontend file"
}

check() { # check <name> [<want full runs> <want HEAD line start>]
  out=$("$s/check-red-green.sh" "$r" "$base" "$(grouped_verify)" 2>&1); rc=$?
  ! grep -q 'syntax error' <<<"$out" || bad "$1: a line holds \"syntax error\""
  [ "$(fe_lines "$FE_COUNT")" = "${2:-1}" ] || bad "$1: the full Test command ran $(fe_lines "$FE_COUNT") times, want ${2:-1} (HEAD only)"
  grep -q "${3:-^OK   green HEAD}" <<<"$out" || bad "$1: no ${3:-OK green} line"
}

red() {
  local name=$1 text=$2 log=$3 green=(); shift 3
  while [ "$1" != -- ]; do green+=("$1" "$2"); shift 2; done; shift
  old_repo
  fx_commit "$r" 'test(US-1.AC4): red' "$@" >/dev/null
  fx_commit "$r" 'feat(US-1.AC4): green' "${green[@]}" >/dev/null
  check "$name"
  [ $rc = 0 ] || bad "$name: exit $rc, want 0"
  grep -E '^OK   red US-1.AC4 [0-9a-f]{8}: ' <<<"$out" | grep -qF "$text" || bad "$name: the OK red line does not hold \"$text\""
  [ "$(cat "$FE_LOG" 2>/dev/null)" = "$log" ] || bad "$name: runner calls were [$(cat "$FE_LOG" 2>/dev/null)], want [$log]"
  no_old "$name"
}

red "the backend test fails" "test_new" $'web:a.test.ts\nweb:' \
  pkg/src.py 'X = 2' -- pkg/web/a.test.ts "$(fe_test a.test.ts 1)" pkg/tests/test_new.py "$(be_test 2)"
red "the frontend test fails, the backend test passes" "expected 2 in app.txt (a.test.ts)" $'web:a.test.ts\nweb:' \
  pkg/web/app.txt 2 -- pkg/web/a.test.ts "$(fe_test a.test.ts 2)" pkg/tests/test_new.py "$(be_test 1)"

name="both tests pass at the red commit"
old_repo
sha=$(fx_commit "$r" 'test(US-1.AC4): red' pkg/web/a.test.ts "$(fe_test a.test.ts 1)" pkg/tests/test_new.py "$(be_test 1)")
fx_commit "$r" 'chore: other' pkg/web/other.txt a >/dev/null
check "$name" 0 '^SKIP green HEAD'
[ $rc != 0 ] || bad "$name: exit 0, want non-zero"
grep -qE "^FAIL red US-1.AC4 ${sha:0:8}: verify passed at the red commit\. " <<<"$out" || bad "$name: no FAIL red line saying verify passed at the red commit"

name="a guard whose two tests pass"
old_repo
fx_commit "$r" 'chore: other' pkg/web/other.txt a >/dev/null; base=$(git -C "$r" rev-parse HEAD)
{ echo "Mutation: pkg/src.py: X = 3 -> test_new fails"; echo '```diff'; patch_of "$r" pkg/src.py 'X = 3'; echo '```'; } > "$d/body"
be_test 1 > "$r/pkg/tests/test_new.py"
sha=$(fx_guard "$r" US-1.AC4 pkg/web/g.test.ts "$(fe_test g.test.ts 1)" "$d/body")
check "$name"
[ $rc = 0 ] || bad "$name: exit $rc, want 0"
grep -qxF "OK   guard US-1.AC4 ${sha:0:8}: Mutation: pkg/src.py: X = 3 -> test_new fails" <<<"$out" || bad "$name: no OK guard line"
! grep -q 'guard-patch' <<<"$out" || bad "$name: printed a guard-patch finding"
[ "$(cat "$FE_LOG" 2>/dev/null)" = $'web:g.test.ts\nweb:g.test.ts\nweb:' ] || bad "$name: runner calls were [$(cat "$FE_LOG" 2>/dev/null)], want g.test.ts alone twice, then one full run"
no_old "$name"

[ $fail = 0 ] && echo "OK check-red-green-frontend-mixed-group-test"; exit $fail
