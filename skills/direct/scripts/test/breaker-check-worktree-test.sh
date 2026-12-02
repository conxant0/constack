#!/usr/bin/env bash
# breaker-check-worktree-test.sh [python]: breaker-check reads the result from the part's worktree, not the index's checkout.
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/breaker-check
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
r=$d/r; wt=$d/wt; B=docs/work/x/breaker/P1
mkdir -p "$r/$B"
git -C "$r" init -q
git -C "$r" config user.email t@t; git -C "$r" config user.name t
printf '# X: build index\n\n## Parts\n\n- P1: US-1.AC1, US-1.AC2; files: app.txt\n' > "$r/docs/work/x/index.md"
# result <dir> <row>...: write and commit the result file in that checkout
result() {
  local dir=$1; shift
  { printf '# P1 breaker\n\n## Acceptance criteria\n\n| AC | Red commit | Test checks the AC | Note |\n|---|---|---|---|\n'; printf '%s\n' "$@"; } > "$dir/$B/result.md"
  git -C "$dir" add -A; git -C "$dir" commit -qm "docs(breaker): P1"
}
result "$r" '| US-1.AC1 | abc | maybe | |'
git -C "$r" worktree add -q -b part "$wt"
result "$wt" '| US-1.AC1 | abc | yes | |' '| US-1.AC2 | def | yes | |'

# US-1.AC3: every row yes in the worktree, while the index's checkout holds a bad grade and a missing row
out=$("$tool" "$wt" "$r/docs/work/x/index.md:P1" 2>&1); rc=$?
[ $rc = 0 ] && [ "$out" = "OK   breaker P1: 2 rows yes" ] || { printf 'FAIL breaker-check US-1.AC3: the result is read from the worktree: exit %s, got:\n%s\nwant (exit 0):\nOK   breaker P1: 2 rows yes\n' "$rc" "$out"; fail=1; }

[ $fail = 0 ] && echo "OK breaker-check-worktree-test"
exit $fail
