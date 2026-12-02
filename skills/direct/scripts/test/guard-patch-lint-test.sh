#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL guard-patch-lint-test: $*"; fail=1; }

. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)
printf 'guard-patch=block\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf

lint_guard() { # lint_guard <dir> <patched file> <guard test file>: a guard commit whose Mutation patch breaks <patched file>
  fx_repo "$1"
  base=$(fx_commit "$1" 'chore: lint' tests/lint-x.sh 'grep -qx 1 app.txt' "$2" 'grep -qx 1 app.txt')
  { echo "Mutation: $2: 1 -> 9 -> fails"; echo '```diff'; patch_of "$1" "$2" 'grep -qx 9 app.txt'; echo '```'; } > "$1.body"
  sha=$(fx_guard "$1" US-1.AC1 "$3" "bash $2" "$1.body")
}

lint_guard "$d/r1" tests/lint-x.sh tests/lint-x-test.sh
out=$("$s/check-red-green.sh" "$d/r1" "$base" "$FX_VERIFY"); rc=$?
[ $rc = 0 ] || bad "AC1 exit $rc, want 0: $out"
grep -qxF "OK   guard US-1.AC1 ${sha:0:8}: Mutation: tests/lint-x.sh: 1 -> 9 -> fails" <<<"$out" || bad "AC1 no OK guard line: $out"
! grep -q 'guard-patch' <<<"$out" || bad "AC1 printed a guard-patch line: $out"

n=1
for t in tests/lint-y-test.sh tests/y-test.sh; do
  n=$((n + 1)); lint_guard "$d/r$n" "$t" tests/g-test.sh
  out=$("$s/check-red-green.sh" "$d/r$n" "$base" "$FX_VERIFY"); rc=$?
  [ $rc = 1 ] || bad "AC2 [$t] exit $rc, want 1: $out"
  grep -qxF "FAIL guard-patch US-1.AC1 ${sha:0:8}: Mutation patch changes a test file ($t). Fix: the patch must change production code only; break the code, not the test." <<<"$out" || bad "AC2 [$t] line: $out"
done

[ $fail = 0 ] && echo "OK guard-patch-lint-test"; exit $fail
