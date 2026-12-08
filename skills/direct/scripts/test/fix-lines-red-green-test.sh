#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL fix-lines-red-green-test: $*"; fail=1; }
. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)
printf 'delivers=block\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf

index() {
  mkdir -p "$(dirname "$1")"
  printf '# X: build index\n\nBase: origin/main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | done abc |\n| F01 | fix | none | todo |\n\n## Parts\n\n- P1: US-1.AC1, US-1.AC2; files: app.txt, tests/t.sh\n%s\n\n## Rulings\n%s\n' "$2" "${3:-}" > "$1"
}

r=$d/r3; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'test(US-1.AC1): red' tests/t.sh 'grep -qx 2 app.txt' >/dev/null
start=$(fx_commit "$r" 'feat(US-1.AC1): green' app.txt 2)
fx_commit "$r" 'test(US-1.AC3): red' tests/t3.sh 'grep -qx 3 app.txt' >/dev/null
c=$(fx_commit "$r" 'feat(US-1.AC3): green' app.txt 3 tests/t.sh 'grep -qx 3 app.txt')
f01='- F01: US-1.AC3; files: app.txt, tests/t.sh; fixes: review.md US-1.AC3'
index "$d/f3/index.md" "$f01"
out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" "$d/f3/index.md:F01" "$start"); rc=$?
[ $rc = 1 ] || bad "US-2.AC3 no ruling: exit $rc, want 1: $out"
grep -qxF "FAIL frozen US-1.AC1: ${c:0:8} \"feat(US-1.AC3): green\" changed tests/t.sh after its red commit. Fix: revert that change to tests/t.sh, or log \`wf ruling $d/f3/index.md \"F01 (direct): tests/t.sh may change: <what>\"\` (a dated line under ## Rulings of the index)." <<<"$out" \
  || bad "US-2.AC3 no FAIL frozen line naming tests/t.sh with its Fix: $out"
rule='- 2026-11-29, F01 (final-review): tests/t.sh may change: grep 3'
index "$d/f3r/index.md" "$f01" "$rule"
out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" "$d/f3r/index.md:F01" "$start"); rc=$?
[ $rc = 0 ] || bad "US-2.AC3 with ruling: exit $rc, want 0: $out"
grep -qxF "OK   frozen US-1.AC1: ${c:0:8} changed tests/t.sh after its red commit, allowed by ruling in $d/f3r/index.md: $rule" <<<"$out" \
  || bad "US-2.AC3 no OK frozen line for the ruling: $out"
! grep -q '^FAIL frozen' <<<"$out" || bad "US-2.AC3 FAIL frozen despite the ruling: $out"

r=$d/r4; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'test(US-1.AC2): red' tests/t2.sh 'grep -qx 2 app.txt' >/dev/null
start=$(fx_commit "$r" 'feat(US-1.AC2): green' app.txt 2)
head=$(fx_commit "$r" 'fix(F01): reword' other.txt b)
index "$d/f4/index.md" '- F01: US-1.AC2; files: other.txt; fixes: review.md US-1.AC2'
out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" "$d/f4/index.md:F01" "$start"); rc=$?
[ $rc = 1 ] || bad "US-2.AC4 exit $rc, want 1: $out"
grep -qxF "FAIL delivers US-1.AC2: no \"test(US-1.AC2): red\" or guard commit in ${start:0:8}..${head:0:8}. Fix: add the red commit for US-1.AC2 (or a guard with a Mutation patch if the code already does it); a prefactor's Delivers says none." <<<"$out" \
  || bad "US-2.AC4 no FAIL delivers line for US-1.AC2 since the start: $out"

r=$d/r5; fx_repo "$r"; export COUNT=$d/count
base=$(fx_commit "$r" 'chore: count runs' tests/a-count.sh 'echo x >> "$COUNT"')
fx_commit "$r" 'test(US-1.AC1): red' tests/t.sh 'grep -qx 2 app.txt' >/dev/null
start=$(fx_commit "$r" 'feat(US-1.AC1): green' app.txt 2 tests/t.sh 'grep -qE "^[23]$" app.txt')
new=$(fx_commit "$r" 'test(US-1.AC3): red' tests/t3.sh 'grep -qx 3 app.txt')
fx_commit "$r" 'feat(US-1.AC3): green' app.txt 3 >/dev/null
index "$d/f5/index.md" '- F01: US-1.AC3; files: app.txt; fixes: review.md US-1.AC3' '- 2026-12-04, F01 (final-review): tests/t.sh may change: 2 or 3'
rm -f "$COUNT"
out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" "$d/f5/index.md:F01" "$start"); rc=$?
runs=$(wc -l < "$COUNT" | tr -d ' ')
[ $rc = 0 ] && [ "$runs" = 2 ] || bad "start: exit $rc (want 0), test runs $runs (want 2: the red commit after the start, and HEAD): $out"
grep -q "^OK   red US-1.AC3 ${new:0:8}: " <<<"$out" || bad "start: no OK red line for the commit after the start: $out"
! grep -qE '^(OK  |FAIL) red US-1.AC1 ' <<<"$out" || bad "start: the red commit before the start was run again: $out"
grep -q '^OK   frozen US-1.AC1: ' <<<"$out" || bad "start: the red commit before the start lost its frozen check: $out"
rm -f "$COUNT"
out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" "$d/f5/index.md:F01"); rc=$?
runs=$(wc -l < "$COUNT" | tr -d ' ')
[ "$runs" = 3 ] && grep -q '^OK   red US-1.AC1 ' <<<"$out" || bad "no start: test runs $runs (want 3: both red commits and HEAD), exit $rc: $out"

[ $fail = 0 ] && echo "OK fix-lines-red-green-test"; exit $fail
