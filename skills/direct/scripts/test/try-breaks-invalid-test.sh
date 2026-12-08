#!/usr/bin/env bash
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
TOOLFIX='Fix: in skills/direct/scripts/try-breaks, tell a patch git cannot read apart from an empty one, and check for a git repo after the usage check.'
want() {
  [ "$rc" = "$2" ] && [ "$out" = "$3" ] || { printf 'FAIL AC9: %s, got exit %s:\n%s\nwant (exit %s):\n%s\n%s\n' "$1" "$rc" "$out" "$2" "$3" "$TOOLFIX"; fail=1; }
}
mkdir "$d/repo" "$d/outside"
cd "$d/repo" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
echo v=1 > app.txt; git add -A && git commit -qm base
echo v=2 > app.txt; git diff -- app.txt > good.diff; git checkout -q -- app.txt
head -n 6 good.diff > cut.diff
printf 'I changed LIMIT to 4 in app.txt.\n' > prose.diff
printf '  \n\n\t\n' > blank.diff
git add -A && git commit -qm patches
INVALID='the patch is not a valid diff. Fix: save the break again with git diff --output=<patch> -- <the files you changed>, and do not edit the patch file by hand.'
EMPTY='the patch is empty. Fix: make the break first, then save it with git diff --output=<patch> -- <the files you changed> before you restore them.'
out=$("$tool" true cut.diff prose.diff blank.diff good.diff 2>/dev/null); rc=$?
want "a cut-off diff and prose are not valid diffs, a blank file is empty" 2 "FAIL cut.diff: $INVALID
FAIL prose.diff: $INVALID
FAIL blank.diff: $EMPTY"
echo v=3 > app.txt
out=$("$tool" true prose.diff 2>/dev/null); rc=$?
want "a prose patch beside an uncommitted change is still not a valid diff" 2 "FAIL prose.diff: $INVALID"
git checkout -q -- app.txt
[ -z "$(git status --short)" ] || { echo "FAIL AC9: tree not clean"; fail=1; }
cd "$d/outside"
export GIT_CEILING_DIRECTORIES=$d
out=$("$tool" true "$d/repo/good.diff" 2>/dev/null); rc=$?
want "run outside a git repo" 2 "FAIL try-breaks: not in a git repo. Fix: cd into the repo the patches were made in, then re-run."
out=$("$tool" true 2>/dev/null); rc=$?
want "outside a git repo the usage check comes first" 2 'usage: try-breaks "<test command>" <patch>... Fix: pass the test command as one quoted argument, then at least one patch file.'
[ $fail = 0 ] && echo "OK try-breaks-invalid-test"
exit $fail
