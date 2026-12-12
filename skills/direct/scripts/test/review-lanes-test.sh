#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL review-lanes-test: $*"; fail=1; }
s=$(cd "$(dirname "$0")/.." && pwd)
export TMPDIR=$d/tmp; mkdir -p "$TMPDIR"
export HOME=$d/home; mkdir -p "$HOME"

mkrepo() {
  local r=$1 env=$2
  mkdir -p "$r/tests" "$r/docs/work/f"
  git -C "$r" init -q
  git -C "$r" config user.email t@t; git -C "$r" config user.name t
  echo 'sleep 2; f=0; for t in tests/*.sh; do bash "$t" || { echo "FAILED $t"; f=1; }; done; exit $f' > "$r/run.sh"
  echo true > "$r/tests/ok.sh"
  echo 'Test command: `bash run.sh`' > "$r/docs/work/f/index.md"
  if [ "$env" = yes ]; then
    echo .env > "$r/.gitignore"
    echo .env > "$r/.worktreeinclude"
    echo NEEDED=1 > "$r/.env"
    echo '[ -f .env ] && . ./.env; [ "${NEEDED:-}" = 1 ]' > "$r/tests/env.sh"
  fi
  git -C "$r" add -A; git -C "$r" commit -qm init
}

field() { grep "^LANE $2: " <<<"$1" | tr ' ' '\n' | sed -n "s/^$3=//p"; }

mkrepo "$d/a" yes; base=$(git -C "$d/a" rev-parse HEAD)
out=$(NEEDED=1 "$s/review-lanes" "$d/a/docs/work/f/index.md" "$base"); rc=$?
[ $rc = 1 ] || bad "AC1 exit $rc, want 1 (clean lane fails)"
grep -q '^LANE full: PASS start=[0-9]* end=[0-9]*$' <<<"$out" || bad "AC1 full header: $out"
grep -q '^LANE clean: FAIL start=[0-9]* end=[0-9]* unset=1$' <<<"$out" || bad "AC1 clean header: $out"
grep -qx '  FAILED tests/env.sh' <<<"$out" || bad "AC1 failing test not named: $out"
fs=$(field "$out" full start) fe=$(field "$out" full end) cs=$(field "$out" clean start) ce=$(field "$out" clean end)
[ "$ce" -le "$fs" ] || bad "AC1 the clean suite did not end at or before the full suite's start: clean $cs-$ce, full $fs-$fe"
mkrepo "$d/f" no; echo false > "$d/f/tests/bad.sh"; git -C "$d/f" add -A; git -C "$d/f" commit -qm bad
out2=$("$s/review-lanes" "$d/f/docs/work/f/index.md" "$(git -C "$d/f" rev-parse HEAD)"); rc=$?
[ $rc = 1 ] && grep -q '^LANE full: FAIL ' <<<"$out2" || bad "AC1 full lane FAIL not recorded (exit $rc): $out2"
for l in full clean; do
  awk -v l="$l:" '/^LANE /{on=($2==l)} on' <<<"$out2" | grep -qx '  FAILED tests/bad.sh' || bad "AC1 $l lane did not name tests/bad.sh: $out2"
done
mkrepo "$d/c" no
echo cache/ > "$d/c/.gitignore"; echo cache/ > "$d/c/.worktreeinclude"
echo '[ -f cache/marker ]' > "$d/c/tests/cache.sh"
echo '[ -d .git ] || [ -L cache ]' > "$d/c/tests/link.sh"
git -C "$d/c" add -A; git -C "$d/c" commit -qm include
mkdir -p "$d/c/cache"; touch "$d/c/cache/marker"
out3=$("$s/review-lanes" "$d/c/docs/work/f/index.md" "$(git -C "$d/c" rev-parse HEAD)"); rc=$?
[ $rc = 0 ] && grep -q '^LANE clean: PASS ' <<<"$out3" || bad "AC1 include path not symlinked into clean copy (exit $rc): $out3"
! grep -q '^LANE full:' <<<"$out3" || bad "AC1 passing clean lane still ran full lane: $out3"

grep -q '^LANE clean: FAIL .* unset=1$' <<<"$out" && grep -qx '  FAILED tests/env.sh' <<<"$out" || bad "AC3 test or variable not named: $out"
! grep -q 'NEEDED=1' <<<"$out" || bad "AC3 printed the value"
grep -q '^LANE full: PASS ' <<<"$out" || bad "AC3 full lane did not pass with the env file"

[ "$(git -C "$d/a" worktree list | wc -l | tr -d ' ')" = 1 ] || bad "AC4 fail run left worktrees: $(git -C "$d/a" worktree list)"
[ -z "$(ls "$TMPDIR" | grep '^review-lanes\.')" ] || bad "AC4 fail run left temp dirs"
mkrepo "$d/b" no; base=$(git -C "$d/b" rev-parse HEAD)
out=$("$s/review-lanes" "$d/b/docs/work/f/index.md" "$base"); rc=$?
[ $rc = 0 ] && grep -q '^LANE clean: PASS ' <<<"$out" || bad "AC4 pass run (exit $rc): $out"
! grep -q '^LANE full:' <<<"$out" || bad "AC4 passing clean lane still ran full lane: $out"
grep -q '^LANE clean: PASS .* unset=0$' <<<"$out" || bad "US-1.AC2 clean header with nothing removed does not end unset=0: $out"
[ "$(git -C "$d/b" worktree list | wc -l | tr -d ' ')" = 1 ] || bad "AC4 pass run left worktrees: $(git -C "$d/b" worktree list)"
[ -z "$(ls "$TMPDIR" | grep '^review-lanes\.')" ] || bad "AC4 pass run left temp dirs"

mkrepo "$d/g" yes; printf 'NEEDED=1\nexport OTHER=2\n' > "$d/g/.env"
mkdir -p "$d/home2/.claude/checks"; printf 'OTHER\nEXTRA\n' > "$d/home2/.claude/checks/clean-suite-env"
out4=$(HOME=$d/home2 "$s/review-lanes" "$d/g/docs/work/f/index.md" "$(git -C "$d/g" rev-parse HEAD)")
grep -q '^LANE clean: .* unset=3$' <<<"$out4" || bad "US-1.AC1 clean header does not end unset=3: $out4"
! grep '^LANE ' <<<"$out4" | grep -qE 'NEEDED|OTHER|EXTRA' || bad "US-1.AC1 a lane header names a variable: $out4"

[ $fail = 0 ] && echo "OK review-lanes-test"; exit $fail
