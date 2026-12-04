#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL in-short-limits-test: $*"; fail=1; }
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
  { echo '# F: final review'; echo
    echo 'Verdict: PASS'; echo 'Spec: docs/work/f/spec.md'; echo "Range: $head...$head"; echo 'Mode: full'; echo 'Date: 2026-12-04'
    echo; echo '## In short'; echo; for r in "$@"; do echo "$r"; done
    echo; echo '## Acceptance criteria'; echo; echo '| AC | Red commit | Test checks the AC | Note |'; echo '|---|---|---|---|'; echo '| US-1.AC1 | abc12345 | yes | |'
    echo; echo '## Fix lines'; echo; echo 'none'
    echo; echo '## OPEN'; echo; echo 'none'
  } > "$F"
}
words() { local i out=; for ((i = 0; i < $1; i++)); do out="$out word"; done; echo "${out# }"; }
lno() { grep -nxF -- "$1" "$F" | head -n 1 | cut -d: -f1; }

many='Fix: keep the verdict, the owner'"'"'s next step and one thing worth a look, and delete the rest.'
long='Fix: cut this bullet to 25 words or fewer.'
ids='Fix: say in plain words what that criterion covers, without its ID.'
tick='Fix: write the command or name as plain text, without backticks.'
W26="- $(words 26)"

# case name | the line the flag names | its message | the section's lines
check() {
  local name=$1 at=$2 msg=$3; shift 3
  review "$@"
  local out rc want
  out=$("$wf" check-review "$F" 2>&1); rc=$?
  want="$F:$(lno "$at"): $msg"
  [ $rc = 1 ] || bad "US-1.AC1 [$name] exit $rc, want 1: $out"
  [ "$out" = "$want" ] || bad "US-1.AC1 [$name] got:
$out
want:
$want"
}
check 'four bullets' '- d' "In short has 4 bullets, limit 3. $many" '- a' '- b' '- c' '- d'
check 'plain line after three bullets' 'plain words here' "In short has 4 bullets, limit 3. $many" '- a' '- b' '- c' 'plain words here'
check '26 words' "$W26" "In short bullet has 26 words, limit 25. $long" '- Verdict: pass.' "$W26"
check 'criterion ID' '- Build the fix for US-1.AC2 next.' "In short bullet names US-1.AC2. $ids" '- Verdict: fail.' '- Build the fix for US-1.AC2 next.'
check 'bare criterion ID' '- AC2 still fails.' "In short bullet names AC2. $ids" '- Verdict: fail.' '- AC2 still fails.'
check 'backtick' '- Run `wf check-review` again.' "In short bullet has a backtick. $tick" '- Verdict: fail.' '- Run `wf check-review` again.'

W25="- $(words 25)"
review "$W25" "$W25" "$W25"
out=$("$wf" check-review "$F" 2>&1); rc=$?
[ $rc = 0 ] && [ -z "$out" ] || bad "US-1.AC1 [three bullets of 25 words] exit $rc, want 0 with no output: $out"

[ $fail = 1 ] || echo "OK in-short-limits-test"
exit $fail
