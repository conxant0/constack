#!/usr/bin/env bash
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

s=$d/scope; mkdir -p "$s/docs/work/x"; git -C "$s" init -q -b main; git -C "$s" config user.email t@t; git -C "$s" config user.name t
echo a > "$s/README"; git -C "$s" add README; git -C "$s" commit -qm base; git -C "$s" checkout -qb feature/x
f=$s/docs/work/x/index.md
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n' > "$f"
echo a > "$s/a.sh"; printf '.venv\n' > "$s/.worktreeinclude"
git -C "$s" add docs a.sh .worktreeinclude; git -C "$s" commit -qm work
out=$("$wf" scope "$f" 2>&1); rc=$?
[ "$rc" = 0 ] && [ -z "$out" ] || { printf 'FAIL US-1.AC8 root .worktreeinclude: exit %s, got:\n%s\nwant exit 0, no output\n' "$rc" "$out"; fail=1; }

mkdir -p "$s/sub"; echo b > "$s/b.sh"; printf '.venv\n' > "$s/sub/.worktreeinclude"
git -C "$s" add b.sh sub; git -C "$s" commit -qm more
want="b.sh: changed, but no part lists it after files: in $f. Fix: add it after files: on the line of the part that changes it, or revert the change.
sub/.worktreeinclude: changed, but no part lists it after files: in $f. Fix: add it after files: on the line of the part that changes it, or revert the change."
out=$("$wf" scope "$f" 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL US-1.AC8 b.sh and sub/.worktreeinclude: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }

[ $fail = 0 ] && echo "OK scope-worktreeinclude-test"; exit $fail
