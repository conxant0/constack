#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL in-short-plain-lines-test: $*"; fail=1; }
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

# a plain line with no "- " in front is a bullet too: each limit still applies to it
P26=$(printf 'word %.0s' $(seq 26)); P26=${P26% }
for row in \
  "26 words|$P26|In short bullet has 26 words, limit 25. Fix: cut this bullet to 25 words or fewer." \
  "criterion ID|Build the fix for US-1.AC2 next.|In short bullet names US-1.AC2. Fix: say in plain words what that criterion covers, without its ID." \
  "bare criterion ID|AC2 still fails.|In short bullet names AC2. Fix: say in plain words what that criterion covers, without its ID." \
  "backtick|Run \`wf check-review\` again.|In short bullet has a backtick. Fix: write the command or name as plain text, without backticks."; do
  IFS='|' read -r name line msg <<<"$row"
  review '- Verdict: fail.' "$line"
  n=$(grep -nxF -- "$line" "$F" | head -n 1 | cut -d: -f1)
  out=$("$wf" check-review "$F" 2>&1); rc=$?
  want="$F:$n: $msg"
  [ $rc = 1 ] && [ "$out" = "$want" ] || bad "US-1.AC1 [plain line, $name] exit $rc, got:
$out
want:
$want"
done

[ $fail = 1 ] || echo "OK in-short-plain-lines-test"
exit $fail
