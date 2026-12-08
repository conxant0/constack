#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL check-review-warnings-test: $*"; fail=1; }
wf=$(cd "$(dirname "$0")/.." && pwd)/wf

R=$d/r
mkdir -p "$R/docs/work/f"
git -C "$R" init -q
git -C "$R" config user.email t@t; git -C "$R" config user.name t
echo '- US-1.AC1: Given a, when b, then c' > "$R/docs/work/f/spec.md"
git -C "$R" add -A; git -C "$R" commit -q -m init
head=$(git -C "$R" rev-parse HEAD)
printf '| T03 | x | none | done abc12345 |\n| T04 | z | none | done def67890 |\n| T05 | y | none | todo |\n' > "$R/docs/work/f/index.md"
review() {
  { echo 'Verdict: FAIL'; echo 'Spec: docs/work/f/spec.md'; echo "Range: $head...$head"
    echo; echo '## Fix lines'; echo 'F01 x: fixes US-1.AC1'
    echo; echo '## OPEN'; echo 'none'
    echo; echo '## Check warnings'; for r in "$@"; do echo "$r"; done
  } > "$R/docs/work/f/review.md"
}
review_pass() {
  { echo 'Verdict: PASS'; echo 'Spec: docs/work/f/spec.md'; echo "Range: $head...$head"
    echo; echo '## Acceptance criteria'; echo '| AC | Test | Test checks the AC | Note |'; echo '| US-1.AC1 | t | yes | |'
    echo; echo '## Fix lines'; echo 'none'
    echo; echo '## OPEN'; echo 'none'
    echo; echo '## Check warnings'; for r in "$@"; do echo "$r"; done
  } > "$R/docs/work/f/review.md"
}
L1='guard-patch T03 US-1.AC2 5e6f7a8b: Mutation has no patch'
L2='guard-patch T05 US-2.AC1 1a2b3c4d: Mutation has no patch'

printf '%s\n%s\n' "$L1" "$L2" > "$R/docs/work/f/check-warnings.log"
fixL2="Fix: add \"- $L2 real: <reason> (F<nn>)\" or \"- $L2 false alarm: <reason>\" under ## Check warnings."
review "- $L1 false alarm: describes, states no rule"
out=$("$wf" check-review "$R/docs/work/f/review.md"); rc=$?
[ $rc = 1 ] || bad "AC6 exit $rc, want 1"
grep -qF "check warning not graded: $L2. $fixL2" <<<"$out" || bad "AC6 L2 not named: $out"
! grep -qF "check warning not graded: $L1" <<<"$out" || bad "AC6 flagged the graded L1: $out"
review "- $L1" "- $L2 false alarm: x"
out=$("$wf" check-review "$R/docs/work/f/review.md")
grep -qF "check warning not graded: $L1. " <<<"$out" || bad "AC6 bare row accepted: $out"
review "- guard-patch T03 US-1.AC9 5e6f7a8b: Mutation has no patch false alarm: y" "- $L2 false alarm: x"
out=$("$wf" check-review "$R/docs/work/f/review.md")
grep -qF "check warning not graded: $L1. " <<<"$out" || bad "AC6 other row accepted: $out"
review "- $L2 false alarm: x"; f=$R/docs/work/f/review.md
awk -v r="- $L1 false alarm: x" '{print} /^## OPEN/{print r}' "$f" > "$f.t" && mv "$f.t" "$f"
out=$("$wf" check-review "$f")
grep -qF "check warning not graded: $L1. " <<<"$out" || bad "AC6 row outside ## Check warnings accepted: $out"

rm -f "$R/docs/work/f/check-warnings.log"; review
out=$("$wf" check-review "$R/docs/work/f/review.md")
! grep -qi 'check warning' <<<"$out" || bad "AC7 no log: $out"
: > "$R/docs/work/f/check-warnings.log"
out=$("$wf" check-review "$R/docs/work/f/review.md")
! grep -qi 'check warning' <<<"$out" || bad "AC7 empty log: $out"

printf '%s\n%s\n' "$L1" "$L2" > "$R/docs/work/f/check-warnings.log"
review "- $L1 real: states the length rule US-3.AC1 carries" "- $L2 real: guard proves nothing (F02)"
out=$("$wf" check-review "$R/docs/work/f/review.md")
grep -qF "check warning graded real names no fix ticket: $L1. Fix: end the row with (F<nn>), the fix ticket step 8 writes for it." <<<"$out" || bad "AC11 L1 not named: $out"
! grep -qF "names no fix ticket: $L2" <<<"$out" || bad "AC11 flagged L2 that names F02: $out"
! grep -qF 'check warning not graded' <<<"$out" || bad "AC11 real rows counted as ungraded: $out"

