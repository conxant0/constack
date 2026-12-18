#!/usr/bin/env bash
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

v=$d/venv; mkdir -p "$v/.venv"; git -C "$v" init -q -b feature/x; git -C "$v" config user.email t@t; git -C "$v" config user.name t
printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: main\nDate: 2026-11-30\n\n## User stories\n\n### US-1 One\n\n- US-1.AC1: Given a, when b, then c.\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n' > "$v/spec.md"
echo x > "$v/.venv/x"; printf '.venv/\n' > "$v/.gitignore"; printf 'node_modules/\n' > "$v/.worktreeinclude"
git -C "$v" add spec.md .gitignore .worktreeinclude; git -C "$v" commit -qm init
"$wf" check-spec "$v/spec.md" >/dev/null || { echo "FAIL fixture spec fails wf check-spec"; fail=1; }
vroot=$(git -C "$v" rev-parse --show-toplevel)
want="$vroot/.worktreeinclude: add .venv/ (ignored, so new worktrees lack it). Fix: add the line .venv/ to .worktreeinclude, commit, re-run."
out=$("$wf" gate "$v/spec.md" --direct 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL .venv not listed: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }
printf '.venv\n' >> "$v/.worktreeinclude"; git -C "$v" commit -qam 'list .venv'
out=$("$wf" gate "$v/spec.md" --direct 2>&1); rc=$?
[ "$rc" = 0 ] && [ -z "$out" ] || { printf 'FAIL .venv listed: exit %s, got:\n%s\n' "$rc" "$out"; fail=1; }

g=$d/final; x=$g/docs/work/x; mkdir -p "$x"; git -C "$g" init -q -b feature/x; git -C "$g" config user.email t@t; git -C "$g" config user.name t
printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: main\n' > "$x/spec.md"
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | todo |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n' > "$x/index.md"
git -C "$g" add docs; git -C "$g" commit -qm plan
want="$x/index.md:1: not every part is done. Fix: run /direct docs/work/x/spec.md to build the parts still to do, then /final-review docs/work/x/spec.md."
out=$("$wf" gate "$x/spec.md" --final 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL todo part: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | done abc12345 |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n' > "$x/index.md"
git -C "$g" commit -qam 'P1 done'
out=$("$wf" gate "$x/spec.md" --final 2>&1); rc=$?
[ "$rc" = 0 ] && [ -z "$out" ] || { printf 'FAIL every part done: exit %s, got:\n%s\n' "$rc" "$out"; fail=1; }

# solo spec with no index.md passes gate --final
rm -f "$x/index.md"; git -C "$g" commit -qam 'no index'
out=$("$wf" gate "$x/spec.md" --final 2>&1); rc=$?
[ "$rc" = 0 ] && [ -z "$out" ] || { printf 'FAIL solo spec without index.md: exit %s, got:\n%s\n' "$rc" "$out"; fail=1; }

[ $fail = 0 ] && echo "OK drop-build-wf-test"; exit $fail
