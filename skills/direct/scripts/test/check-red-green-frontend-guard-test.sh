#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-frontend-guard-test) || { echo "$py"; exit 1; }
printf 'guard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
bad() { printf 'FAIL check-red-green-frontend-guard-test %s\n%s\n' "$1" "$out"; fail=1; }

guard() { # guard <name> <file the Mutation patch changes> <its broken content>: sets out, rc, sha
  local r=$d/r
  fe_repo "$r"
  fx_commit "$r" 'chore: other' pkg/web/other.txt a >/dev/null; base=$(git -C "$r" rev-parse HEAD)
  { echo "Mutation: $2: -> $3 -> g.test.ts fails"; echo '```diff'; patch_of "$r" "$2" "$3"; echo '```'; } > "$d/body"
  sha=$(fx_guard "$r" US-1.AC2 pkg/web/g.test.ts "$(fe_test g.test.ts 1)" "$d/body")
  out=$("$s/check-red-green.sh" "$r" "$base" "$(fe_verify "$py" "$(fe_step "bun run test")")" 2>&1); rc=$?
  [ $rc = 0 ] || bad "$1: exit $rc, want 0"
  grep -qxF "OK   guard US-1.AC2 ${sha:0:8}: Mutation: $2: -> $3 -> g.test.ts fails" <<<"$out" || bad "$1: no OK guard line"
  grep -q '^OK   green HEAD' <<<"$out" || bad "$1: no OK green line"
  [ "$(fe_lines "$FE_COUNT")" = 1 ] || bad "$1: the full Test command ran $(fe_lines "$FE_COUNT") times, want 1 (HEAD only)"
  [ "$(cat "$FE_LOG" 2>/dev/null)" = $'web:g.test.ts\nweb:g.test.ts\nweb:' ] || bad "$1: runner calls were [$(cat "$FE_LOG" 2>/dev/null)], want g.test.ts alone twice, then one full run"
}

guard "a guard with a frontend test" pkg/web/app.txt 3
! grep -q 'guard-patch' <<<"$out" || bad "a guard with a frontend test: printed a guard-patch finding"
guard "a guard whose test passes with the patch" pkg/web/other.txt b
grep -qxF "WARN guard-patch US-1.AC2 ${sha:0:8}: tests still pass with the Mutation patch applied. Fix: strengthen the test until this patch makes it fail, or pick the break the AC forbids." <<<"$out" || bad "a guard whose test passes with the patch: no WARN line with its Fix"

[ $fail = 0 ] && echo "OK check-red-green-frontend-guard-test"; exit $fail
