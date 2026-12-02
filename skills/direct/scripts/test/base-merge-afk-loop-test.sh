#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
mkdir -p "$d/bin"; printf '#!/bin/sh\n' > "$d/bin/osascript"
cat > "$d/bin/claude" <<'C'
#!/usr/bin/env bash
idx=docs/work/x/index.md
if git merge-base --is-ancestor "$TIP" HEAD 2>/dev/null; then has=yes; else has=no; fi
printf '%s | base merged: %s\n' "$*" "$has" >> "$CALLS"
case "$2" in
  "/direct"*) t=$("$WF" frontier $idx | head -1); "$WF" done $idx "$t" "$(git rev-parse HEAD)" >/dev/null ;;
  "/final-review"*)
    printf 'Verdict: PASS\nSpec: docs/work/x/spec.md\nRange: origin/main...%s\n\n## OPEN\n\nnone\n' "$(git rev-parse HEAD)" > docs/work/x/review.md
    git add -A; git commit -qm review ;;
esac
echo '{"result":"ok","session_id":"none"}'
C
chmod +x "$d/bin/"*
export CALLS=$d/calls WF=$s/wf

setup() { # setup <line 1 of a.sh on the branch>: origin/main moves 2 commits after the branch's FAIL review
  rm -rf "$d/o.git" "$d/seed" "$d/r" "$CALLS"
  git init -q --bare -b main "$d/o.git"
  git init -q -b main "$d/seed"; cd "$d/seed" || exit 1
  git config user.email t@t; git config user.name t
  mkdir -p docs/work/x; echo spec > docs/work/x/spec.md; echo one > a.sh
  git add -A; git commit -qm init; git remote add origin "$d/o.git"; git push -q origin main
  git clone -q "$d/o.git" "$d/r"; cd "$d/r" || exit 1
  git config user.email t@t; git config user.name t; git checkout -q -b b
  printf '%s\n' "$1" > a.sh
  printf '# X\n\nBranch: b\nBase: origin/main\nTest command: `true`\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | done abc1234 |\n| F01 | fix | none | todo |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n- F01: US-1.AC1; files: a.sh\n\n## Rulings\n' > docs/work/x/index.md
  git add -A; git commit -qm build
  printf 'Verdict: FAIL\nSpec: docs/work/x/spec.md\nRange: origin/main...%s\n' "$(git rev-parse HEAD)" > docs/work/x/review.md
  git add -A; git commit -qm review
  cd "$d/seed" || exit 1
  echo m1 > m1.txt; git add -A; git commit -qm m1
  echo "$2" > a.sh; echo m2 > m2.txt; git add -A; git commit -qm m2; git push -q origin main
  TIP=$(git rev-parse HEAD); export TIP
  cd "$d/r" || exit 1
}
run() { out=$(PATH=$d/bin:$PATH HOME=$d "$s/afk-loop" docs/work/x/index.md 2>&1); rc=$?; }

setup branch one; run
first=$(head -1 "$CALLS" 2>/dev/null)
case $first in *"base merged: yes") ;; *)
  echo "FAIL US-1.AC1: the round's first session started before HEAD contained origin/main: ${first:-no session}"
  echo "Fix: in afk-loop, fetch Base's remote and git merge --no-ff --no-edit <Base> at the top of every round, before any session."
  printf '%s\n' "$out"; fail=1 ;; esac
grep -q -- '-p /final-review docs/work/x/spec.md AFK FULL ' "$CALLS" 2>/dev/null || {
  echo "FAIL US-1.AC1: the round's review was not called with FULL after Base moved: $(grep -- /final-review "$CALLS" 2>/dev/null)"
  echo "Fix: in afk-loop, pass FULL to /final-review when git merge-base <Base> HEAD differs from git merge-base <Base> <the previous review's Range end>."
  fail=1; }

setup branch main; run
want='Fix: run git merge origin/main, resolve the conflicts, commit, then run afk-loop again.'
if [ $rc != 1 ] || [ -s "$CALLS" ] || [ -n "$(git status --porcelain)" ] || ! grep -qxF "$want" <<<"$out"; then
  echo "FAIL US-1.AC2: a Base merge that conflicts: exit $rc, sessions: $(wc -l < "$CALLS" 2>/dev/null || echo 0), status: $(git status --porcelain | tr '\n' ' ')"
  echo "Fix: in afk-loop, on a failed merge run git merge --abort, notify, print '$want' and exit 1 before any session."
  printf '%s\n' "$out"; fail=1
fi

[ $fail = 0 ] && echo "OK base-merge-afk-loop-test"; exit $fail