printf '%s\n' "$L1" > "$R/docs/work/f/check-warnings.log"
review_pass "- $L1 real: states the length rule US-3.AC1 carries (fixed in T03)"
out=$("$wf" check-review "$R/docs/work/f/review.md"); rc=$?
[ $rc = 0 ] || bad "AC14 exit $rc, want 0: $out"
! grep -qi 'check warning' <<<"$out" || bad "AC14 flagged a fixed-in row: $out"

for t in T09 T05; do
  review_pass "- $L1 real: states the length rule US-3.AC1 carries (fixed in $t)"
  out=$("$wf" check-review "$R/docs/work/f/review.md"); rc=$?
  [ $rc = 1 ] || bad "AC15 [$t] exit $rc, want 1"
  grep -qF "check warning fixed-in names no done ticket: $L1. Fix: name a ticket the index records done, or grade it real: <reason> (F<nn>) with a fix ticket." <<<"$out" || bad "AC15 [$t] line: $out"
done

mv "$R/docs/work/f/index.md" "$d/index.md"
review_pass "- $L1 real: states the length rule US-3.AC1 carries (fixed in T03)"
out=$("$wf" check-review "$R/docs/work/f/review.md"); rc=$?
[ $rc = 1 ] || bad "AC15 [no index] exit $rc, want 1"
grep -qF "check warning fixed-in names no done ticket: $L1. Fix: name a ticket the index records done, or grade it real: <reason> (F<nn>) with a fix ticket." <<<"$out" || bad "AC15 [no index] line: $out"
mv "$d/index.md" "$R/docs/work/f/index.md"

rm -f "$R/docs/work/f/check-warnings.log"
review_beh() {
  local e=$1; shift
  { echo 'Verdict: PASS'; echo 'Spec: docs/work/f/spec.md'; echo "Range: $head...$e"
    echo; echo '## Acceptance criteria'; echo '| AC | Test | Test checks the AC | Note |'; echo '| US-1.AC1 | t | yes | |'
    echo; echo '## Behaviour'; echo; for r in "$@"; do echo "$r"; done
    echo; echo '## Fix lines'; echo 'none'
    echo; echo '## OPEN'; echo 'none'
  } > "$R/docs/work/f/review.md"
}
lno() { grep -nF -- "$1" "$R/docs/work/f/review.md" | head -n 1 | cut -d: -f1; }
F=$R/docs/work/f/review.md
fixC='Fix: count the real rows, folders or callers it affects and write "Common: yes|no (measured: <n> of <m> <what>)" on this bullet line.'

B='- a.sh:3: empty input prints nothing. Common: no. neither'
for where in finding note; do
  if [ $where = finding ]; then review_beh "$head" "$B" '### Notes' 'none'; else review_beh "$head" 'none' '### Notes' "$B"; fi
  out=$("$wf" check-review "$F"); rc=$?
  [ $rc = 1 ] || bad "US-1.AC1 [$where] exit $rc, want 1: $out"
  grep -qF "$F:$(lno "$B"): Behaviour line has no measured count. $fixC" <<<"$out" || bad "US-1.AC1 [$where] line: $out"
done
G='- a.sh:3: empty input prints nothing. Kind: parts disagree. Common: no (measured: 0 of 12 callers). neither'
review_beh "$head" "$G" '### Notes' "$G"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 0 ] || bad "US-1.AC1 [counted] exit $rc, want 0: $out"
review_beh "$head" 'none' '### Notes' 'none'
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 0 ] || bad "US-1.AC1 [none] exit $rc, want 0: $out"
W='- a.sh:3: x. Common: yes (measured: 10 scheduled rows in 4 log files across 2 of 15 project folders). Money: no.'
review_beh "$head" "$W" '### Notes' 'none'
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 0 ] || bad "US-1.AC1 [words before n of m] exit $rc, want 0: $out"
for N in '- a.sh:3: x. Common: yes (measured: 10 rows). neither' \
         '- a.sh:3: x. Common: no (measured: none of the callers). neither' \
         '- a.sh:3: x. Common: no (measured: 0 rows) in 2 of 15 folders. neither'; do
  review_beh "$head" 'none' '### Notes' "$N"
  out=$("$wf" check-review "$F")
  grep -qF "$F:$(lno "$N"): Behaviour line has no measured count. $fixC" <<<"$out" || bad "US-1.AC1 [$N] accepted: $out"
done
review_beh "$head" 'none' '### Notes' '- (dropped: a.sh:3 x, the spec chose it)'
out=$("$wf" check-review "$F")
grep -qF "Behaviour line has no measured count" <<<"$out" || bad "US-1.AC1 [dropped] accepted: $out"

