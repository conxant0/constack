#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
s=$(cd "$(dirname "$0")/.." && pwd)
r=$d/r; mkdir -p "$r/docs/work/f"; git -C "$r" init -q; git -C "$r" config user.email t@t; git -C "$r" config user.name t
printf '# F: build index\n\nBase: HEAD\n' > "$r/docs/work/f/index.md"
git -C "$r" add -A; git -C "$r" commit -qm init
out=$("$s/review-lanes" "$r/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 2 ] || { echo "FAIL US-6.AC5 exit $rc, want 2: $out"; fail=1; }
case $out in *"Fix:"*"skills/direct/assets/index-template.md"*) ;; *) echo "FAIL US-6.AC5 Fix: does not name skills/direct/assets/index-template.md: $out"; fail=1 ;; esac
case $out in *slice*) echo "FAIL US-6.AC5 the line holds the word slice: $out"; fail=1 ;; esac
[ $fail = 0 ] && echo "OK review-lanes-no-test-command-test"; exit $fail
