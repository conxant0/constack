#!/usr/bin/env bash
# prune-test.sh: runs hooks/prune-merged-worktrees.sh on throwaway repos with a stand-in gh. Prints FAIL lines, exit 1 on any.
set -u
hook=$(cd "$(dirname "$0")/.." && pwd)/hooks/prune-merged-worktrees.sh
d=$(mktemp -d) || exit 1; trap 'rm -rf "$d"' EXIT
fail=0
f() { echo "FAIL $*"; fail=1; }
export HOME=$d/home GIT_CONFIG_NOSYSTEM=1; mkdir -p "$HOME" "$d/bin"
git config --global user.name t; git config --global user.email t@t; git config --global init.defaultBranch main
printf '#!/bin/sh\necho "$@" > %s/asked\ncat %s/merged\n' "$d" "$d" > "$d/bin/gh"; chmod +x "$d/bin/gh"; export PATH=$d/bin:$PATH
printf 'clean\ndirty\n' > "$d/merged"

r=$d/r; git init -q "$r"; cd "$r" || exit 1
git commit -q --allow-empty -m a; git remote add origin https://github.com/x/y.git
git update-ref refs/remotes/origin/main HEAD; git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
for b in clean dirty open; do git worktree add -q "$d/$b" -b "$b"; done
echo unsaved > "$d/dirty/work.txt"

out=$(DRY_RUN=1 bash "$hook")
[ -d "$d/clean" ] || f "a dry run removed a worktree"
grep -q 'dry run.*clean' <<<"$out" || f "the dry run did not name the merged worktree: $out"

out=$(bash "$hook")
[ ! -d "$d/clean" ] || f "a merged, clean worktree is still there: $out"
[ -f "$d/dirty/work.txt" ] || f "unsaved work was deleted"
grep -q 'Kept.*dirty' <<<"$out" || f "the kept worktree was not reported: $out"
[ -d "$d/open" ] || f "a worktree whose branch is not merged was removed"
grep -q -- '--base main ' "$d/asked" || f "did not ask about origin's default branch: $(cat "$d/asked")"

git config constack.base staging; bash "$hook" >/dev/null
grep -q -- '--base staging ' "$d/asked" || f "did not ask about constack.base: $(cat "$d/asked")"
exit $fail
