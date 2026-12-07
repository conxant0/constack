#!/usr/bin/env bash
# git-hooks-test.sh: runs git-hooks/ against throwaway repos and a throwaway HOME. Prints FAIL lines, exit 1 on any.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
f() { echo "FAIL $*"; fail=1; }
export HOME=$d/home GIT_CONFIG_NOSYSTEM=1; mkdir -p "$HOME"
git config --global core.hooksPath "$repo/git-hooks"
git config --global user.name t; git config --global user.email t@t
git config --global init.defaultBranch main

r=$d/r; git init -q "$r"; cd "$r"
commit() { echo x >> f; git add f; out=$(git commit -q -m "$1" 2>&1); rc=$?; }

# a Claude Co-Authored-By line is blocked with a Fix
commit $'subject\n\nCo-Authored-By: Claude <noreply@anthropic.com>'
[ $rc != 0 ] || f "claude trailer: commit went through"
grep -qF "Fix: delete that line from the message and run the same git commit again." <<<"$out" || f "claude trailer: no Fix line: $out"
commit $'subject\n\nco-authored-by: Someone <x@anthropic.com>'
[ $rc != 0 ] || f "lowercase anthropic trailer: commit went through"

# a plain message and a human co-author pass
commit "plain"; [ $rc = 0 ] || f "plain: blocked: $out"
commit $'subject\n\nCo-Authored-By: Pat Doe <pat@example.com>'; [ $rc = 0 ] || f "human co-author: blocked: $out"

# the repo's own .git/hooks still run, with arguments and stdin
printf '#!/bin/sh\necho own-commit-msg >&2\nexit 1\n' > .git/hooks/commit-msg; chmod +x .git/hooks/commit-msg
commit "plain2"; [ $rc != 0 ] && grep -q own-commit-msg <<<"$out" || f "own commit-msg did not run: $out"
rm .git/hooks/commit-msg
printf '#!/bin/sh\necho "args=$1 stdin=$(cat)" > %s/pushed\nexit 0\n' "$d" > .git/hooks/pre-push; chmod +x .git/hooks/pre-push
git init -q --bare "$d/remote.git"; git remote add origin "$d/remote.git"
git push -q origin main 2>/dev/null || f "push failed"
grep -q '^args=origin stdin=refs/heads/main ' "$d/pushed" 2>/dev/null || f "own pre-push did not get args and stdin: $(cat "$d/pushed" 2>&1)"

# inside a worktree, the main repo's hooks are found
git worktree add -q "$d/wt" -b wt; cd "$d/wt"
printf '#!/bin/sh\nexit 1\n' > "$r/.git/hooks/pre-commit"; chmod +x "$r/.git/hooks/pre-commit"
commit "in worktree"; [ $rc != 0 ] || f "worktree: main repo's pre-commit did not run"

# home folder paths are built from parts so this file holds none itself
U=/Users H=/home
fresh() { git init -q "$d/$1"; cd "$d/$1"; }
try() { out=$(git commit -q -m "$1" 2>&1); rc=$?; }

# a staged added line holding a personal home folder path is blocked, naming file:line, with a Fix
fresh p1
printf 'a\nb\nsee %s/pat/notes.md\n' "$U" > n.md; printf '%s/sam/x\n' "$H" > a.txt; git add n.md a.txt
try paths; [ $rc != 0 ] || f "home path: commit went through"
for w in "  n.md:3" "  a.txt:1" '  Fix: write a repo-relative path or $HOME instead; use git commit --no-verify only for a file that must hold one.'; do
  grep -qxF -- "$w" <<<"$out" || f "home path: no line '$w' in: $out"; done

# a placeholder name, a web address and a removed home folder line pass
fresh p2
printf '%s/pat/old\n' "$U" > old.txt; git add old.txt; git commit -q --no-verify -m seed
git rm -q old.txt
printf 'use %s/<user>/ here\nsee https://example.com%s/page/\n' "$H" "$H" > ok.md; git add ok.md
try clean; [ $rc = 0 ] || f "no personal path: blocked: $out"

# after the home folder check passes, the repo's own pre-commit still runs
fresh p3
printf '#!/bin/sh\necho own-pre-commit-ran >&2\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit
echo plain > c.txt; git add c.txt
try own; grep -q own-pre-commit-ran <<<"$out" || f "own pre-commit did not run after the path check: $out"

# every hook file links to dispatch
for h in "$repo"/git-hooks/*; do n=$(basename "$h"); [ "$n" = dispatch ] && continue
  [ "$(readlink "$h")" = dispatch ] || f "git-hooks/$n is not a link to dispatch"; done

[ $fail = 0 ] && echo "OK git-hooks-test"; exit $fail
