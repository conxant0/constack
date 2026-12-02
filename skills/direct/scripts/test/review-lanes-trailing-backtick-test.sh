#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL review-lanes-trailing-backtick-test: $*"; fail=1; }
s=$(cd "$(dirname "$0")/.." && pwd)
export TMPDIR=$d/tmp; mkdir -p "$TMPDIR"
export HOME=$d/home; mkdir -p "$HOME"
r=$d/r; mkdir -p "$r/docs/work/f"; git -C "$r" init -q; git -C "$r" config user.email t@t; git -C "$r" config user.name t
echo "echo ran >> '$d/ran'" > "$r/run.sh"
idx=$r/docs/work/f/index.md
printf '# F: build index\n\nBase: HEAD\nTest command: `bash run.sh` see `notes`\n' > "$idx"
git -C "$r" add -A; git -C "$r" commit -qm init
out=$("$s/review-lanes" "$idx" HEAD 2>&1); rc=$?
[ "$rc" = 2 ] || bad "US-1.AC1 exit $rc, want 2 for a note that ends in a backtick: $out"
[ ! -e "$d/ran" ] || bad "US-1.AC1 the suite ran"
case $out in *"$idx"*"Fix:"*"keep only the command on that line"*) ;; *) bad "US-1.AC1 no Fix: line naming the index $idx: $out" ;; esac
[ $fail = 0 ] && echo "OK review-lanes-trailing-backtick-test"; exit $fail
