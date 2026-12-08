#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL note-kind-test: $*"; fail=1; }
wf=$(cd "$(dirname "$0")/.." && pwd)/wf

R=$d/r
mkdir -p "$R/docs/work/f"
git -C "$R" init -q
git -C "$R" config user.email t@t; git -C "$R" config user.name t
echo '- US-1.AC1: Given a, when b, then c' > "$R/docs/work/f/spec.md"
git -C "$R" add -A; git -C "$R" commit -q -m init
head=$(git -C "$R" rev-parse HEAD)
F=$R/docs/work/f/review.md

review() {
  { echo 'Verdict: PASS'; echo 'Spec: docs/work/f/spec.md'; echo "Range: $head...$head"
    echo; echo '## Acceptance criteria'; echo '| AC | Test | Test checks the AC | Note |'; echo '| US-1.AC1 | t | yes | |'
    echo; echo '## Behaviour'; echo; echo "$1"
    echo; echo '### Notes'; echo; echo "$2"
    echo; echo '## Fix lines'; echo 'none'
    echo; echo '## OPEN'; echo 'none'
  } > "$F"
}
lno() { grep -nxF -- "$1" "$F" | head -n 1 | cut -d: -f1; }

fixMove='Note is caused by this branch and its kind is no way forward or false reply. Fix: move it to ## Behaviour as a finding; it fails the verdict.'
fixKind='Note has no kind. Fix: write "Kind: <kind>" on this line, one of: no way forward, parts disagree, false reply, charge with no result, ask repeated, bad data left (references/behaviour.md, Sort).'

for kind in 'no way forward' 'false reply' 'No way forward'; do
  N="- ui.tsx:40: Ask again does nothing. Kind: $kind. Common: no (measured: 0 of 0 rows; normal path: rare). caused by this branch"
  review none "$N"
  out=$("$wf" check-review "$F" 2>&1); rc=$?
  want="$F:$(lno "$N"): $fixMove"
  [ $rc = 1 ] && [ "$out" = "$want" ] || bad "[$kind note caused by this branch] exit $rc, got:
$out
want:
$want"
done

N='- ui.tsx:40: Ask again does nothing. Common: no (measured: 0 of 4 rows). older than this branch'
review none "$N"
out=$("$wf" check-review "$F" 2>&1); rc=$?
want="$F:$(lno "$N"): $fixKind"
[ $rc = 1 ] && [ "$out" = "$want" ] || bad "[note with no kind] exit $rc, got:
$out
want:
$want"

for row in \
  "finding|- ui.tsx:40: Ask again does nothing. Kind: no way forward. Common: no (measured: 0 of 4 rows). Money: no.|none" \
  "older|none|- ui.tsx:40: Ask again does nothing. Kind: no way forward. Common: no (measured: 0 of 4 rows). older than this branch" \
  "other kind|none|- ui.tsx:40: two counts differ. Kind: parts disagree. Common: no (measured: 0 of 4 rows). caused by this branch" \
  "none|none|none"; do
  IFS='|' read -r name b n <<<"$row"
  review "$b" "$n"
  out=$("$wf" check-review "$F" 2>&1); rc=$?
  [ $rc = 0 ] || bad "[$name] exit $rc, want 0: $out"
done

[ $fail = 1 ] || echo "OK note-kind-test"
exit $fail
