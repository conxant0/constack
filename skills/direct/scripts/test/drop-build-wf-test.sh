#!/usr/bin/env bash
set -u
wf=$(cd "$(dirname "$0")/.." && pwd)/wf
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

v=$d/venv; mkdir -p "$v/.venv"; git -C "$v" init -q -b feature/x; git -C "$v" config user.email t@t; git -C "$v" config user.name t
printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: main\nDate: 2026-11-30\n\n## User stories\n\n### US-1 One\n\n- US-1.AC1: Given a, when b, then c.\n\n## Out of Scope\n\n- y\n\n## Manual check\n\n1. z\n' > "$v/spec.md"
echo x > "$v/.venv/x"; printf '.venv/\n' > "$v/.gitignore"; printf 'node_modules/\n' > "$v/.worktreeinclude"
git -C "$v" add spec.md .gitignore .worktreeinclude; git -C "$v" commit -qm init
"$wf" check-spec "$v/spec.md" >/dev/null || { echo "FAIL US-1.AC4b fixture spec fails wf check-spec: $("$wf" check-spec "$v/spec.md")"; fail=1; }
vroot=$(git -C "$v" rev-parse --show-toplevel)
want="$vroot/.worktreeinclude: add .venv/ (ignored, so new worktrees lack it). Fix: add the line .venv/ to .worktreeinclude, commit, re-run."
out=$("$wf" gate "$v/spec.md" --direct 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL US-1.AC4b .venv not listed: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }
printf '.venv\n' >> "$v/.worktreeinclude"; git -C "$v" commit -qam 'list .venv'
out=$("$wf" gate "$v/spec.md" --direct 2>&1); rc=$?
[ "$rc" = 0 ] && [ -z "$out" ] || { printf 'FAIL US-1.AC4b .venv listed: exit %s, got:\n%s\n' "$rc" "$out"; fail=1; }

s=$d/scope; mkdir -p "$s/docs/work/x"; git -C "$s" init -q -b main; git -C "$s" config user.email t@t; git -C "$s" config user.name t
echo a > "$s/README"; git -C "$s" add README; git -C "$s" commit -qm base; git -C "$s" checkout -qb feature/x
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | doing |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n' > "$s/docs/work/x/index.md"
echo a > "$s/a.sh"; echo b > "$s/b.sh"; git -C "$s" add docs a.sh b.sh; git -C "$s" commit -qm work
want="b.sh: changed, but no part lists it after files: in $s/docs/work/x/index.md. Fix: add it after files: on the line of the part that changes it, or revert the change."
out=$("$wf" scope "$s/docs/work/x/index.md" 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL US-1.AC5 parts index: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }
mkdir -p "$s/docs/work/x/tickets"; printf '# T01 b\n\n## Files\n\n- modify: b.sh\n' > "$s/docs/work/x/tickets/T01-b.md"
git -C "$s" add docs; git -C "$s" commit -qm 'a ticket file'
out=$("$wf" scope "$s/docs/work/x/index.md" 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL US-1.AC5 a ticket file lists b.sh: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }

g=$d/final; x=$g/docs/work/x; mkdir -p "$x/tickets"; git -C "$g" init -q -b feature/x; git -C "$g" config user.email t@t; git -C "$g" config user.name t
printf '# X\n\nStatus: approved\nBranch: feature/x\nBase: main\n' > "$x/spec.md"
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | todo |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n' > "$x/index.md"
printf '# T01 a\n\n## Files\n\n- modify: a.sh\n' > "$x/tickets/T01-a.md"
git -C "$g" add docs; git -C "$g" commit -qm plan
want="$x/index.md:1: not every part is done. Fix: run /direct docs/work/x/spec.md to build the parts still to do, then /final-review docs/work/x/spec.md."
out=$("$wf" gate "$x/spec.md" --final 2>&1); rc=$?
[ "$rc" = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL US-1.AC6 todo part, tickets folder: exit %s, got:\n%s\nwant (exit 1):\n%s\n' "$rc" "$out" "$want"; fail=1; }
printf '# X: build index\n\nSpec: docs/work/x/spec.md\nBranch: feature/x\nBase: main\n\n| Part | Title | Blocked by | Status |\n|---|---|---|---|\n| P1 | a | none | done abc12345 |\n\n## Parts\n\n- P1: US-1.AC1; files: a.sh\n' > "$x/index.md"
git -C "$g" commit -qam 'P1 done'
out=$("$wf" gate "$x/spec.md" --final 2>&1); rc=$?
[ "$rc" = 0 ] && [ -z "$out" ] || { printf 'FAIL US-1.AC6 every part done, tickets folder: exit %s, got:\n%s\n' "$rc" "$out"; fail=1; }

v=$d/review; mkdir -p "$v/docs/work/x"; git -C "$v" init -q -b main; git -C "$v" config user.email t@t; git -C "$v" config user.name t
printf -- '- US-1.AC1: Given a, when b, then c.\n' > "$v/docs/work/x/spec.md"; git -C "$v" add docs; git -C "$v" commit -qm spec
end=$(git -C "$v" rev-parse HEAD); R=$v/docs/work/x/review.md
review() {
  printf '# X: final review\n\nVerdict: %s\nSpec: docs/work/x/spec.md\nRange: main...%s\n\n## Acceptance criteria\n\n| AC | Red commit | Test checks the AC | Note |\n|---|---|---|---|\n| US-1.AC1 | abc | yes | |\n\n## %s\n\n%s\n\n## OPEN\n\nnone\n' "$1" "$end" "$2" "$3" > "$R"
}
rv() {
  local out rc; out=$("$wf" check-review "$R" 2>&1); rc=$?
  [ "$rc" = "$2" ] && [ "$out" = "$3" ] || { printf 'FAIL US-5.AC2 %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$1" "$rc" "$out" "$2" "$3"; fail=1; }
}
review PASS 'Fix lines' 'F01 a: fixes US-1.AC2'
rv "PASS with a fix line" 1 "$R:15: Fix lines is not none, but Verdict is PASS. Fix: set Verdict: FAIL (step 8 builds them), or mark a declined structure finding declined and remove its fix line."
review FAIL 'Fix lines' none
rv "FAIL with nothing to do" 1 "$R:3: Verdict is FAIL, but Fix lines and OPEN are both none. Fix: list the F lines step 8 writes, or the OPEN items for the user."
review PASS 'Fix tickets' 'F01 a: fixes US-1.AC2'
rv "PASS with only an old Fix tickets heading" 0 ""

[ $fail = 0 ] && echo "OK drop-build-wf-test"; exit $fail
