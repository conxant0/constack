#!/usr/bin/env bash
# US-1.AC5: an empty patch is reported as empty, even beside an uncommitted change in another file.
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/try-breaks
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
cd "$d" && git init -q . && git config user.email t@t && git config user.name t && git config core.hooksPath /dev/null
echo v=1 > app.txt; echo a > other.txt; : > empty.diff; git add -A && git commit -qm base
echo b >> other.txt
out=$("$tool" "true" empty.diff 2>/dev/null); rc=$?
[ $rc = 2 ] && [ "$out" = "FAIL empty.diff: the patch is empty. Fix: make the break first, then save it with git diff --output=<patch> -- <the files you changed> before you restore them." ] || { printf 'FAIL AC5: an empty patch beside an uncommitted file, got exit %s:\n%s\n' "$rc" "$out"; fail=1; }
[ "$(git status --short)" = " M other.txt" ] || { echo "FAIL AC5: git status changed"; fail=1; }
[ $fail = 0 ] && echo "OK try-breaks-empty-test"
exit $fail
