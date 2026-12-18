#!/usr/bin/env bash
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0

r=$d/repo; mkdir -p "$r"; git -C "$r" init -q -b main; git -C "$r" config user.email t@t; git -C "$r" config user.name t
echo hi > "$r/a.txt"; git -C "$r" add -A; git -C "$r" commit -qm init

# suite --cmd works without index.md
out=$(cd "$r" && "$here/suite" --cmd "test -f a.txt && echo suite-ok" 2>&1); rc=$?
[ "$rc" = 0 ] && grep -qF "suite-ok" <<<"$out" || { echo "FAIL suite --cmd: rc=$rc out=$out"; fail=1; }

# review-lanes --cmd works without index.md
out=$(cd "$r" && "$here/review-lanes" --cmd "test -f a.txt" main 2>&1); rc=$?
[ "$rc" = 0 ] && grep -q '^LANE clean: PASS' <<<"$out" || { echo "FAIL review-lanes --cmd: rc=$rc out=$out"; fail=1; }

# empty --cmd fails with Fix:
out=$(cd "$r" && "$here/suite" --cmd "" 2>&1); rc=$?
[ "$rc" = 2 ] && grep -qF "Fix:" <<<"$out" || { echo "FAIL empty --cmd: rc=$rc out=$out"; fail=1; }

[ $fail = 0 ] && echo "OK suite-cmd-test"; exit $fail
