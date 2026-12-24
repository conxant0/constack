#!/usr/bin/env bash
# run-all-test.sh: run-all.sh prints one line per script and fails on a non-zero exit or a SKIP line. Exit 1 on any FAIL.
set -u
repo=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
mkdir -p "$d/test"; cp "$repo"/test/{run-all,lint-portable,lint-skill-paths}.sh "$d/test/"
echo 'echo "FAIL thing broke"; exit 1' > "$d/test/a-test.sh"
echo 'echo "SKIP no tool"' > "$d/test/b-test.sh"
echo 'echo OK' > "$d/test/c-test.sh"
git -C "$d" init -q; git -C "$d" add -A
out=$("$d/test/run-all.sh" 2>&1); rc=$?
want="ok   test/lint-portable.sh
ok   test/lint-skill-paths.sh
FAIL test/a-test.sh: exit 1: FAIL thing broke. Fix: run bash test/a-test.sh and repair what it prints.
FAIL test/b-test.sh: exit 0: SKIP no tool. Fix: run bash test/b-test.sh and repair what it prints.
ok   test/c-test.sh"
[ $rc = 1 ] && [ "$out" = "$want" ] || { printf 'FAIL run-all lines: exit %s, got:\n%s\nwant:\n%s\n' "$rc" "$out" "$want"; fail=1; }
rm "$d"/test/[ab]-test.sh
out=$("$d/test/run-all.sh" 2>&1) || { printf 'FAIL run-all clean:\n%s\n' "$out"; fail=1; }
exit $fail
