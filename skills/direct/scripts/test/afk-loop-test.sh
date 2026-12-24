#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-fixture.sh"
export HOME=$d CALLS=$d/calls WF=$s/wf AFK_TTY=$d/tty
export PATH=$d/bin:$PATH
idx=docs/work/x/index.md spec=docs/work/x/spec.md
mkdir -p "$d/bin"; printf '#!/bin/sh\n' > "$d/bin/osascript"
cat > "$d/bin/claude" <<'C'
#!/usr/bin/env bash
idx=docs/work/x/index.md review=docs/work/x/review.md
git merge-base --is-ancestor "${TIP:-HEAD}" HEAD && has=yes || has=no
echo "$* | base merged: $has" >> "$CALLS"
pass() { printf 'Verdict: PASS\nSpec: docs/work/x/spec.md\nRange: origin/main...%s\n\n## OPEN\n\n%s\n' "$(git rev-parse HEAD)" "$1" > $review; }
[ -e $idx ] || [ "$MODE" = stuck ] || MODE=newidx
case "$MODE $2" in
  newidx*) echo '| P1 | a | none | done abc1234 |' > $idx ;;
  stuck*) ;;
  block*/direct*) "$WF" set $idx "$("$WF" frontier $idx | head -1)" "blocked: ask-user: q" ;;
  *"/direct"*) "$WF" done $idx "$("$WF" frontier $idx | head -1)" HEAD ;;
  badpass*) pass 'q?' ;;
  *) if grep -q F01 $idx; then pass none; else
       echo "Verdict: FAIL" > $review; echo '| F01 | fix | none | todo |' >> $idx
     fi ;;
esac > /dev/null
git add -A; git commit -qm session
echo '{"result":"ok","session_id":"none"}'
C
chmod +x "$d/bin/"*

feature() { # feature [<index row>...]
  rm -rf "$d/r" "$CALLS" "$AFK_TTY"; repo "$d/r" b; cd "$d/r" || exit 1
  mkdir -p docs/work/x; printf 'Base: origin/main\n' > $spec
  [ $# = 0 ] || { echo 'Base: origin/main'; echo; printf '%s\n' "$@"; } > $idx
  save . init
}
two=('| T01 | a | none | todo |' '| T02 | b | T01 | todo |')
afk() { # afk <name> <MODE> <exit> <output substring>
  out=$(MODE=$2 "$s/afk-loop" $idx 2>&1); rc=$?
  [ $rc = "$3" ] && grep -qF -- "$4" <<<"$out" || bad "$1: exit $rc, want $3 and '$4': $out"
}
every_call() { ! grep -vq -- "$1" "$CALLS" || bad "a session ran without '$1': $(head -1 "$CALLS")"; }
first_is_direct() { grep -m1 '' "$CALLS" | grep -q -- "^-p /direct $spec AFK " || bad "$1: first session: $(head -1 "$CALLS")"; }

feature "${two[@]}"; afk "a failed review is fixed and reviewed again" ok 0 "afk-loop: PASS"
first_is_direct "parts to do"
same "session order" "$(sed -E 's#^-p (/[a-z-]+).*#\1#' "$CALLS" | tr '\n' ' ')" "/direct /direct /final-review /direct /final-review "
every_call '--disallowedTools AskUserQuestion --output-format'
every_call '--model opus'
every_call '--strict-mcp-config'

feature "${two[@]}"; afk "a blocked part stops the loop" block 1 "afk-loop: blocked: T01 blocked: ask-user: q"
grep -qF "Fix: resolve the blocked part in $idx" <<<"$out" || bad "blocked: no Fix: $out"
for want in 'AFK r running [1] /direct' 'AFK r BLOCKED'; do
  grep -qF "$want" "$AFK_TTY" || bad "pane title missing '$want': $(tr -d '\033\007' < "$AFK_TTY")"
done
feature "${two[@]}"; afk "a PASS that check-review refuses stops the loop" badpass 1 "afk-loop: review.md says PASS but wf check-review disagrees: docs/work/x/review.md:7: OPEN is not none"

mkdir -p "$d/.claude/checks"; printf '# paid\nmcp__paid-a\n\nmcp__paid-b  # by hand\n' > "$d/.claude/checks/afk-disallowed-tools"
feature "${two[@]}"; AFK_MODEL=sonnet afk "no progress stops the loop" stuck 1 "afk-loop: build made no progress"
every_call '--model sonnet'
every_call '--disallowedTools mcp__paid-a mcp__paid-b AskUserQuestion --output-format'
rm "$d/.claude/checks/afk-disallowed-tools"

feature '| T01 | a | none | done abc1234 |' '| T02 | b | T01 | doing |'
afk "a part left doing by a crashed session" stuck 1 "afk-loop: build made no progress"
first_is_direct "only a doing row left"

feature; afk "no index yet" ok 0 "afk-loop: PASS"
first_is_direct "no index yet"
grep -q -- "-p /final-review $spec AFK" "$CALLS" || bad "no review round after /direct wrote the index"
feature; afk "/direct leaves no index" stuck 1 "/direct wrote no index"

base_moves() { # base_moves <a.sh on origin/main>: a failed review, then origin/main moves
  feature '| P1 | a | none | done abc1234 |' '| F01 | fix | none | todo |'
  git update-ref refs/remotes/origin/main HEAD
  rm -rf "$d/o.git"; git clone -q --bare . "$d/o.git"; git -C "$d/o.git" branch -q main b; git remote add origin "$d/o.git"
  echo branch > a.sh; save . build
  printf 'Verdict: FAIL\nRange: origin/main...%s\n' "$(git rev-parse HEAD)" > docs/work/x/review.md; save . review
  rm -rf "$d/seed"; git clone -q -b main "$d/o.git" "$d/seed"; git -C "$d/seed" config user.email t@t; git -C "$d/seed" config user.name t
  echo "$1" > "$d/seed/${2:-a.sh}"; save "$d/seed" moved; git -C "$d/seed" push -q origin main
  TIP=$(git -C "$d/seed" rev-parse HEAD); export TIP
}
base_moves new other.sh; afk "base moved" ok 0 "afk-loop: PASS"
every_call 'base merged: yes'
grep -q -- "-p /final-review $spec AFK FULL " "$CALLS" || bad "the review after a base move was not FULL: $(cat "$CALLS")"
base_moves conflicting; afk "base merge conflicts" ok 1 'Fix: run git merge origin/main, resolve the conflicts, commit, then run afk-loop again.'
[ ! -e "$CALLS" ] || bad "a session ran after a conflicting merge: $(cat "$CALLS")"
same "tree after a conflicting merge" "$(git status --porcelain)" ""

exit $fail
