#!/usr/bin/env bash
# update-constack-test.sh: runs hooks/update-constack.sh and the settings.example.json startup command
# against throwaway clones and a throwaway HOME. Prints FAIL lines, exit 1 on any.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
f() { echo "FAIL $*"; fail=1; }
export HOME=$d/home GIT_CONFIG_NOSYSTEM=1; mkdir -p "$HOME/.claude/hooks" "$d/bin"
git config --global user.name t; git config --global user.email t@t
git config --global init.defaultBranch main
printf '#!/bin/sh\ntouch %s/skillshare-ran\n' "$d" > "$d/bin/skillshare"; chmod +x "$d/bin/skillshare"
export PATH=$d/bin:$PATH
hook=$repo/hooks/update-constack.sh

# mk <name> [<default branch>]: a bare origin with one commit, cloned to $d/<name>
mk() {
  local b=${2:-main} src=$d/$1.src
  git init -q -b "$b" "$src"; echo a > "$src/a"; git -C "$src" add a; git -C "$src" commit -q -m a
  git clone -q --bare "$src" "$d/$1.git"; git clone -q "$d/$1.git" "$d/$1"
}
push_new() { # push_new <name> <file>: a new commit on origin's default branch adding <file>
  echo x > "$d/$1.src/$2"; git -C "$d/$1.src" add "$2"; git -C "$d/$1.src" commit -q -m "$2"
  git -C "$d/$1.src" push -q "$d/$1.git" HEAD
}
run() { out=$(CONSTACK_REPOS=$1 bash "$hook" 2>&1); rc=$?; }
msg() { jq -r '.systemMessage // empty' <<<"$out" 2>/dev/null; }

# on main and behind: the update applies, nothing is printed, skillshare syncs
mk ok; push_new ok b; run "$d/ok"
[ $rc = 0 ] || f "ok: exit $rc"
[ -z "$out" ] || f "ok: printed: $out"
[ "$(git -C "$d/ok" rev-parse HEAD)" = "$(git -C "$d/ok.git" rev-parse main)" ] || f "ok: main not updated"
[ -e "$d/skillshare-ran" ] || f "ok: skillshare sync did not run"

# a skill in the checkout that is not installed: warned until it is
mk skills; mkdir -p "$d/skills.src/skills/new"; push_new skills skills/new/SKILL.md; run "$d/skills"
grep -qF "$d/skills has skills that are not installed: new. Fix: run $d/skills/install.sh." <<<"$(msg)" || f "new skill: no warning: $out"
mkdir -p "$HOME/.claude/skills"; ln -s "$d/skills/skills/new" "$HOME/.claude/skills/new"; run "$d/skills"
[ -z "$out" ] || f "installed skill: printed: $out"

# on a feature branch: warned with the branch and a Fix, exit 0
mk feat; git -C "$d/feat" checkout -q -b feature/x; run "$d/feat"
[ $rc = 0 ] || f "feat: exit $rc"
m=$(msg)
grep -qF "$d/feat is on feature/x, not main" <<<"$m" || f "feat: no branch warning: $out"
grep -qF "Fix: push or park the work on feature/x, then git -C $d/feat checkout main && git -C $d/feat pull --ff-only. Change constack in a worktree" <<<"$m" || f "feat: no Fix line: $out"
[ "$(jq -r '.hookSpecificOutput.additionalContext' <<<"$out" 2>/dev/null)" = "$m" ] || f "feat: additionalContext does not match systemMessage: $out"

# a detached HEAD is warned too
mk det; git -C "$d/det" checkout -q --detach; run "$d/det"
grep -qF "$d/det is on a detached HEAD, not main" <<<"$(msg)" || f "detached: no warning: $out"

# on main, update refused by an untracked file origin now tracks: warned with git's reason and a Fix
mk blocked; push_new blocked skill.md; echo local > "$d/blocked/skill.md"; run "$d/blocked"
[ $rc = 0 ] || f "blocked: exit $rc"
m=$(msg)
grep -qF "$d/blocked is 1 commit behind origin/main" <<<"$m" || f "blocked: no behind warning: $out"
grep -qF "untracked" <<<"$m" || f "blocked: git's reason missing: $out"
grep -qF "Fix: git -C $d/blocked pull --ff-only, and clear what it refuses on (move an untracked file aside, put local commits on a branch)." <<<"$m" || f "blocked: no Fix line: $out"

# on main with a commit origin does not have: warned
mk ahead; echo y > "$d/ahead/y"; git -C "$d/ahead" add y; git -C "$d/ahead" commit -q -m y; run "$d/ahead"
grep -qF "$d/ahead is 1 commit ahead of origin/main" <<<"$(msg)" || f "ahead: no warning: $out"

# a default branch other than main is the one expected
mk trunk trunk; run "$d/trunk"
[ -z "$out" ] || f "trunk: printed: $out"

# a missing folder is skipped; two folders give one message naming only the bad one
run "$d/nope:$d/ok:$d/feat"
[ $rc = 0 ] || f "list: exit $rc"
m=$(msg)
grep -qF "$d/feat is on feature/x" <<<"$m" || f "list: feat not warned: $out"
grep -qF "$d/ok " <<<"$m" && f "list: ok warned: $out"
grep -qF "$d/nope" <<<"$m" && f "list: missing folder warned: $out"

# settings.example.json: with the hook linked it runs it; with the link dangling it warns with a Fix
cmd=$(jq -r '.hooks.SessionStart[].hooks[].command | select(contains("update-constack"))' "$repo/settings.example.json")
[ -n "$cmd" ] || f "settings: no startup command runs update-constack.sh"
ln -s "$hook" "$HOME/.claude/hooks/update-constack.sh"
out=$(CONSTACK_REPOS=$d/feat bash -c "$cmd" 2>&1)
grep -qF "$d/feat is on feature/x" <<<"$(msg)" || f "settings linked: hook did not run: $out"
rm "$HOME/.claude/hooks/update-constack.sh"; ln -s "$d/gone.sh" "$HOME/.claude/hooks/update-constack.sh"
out=$(bash -c "$cmd" 2>&1); rc=$?
[ $rc = 0 ] || f "settings dangling: exit $rc"
grep -qF "Fix: git -C ~/Developer/constack checkout main && git -C ~/Developer/constack pull --ff-only, then run ./install.sh there." <<<"$(msg)" || f "settings dangling: no Fix line: $out"

exit $fail
