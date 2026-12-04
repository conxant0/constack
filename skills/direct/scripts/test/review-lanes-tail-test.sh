#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL review-lanes-tail-test: $*"; fail=1; }
s=$(cd "$(dirname "$0")/.." && pwd)
export TMPDIR=$d/tmp; mkdir -p "$TMPDIR"
export HOME=$d/home; mkdir -p "$HOME"

r=$d/r; mkdir -p "$r/docs/work/f"
git -C "$r" init -q; git -C "$r" config user.email t@t; git -C "$r" config user.name t
echo 'Test command: `echo "FAILED known"; seq 1 30; false`' > "$r/docs/work/f/index.md"
git -C "$r" add -A; git -C "$r" commit -qm init
out=$("$s/review-lanes" "$r/docs/work/f/index.md" "$(git -C "$r" rev-parse HEAD)"); rc=$?
[ $rc = 1 ] || bad "exit $rc, want 1"
want=$(printf '  FAILED known\n'; seq 11 30 | sed 's/^/  /')
for l in full clean; do
  body=$(awk -v l="$l:" '/^LANE /{on=($2==l); next} on' <<<"$out")
  [ "$body" = "$want" ] || bad "$l lane body is not the FAILED line then lines 11 to 30: $body"
done

[ $fail = 0 ] && echo "OK review-lanes-tail-test"; exit $fail
