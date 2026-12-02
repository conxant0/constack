#!/usr/bin/env bash
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$(dirname "$0")/lib-fixture.sh"
fail=0
bad() { echo "FAIL review-md-filter-test: $*"; fail=1; }

R=$d/r
fx_repo "$R"
S=docs/work/f/spec.md
V=$R/docs/work/f/review.md
fx_commit "$R" spec "$S" '- US-1.AC1: Given a, when b, then c' >/dev/null

review_at() {
  { echo 'Verdict: PASS'; echo "Spec: $S"; echo "Range: $1...$1"
    echo; echo '## Acceptance criteria'; echo '| AC | Test | Test checks the AC | Note |'; echo '| US-1.AC1 | t | yes | |'
    echo; echo '## Fix lines'; echo 'none'
    echo; echo '## OPEN'; echo 'none'
  } > "$V"
}
only_change() {
  end=$(git -C "$R" rev-parse HEAD)
  review_at "$end"
  fx_commit "$R" "change $1" "$1" "changed $1" >/dev/null
  out=$("$wf" check-review "$V" 2>&1); rc=$?
}

for p in skills/x/SKILL.md skills/x/references/helper.md CLAUDE.md .claude/rules/style.md skills/x/MYREADME.md; do
  only_change "$p"
  want="$V:3: $p changed since the Range end ${end:0:9}. Fix: re-run /final-review $S (a delta run covers only these)."
  [ "$rc" = 1 ] || bad "US-1.AC1 $p: exit $rc, want 1"
  [ "$out" = "$want" ] || bad "US-1.AC1 $p: got: $out; want: $want"
done

for p in docs/guide.md skills/x/docs/notes.md README.md TODOS.md DECISIONS.md CHANGELOG.md skills/x/README.md; do
  only_change "$p"
  [ "$rc" = 0 ] || bad "US-1.AC2 $p: exit $rc, want 0"
  [ -z "$out" ] || bad "US-1.AC2 $p: printed: $out"
done

[ $fail = 0 ] && echo "OK review-md-filter-test"
exit $fail
