#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL check-red-green-head-index-test: $*"; fail=1; }
. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)

index() {
  printf '# X: build index\n\nBase: origin/main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: US-1.AC1; files: app.txt, tests/t.sh\n\n## Rulings\n%s\n' "${1:-}"
}

r=$d/r; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'docs: index' docs/x/index.md "$(index)" >/dev/null
fx_commit "$r" 'test(US-1.AC1): red' tests/t.sh 'grep -qx 2 app.txt' >/dev/null
fx_commit "$r" 'feat(US-1.AC1): green' app.txt 2 >/dev/null
rule='- 2026-12-01, P1 (direct): tests/t.sh may change: adds a comment'
fx_commit "$r" 'docs: ruling' docs/x/index.md "$(index "$rule")" >/dev/null
c=$(fx_commit "$r" 'chore: comment the test' tests/t.sh "# the app holds 2
grep -qx 2 app.txt")
out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" "$r/docs/x/index.md:P1"); rc=$?
[ $rc = 0 ] || bad "US-3.AC4 ruling committed after the red commit: exit $rc, want 0: $out"
grep -qxF "OK   frozen US-1.AC1: ${c:0:8} changed tests/t.sh after its red commit, allowed by ruling in $r/docs/x/index.md: $rule" <<<"$out" \
  || bad "US-3.AC4 no OK frozen line naming the ruling: $out"
! grep -q '^FAIL frozen' <<<"$out" || bad "US-3.AC4 FAIL frozen despite the ruling at HEAD: $out"

[ $fail = 0 ] && echo "OK check-red-green-head-index-test"; exit $fail