echo 1 > "$R/a.sh"; git -C "$R" add -A; git -C "$R" commit -q -m s; S=$(git -C "$R" rev-parse --short=7 HEAD)
echo 2 > "$R/a.sh"; git -C "$R" commit -qam t; T=$(git -C "$R" rev-parse --short=7 HEAD)
echo 1 > "$R/z.sh"; git -C "$R" add -A; git -C "$R" commit -q -m e; E=$(git -C "$R" rev-parse HEAD)
C="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $S)"
review_beh "$E" 'none' '### Notes' "$C"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 1 ] || bad "US-1.AC2 [changed] exit $rc, want 1: $out"
grep -qF "$F:$(lno "$C"): note carried from $S cites a.sh, which changed between $S and the reviewed commit ${E:0:9}. Fix: re-run the note's probe and paste its output, or drop the note." <<<"$out" || bad "US-1.AC2 [changed] line: $out"
review_beh "$E" 'none' '### Notes' "$C"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 1 ] || bad "US-1.AC4 [changed] exit $rc, want 1: $out"
grep -qF "$F:$(lno "$C"): note carried from $S cites a.sh, which changed between $S and the reviewed commit ${E:0:9}. Fix: re-run the note's probe and paste its output, or drop the note. After a re-run, drop \"carried from $S\" from the line." <<<"$out" || bad "US-1.AC4 [fix text] line: $out"
P='- a.sh:3: empty input prints nothing. Kind: parts disagree. Common: no (measured: 0 of 12 callers). neither. Probe: `cat a.sh` -> 2'
review_beh "$E" 'none' '### Notes' "$P"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 0 ] || bad "US-1.AC4 [re-run, marker dropped] exit $rc, want 0: $out"
U="- \`a.sh\`:3: empty input prints nothing. Kind: parts disagree. Common: no (measured: 0 of 12 callers). neither. Carried from $T"
review_beh "$E" 'none' '### Notes' "$U"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 0 ] || bad "US-1.AC2 [unchanged] exit $rc, want 0: $out"
review_beh "$E" '- a.sh:3: x. Common: no.' '### Notes' "$C" "- empty input. Common: no (measured: 0 of 1). (carried from $T)"
out=$("$wf" check-review "$F")
! grep -q 'Range end' <<<"$out" || bad "behaviour lines must not say Range end (/pr reads it as a stale range): $out"
echo 1 > "$R/a.sh"; git -C "$R" commit -qam s2; S2=$(git -C "$R" rev-parse --short=7 HEAD)
echo 3 > "$R/a.sh"; git -C "$R" commit -qam e2; E2=$(git -C "$R" rev-parse HEAD)
echo 1 > "$R/a.sh"; git -C "$R" commit -qam back
C2="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $S2)"
review_beh "$E2" 'none' '### Notes' "$C2"
out=$("$wf" check-review "$F")
grep -qF "$F:$(lno "$C2"): note carried from $S2 cites a.sh, which changed between $S2 and the reviewed commit ${E2:0:9}." <<<"$out" || bad "US-1.AC2 [Range end behind HEAD] line: $out"
B2=$(git -C "$R" rev-parse --short=7 HEAD); echo 4 > "$R/a.sh"; git -C "$R" commit -qam later
C3="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $B2)"
review_beh "$B2" 'none' '### Notes' "$C3"
out=$("$wf" check-review "$F")
grep -qF "note carried from $B2" <<<"$out" && bad "US-1.AC2 [unchanged to Range end, changed after] flagged: $out"

fix3='Fix: write it as "<file>:<line> ... carried from <sha>" with a commit sha from this repo, or re-run its probe and drop "carried from".'
for N in "- empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $T)" \
         "- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from 0badc0de)" \
         "- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from the last review)" \
         "- wf:367: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $T)"; do
  review_beh "$E" 'none' '### Notes' "$N"
  out=$("$wf" check-review "$F"); rc=$?
  [ $rc = 1 ] || bad "US-1.AC3 [$N] exit $rc, want 1: $out"
  grep -qF "$F:$(lno "$N"): note says \"carried from\" but names no <file>:<line> or no commit sha that exists. $fix3" <<<"$out" || bad "US-1.AC3 [$N] line: $out"
done

Cc="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither. Carried from $S"
review_beh "$E" 'none' '### Notes' "$Cc"
out=$("$wf" check-review "$F")
grep -qF "$F:$(lno "$Cc"): note carried from $S cites a.sh, which changed between $S and the reviewed commit ${E:0:9}. Fix: re-run the note's probe and paste its output, or drop the note. After a re-run, drop \"Carried from $S\" from the line." <<<"$out" || bad "US-1.AC1 [Carried from] line: $out"

SU=$(tr a-f A-F <<<"$S")
Cu="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $SU)"
review_beh "$E" 'none' '### Notes' "$Cu"
out=$("$wf" check-review "$F")
grep -qF "$F:$(lno "$Cu"): note carried from $S cites a.sh, which changed between $S and the reviewed commit ${E:0:9}. Fix: re-run the note's probe and paste its output, or drop the note. After a re-run, drop \"carried from $SU\" from the line." <<<"$out" || bad "US-1.AC2 [uppercase sha] line: $out"

[ $fail = 0 ] && echo "OK check-review-warnings-test"; exit $fail
