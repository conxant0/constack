#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-helper-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-skip-test) || { echo "$py"; exit 1; }
printf 'delivers=block\nguard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
r=$d/r
bad() { echo "FAIL check-red-green-skip-test: $1"; echo "Fix: $2"; fail=1; }

fix_text='an earlier check failed. Fix: fix the FAIL lines above and run the check again.'
passing="exit 0"
failing=$(fe_test c.test.ts 2)

run() { # run <acs on the index> <option or ""> <verify>: sets out and rc
  hf_index "$1" "$d/index.md"
  out=$("$s/check-red-green.sh" $2 "$r" "$base" "$(fe_verify "$py" "$(fe_step 'bun run test')")" "$d/index.md:P1" "$base" 2>&1); rc=$?
}

want() { # want <name> <line> <fix>
  grep -qxF -- "$2" <<<"$out" || bad "US-1.AC3 $1: no line $2 in: $out" "$3"
}

no_run() {
  [ "$(fe_lines "$FE_COUNT")" = "$2" ] || bad "US-1.AC3 $1: the full Test command ran $(fe_lines "$FE_COUNT") times, want $2: $out" \
    "after a FAIL line, start no run of the whole Test command; before one, run it as before."
}

fe_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
red1=$(fx_commit "$r" 'test(US-1.AC1): red' pkg/web/a.test.ts "$passing")
red2=$(fx_commit "$r" 'test(US-1.AC2): red' pkg/web/c.test.ts "$failing" pkg/tests/x.sh 'exit 0')
fx_commit "$r" 'feat: green' pkg/web/app.txt 2 > /dev/null
head=$(git -C "$r" rev-parse HEAD)
run 'US-1.AC1, US-1.AC2' ""
want "a red commit and HEAD after a FAIL" "FAIL red US-1.AC1 ${red1:0:8}: verify passed at the red commit. Fix: strengthen the test until it fails without the code; if the code already did this, make it a guard commit with a Mutation: line." \
  "keep the FAIL red line as it is."
want "a red commit and HEAD after a FAIL" "SKIP red US-1.AC2 ${red2:0:8}: $fix_text" \
  "when a FAIL line is already printed, print SKIP red <AC> <sha8>: <text> instead of running the whole Test command for a red commit."
want "a red commit and HEAD after a FAIL" "SKIP green HEAD ${head:0:8}: $fix_text" \
  "when a FAIL line is already printed, print SKIP green HEAD <sha8>: <text> instead of running the whole Test command at HEAD."
[ $rc = 1 ] || bad "US-1.AC3 a red commit and HEAD after a FAIL: exit $rc, want 1" "exit 1 when any FAIL line was printed, SKIP lines included."
no_run "a red commit and HEAD after a FAIL" 0

fe_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'test(US-1.AC1): red' pkg/web/a.test.ts "$passing" > /dev/null
printf 'exit 0\n' > "$r/pkg/tests/g.sh"
git -C "$r" add -A && git -C "$r" commit -qm 'test(US-1.AC2): guard'
sha=$(git -C "$r" rev-parse HEAD)
run 'US-1.AC1, US-1.AC2' ""
want "a guard commit after a FAIL" "SKIP guard US-1.AC2 ${sha:0:8}: $fix_text" \
  "when a FAIL line is already printed, print SKIP guard <AC> <sha8>: <text> instead of running the whole Test command for a guard commit."
! grep -qF 'no "Mutation: " line' <<<"$out" || bad "US-1.AC3 a guard commit after a FAIL: a line talks of the Mutation: $out" \
  "for a skipped guard commit print the one SKIP line and no Mutation check."
no_run "a guard commit after a FAIL" 0

fe_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'test(US-1.AC1): red' pkg/web/a.test.ts "$passing" > /dev/null
red2=$(fx_commit "$r" 'test(US-1.AC2): red' pkg/web/c.test.ts "$failing")
fx_commit "$r" 'feat: green' pkg/web/app.txt 2 > /dev/null
head=$(git -C "$r" rev-parse HEAD)
run 'US-1.AC1, US-1.AC2' "--part-tests"
want "narrowed runs after a FAIL" "OK   red US-1.AC2 ${red2:0:8}: expected 2 in app.txt (c.test.ts)" "a narrowed red run still runs after a FAIL, so every failing commit is listed."
want "narrowed runs after a FAIL" "OK   green HEAD ${head:0:8}: part tests only" "a narrowed run at HEAD still runs after a FAIL."
! grep -q '^SKIP' <<<"$out" || bad "US-1.AC3 narrowed runs after a FAIL: a SKIP line: $out" "skip only runs of the whole Test command."
[ $rc = 1 ] || bad "US-1.AC3 narrowed runs after a FAIL: exit $rc, want 1" "exit 1 when any FAIL line was printed."
no_run "narrowed runs after a FAIL" 0

fe_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'test(US-1.AC1): red' pkg/web/c.test.ts "$failing" > /dev/null
fx_commit "$r" 'test(US-1.AC2): red' pkg/web/e.test.ts "$(fe_test e.test.ts 2)" pkg/tests/x.sh 'exit 0' > /dev/null
fx_commit "$r" 'feat: green' pkg/web/app.txt 2 > /dev/null
run 'US-1.AC1, US-1.AC2' ""
! grep -q '^SKIP\|^FAIL' <<<"$out" || bad "US-1.AC3 no FAIL line: a SKIP or FAIL line: $out" "with no FAIL line, print no SKIP line and run the whole Test command as before."
[ $rc = 0 ] || bad "US-1.AC3 no FAIL line: exit $rc, want 0: $out" "exit 0 when every check passes."
no_run "no FAIL line" 2

fe_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
fx_commit "$r" 'test(US-1.AC1): red' pkg/web/c.test.ts "$failing" > /dev/null
fx_commit "$r" 'feat: green' pkg/web/app.txt 2 > /dev/null
head=$(git -C "$r" rev-parse HEAD)
run 'US-1.AC1, US-1.AC9' ""
want "a delivers FAIL before HEAD" "SKIP green HEAD ${head:0:8}: $fix_text" "a FAIL delivers line counts as an earlier failure for the run at HEAD."
grep -q '^FAIL delivers US-1.AC9' <<<"$out" || bad "US-1.AC3 a delivers FAIL before HEAD: no FAIL delivers line: $out" "keep the delivers check."
no_run "a delivers FAIL before HEAD" 0

[ $fail = 0 ] && echo "OK check-red-green-skip-test"
exit $fail
