#!/usr/bin/env bash
# breaker-check-test.sh [python]: breaker-check against a fixture repo whose part P1 has a breaker result.
set -u
tool=$(cd "$(dirname "$0")/.." && pwd)/breaker-check
. "$(dirname "$0")/lib-fixture.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
r=$d/r; B=docs/work/x/breaker/P1; RES=$r/$B/result.md
mkdir -p "$r/tests" "$r/docs/work/x"
git -C "$r" init -q
git -C "$r" config user.email t@t; git -C "$r" config user.name t
echo 3 > "$r/app.txt"; echo 1 > "$r/other.txt"
echo 'grep -qx 3 app.txt || { echo "FAIL app: not 3"; exit 1; }' > "$r/tests/app.sh"
printf '# X: build index\n\n## Parts\n\n- P1: US-1.AC1, US-1.AC2; files: app.txt, other.txt\n- P2: none (refactor); files: other.txt\n' > "$r/docs/work/x/index.md"
git -C "$r" add -A; git -C "$r" commit -qm init
TESTS='bash tests/app.sh'
FIX_AC1='Fix: send it back to the helper for a test that fails on that patch.'

patch() { mkdir -p "$r/$B"; patch_of "$r" "$2" "$3" > "$r/$B/$1.diff"; }
result() {
  mkdir -p "$r/$B"
  { printf '# P1 breaker\n\n## Acceptance criteria\n\n| AC | Red commit | Test checks the AC | Note |\n|---|---|---|---|\n'; printf '%s\n' "$@"; } > "$RES"
  git -C "$r" add -A; git -C "$r" commit -qm "docs(breaker): P1" >/dev/null
}
expect() {
  local out rc; out=$("$tool" "$r" "$r/docs/work/x/index.md:${4:-P1}" 2>&1); rc=$?
  if [ "$rc" != "$2" ] || [ "$out" != "$3" ]; then
    printf 'FAIL breaker-check %s: exit %s, got:\n%s\nwant (exit %s):\n%s\n' "$1" "$rc" "$out" "$2" "$3"; fail=1
  fi
  [ -z "$(git -C "$r" status --porcelain)" ] || { printf 'FAIL breaker-check %s: tree not clean after the run:\n%s\n' "$1" "$(git -C "$r" status --porcelain)"; fail=1; }
}

patch US-1.AC2 other.txt 2
result '| US-1.AC1 | abc | yes | |' "| US-1.AC2 | def | no | Mutation: US-1.AC2.diff; $TESTS |"
expect "US-1.AC1: surviving patch" 1 "FAIL breaker US-1.AC2: tests still pass with US-1.AC2.diff. $FIX_AC1"
patch US-1.AC2 app.txt 4
result '| US-1.AC1 | abc | yes | |' "| US-1.AC2 | def | no | Mutation: US-1.AC2.diff; $TESTS |"
expect "a no row whose patch the tests catch" 1 "FAIL breaker US-1.AC2: FAIL app: not 3: the tests already catch this change. Fix: grade the row yes."
result '| US-1.AC1 | abc | yes | |' "| US-1.AC2 | def | no | Mutation: gone.diff; $TESTS |"
expect "a row check-mutation cannot check passes its exit 2 through" 2 "$RES:8: US-1.AC2: no patch gone.diff beside the review. Fix: save the production change there with git diff, then re-run."

norow() { echo "FAIL breaker $1: no row in $RES. Fix: run the breaker step for P1 (skills/direct/SKILL.md, Breaker) and add its row."; }
git -C "$r" rm -rq "$B"; git -C "$r" commit -qm 'no result'
expect "US-1.AC2: no result file" 1 "$(norow US-1.AC1)
$(norow US-1.AC2)"
result '| US-1.AC2 | def | yes | |'
expect "US-1.AC2: a result missing one row" 1 "$(norow US-1.AC1)"
result '| US-1.AC1 | abc | maybe | |' '| US-1.AC2 | def | no | the tests mock it |'
expect "a grade other than yes or no, and a no row with no patch" 1 "FAIL breaker US-1.AC1: grade \"maybe\". Fix: the breaker grades the row yes or no.
FAIL breaker US-1.AC2: no row has no patch. Fix: write the Note as \"Mutation: <AC id>.diff; <test command>\"."

result '| US-1.AC1 | abc | yes | |' '| US-1.AC2 | def | Yes | |'
expect "US-1.AC3: every row yes" 0 "OK   breaker P1: 2 rows yes"
git -C "$r" worktree add -q -b part "$d/wt"
printf '| US-1.AC1 | abc | maybe | |\n' >> "$RES"; git -C "$r" commit -qam 'bad grade in the main checkout'
out=$("$tool" "$d/wt" "$r/docs/work/x/index.md:P1" 2>&1); rc=$?
[ $rc = 0 ] && [ "$out" = "OK   breaker P1: 2 rows yes" ] || { printf 'FAIL breaker-check US-1.AC3: the result is read from the worktree: exit %s, got:\n%s\n' "$rc" "$out"; fail=1; }
expect "a part line with no AC ids" 0 "OK   breaker P2: no ACs" P2

[ $fail = 0 ] && echo "OK breaker-check-test"
exit $fail
