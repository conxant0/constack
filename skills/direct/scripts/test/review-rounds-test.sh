#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL review-rounds-test: $*"; fail=1; }
wf=$(cd "$(dirname "$0")/.." && pwd)/wf

R=$d/r; F=$R/docs/work/f
mkdir -p "$F"
git -C "$R" init -q -b main
git -C "$R" config user.email t@t; git -C "$R" config user.name t
echo a > "$R/app.txt"; git -C "$R" add -A; git -C "$R" commit -q -m base
git -C "$R" checkout -qb feature/f
printf 'Status: approved\nBase: main\n\n- US-1.AC1: Given a, when b, then c\n' > "$F/spec.md"
git -C "$R" add -A; git -C "$R" commit -q -m 'docs(spec): f'
rounds() { local i; for ((i = 0; i < $1; i++)); do git -C "$R" commit -q --allow-empty -m "docs(review): f fix lines"; done; }
review() {
  local end; end=$(git -C "$R" rev-parse HEAD)
  { echo 'Verdict: FAIL'; echo 'Spec: docs/work/f/spec.md'; echo "Range: main...$end"
    echo; echo '## Behaviour'; for l in "$@"; do echo "$l"; done
    echo; echo '## Fix lines'; echo 'F01 x: fixes Behaviour line 1'
    echo; echo '## OPEN'; echo 'none'
  } > "$F/review.md"
}
free='- a.sh:3, a state, Kind: bad data left, money: no, Common: yes (measured: 0 of 0 files; normal path: x). Decided (fable): new AC'
paid='- a.sh:4, a state, Kind: bad data left, money: yes, Common: no (measured: 1 of 2 files). Decided (fable): new AC'
owner='- a.sh:5, a state, Kind: bad data left, money: no, Common: yes (measured: 0 of 0 files; normal path: x). Decided (owner): out of scope'
note='- a.sh:6, a state, Kind: bad data left, Common: no (measured: 0 of 0 files; normal path: x), caused by this branch. Decided (fable): note'
fixtxt='this behaviour finding costs no money but was decided by Fable. Fix: from review 4 on, leave a finding that costs no money under OPEN for the owner and remove "Decided (fable)" from its line; write the owner'"'"'s answer as "Decided (owner): <answer>".'

rounds 2; review "$free"
out=$("$wf" check-review "$F/review.md"); rc=$?
[ $rc = 0 ] || bad "review 3, Fable may decide: exit $rc: $out"

rounds 1; review "$free" "$paid" "$owner" '### Notes' "$note"
out=$("$wf" check-review "$F/review.md"); rc=$?
[ $rc = 1 ] || bad "review 4, Fable decided a free finding: exit $rc, want 1"
[ "$out" = "$F/review.md:6: this is review 4 of the branch, and $fixtxt" ] || bad "review 4 output: $out"

review "$paid" "$owner" '### Notes' "$note"
out=$("$wf" check-review "$F/review.md"); rc=$?
[ $rc = 0 ] || bad "review 4, money finding, owner answer and note pass: exit $rc: $out"

[ $fail = 0 ] && echo "OK review-rounds-test"; exit $fail
