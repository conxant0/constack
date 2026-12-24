#!/usr/bin/env bash
set -u
. "$(dirname "$0")/lib-fixture.sh"
export HOME=$d TMPDIR=$d/tmp; mkdir -p "$TMPDIR" "$d/.claude/checks"
r=$d/r; repo "$r"; cd "$r" || exit 1
printf '.env\ncache/\n' > .gitignore; cp .gitignore .worktreeinclude; save .
lanes() { out=$("$s/review-lanes" --cmd "$1" HEAD 2>&1); rc=$?; }
body() { awk -v l="$1:" '/^LANE /{on=($2==l); next} on' <<<"$out"; }
cleaned_up() {
  same "$1: worktrees left" "$(git worktree list | wc -l | tr -d ' ')" 1
  same "$1: temp folders left" "$(ls "$TMPDIR")" ""
}

mkdir cache; touch cache/marker
lanes '[ -f .git ] && [ -L cache ] && [ -f cache/marker ]'
[ $rc = 0 ] && [[ $out =~ ^LANE\ clean:\ PASS\ start=[0-9]+\ end=[0-9]+\ unset=0$ ]] || bad "a pass runs only the clean lane, with included folders linked in: exit $rc: $out"
cleaned_up pass

printf 'NEEDED=1\nexport OTHER=2\n' > .env; printf 'OTHER\nEXTRA\n' > "$d/.claude/checks/clean-suite-env"
export NEEDED=1 OTHER=2 EXTRA=3
lanes '[ -f .git ] && [ -e .env ] && { echo "FAILED .env is in the clean checkout"; exit 1; }; v=$NEEDED$OTHER$EXTRA; [ "$v" = 123 ] || { sleep 1; echo "FAILED env [$v]"; false; }'
[ $rc = 1 ] && [[ $out =~ ^LANE\ clean:\ FAIL\ start=[0-9]+\ end=([0-9]+)\ unset=3$'\n' ]] || bad "clean lane without the env names: exit $rc: $out"
ended=${BASH_REMATCH[1]:-0}
same "clean lane output" "$(body clean | sort -u)" "  FAILED env []"
[[ $out =~ $'\n'LANE\ full:\ PASS\ start=([0-9]+)\ end=[0-9]+$ ]] && [ "${BASH_REMATCH[1]}" -ge "$ended" ] || bad "the full lane passes, after the clean one: $out"
! grep -qE 'NEEDED|OTHER|EXTRA' <<<"$out" || bad "a removed variable is named: $out"
cleaned_up fail

lanes 'echo "FAILED known"; echo " FAIL  a.test.ts"; echo "  FAIL deep"; echo "x FAIL  b.test.ts"; seq 1 30; false'
for l in clean full; do
  same "$l lane prints the failure lines, then the last 20" "$(body $l)" "$(printf '  FAILED known\n   FAIL  a.test.ts\n'; seq 11 30 | sed 's/^/  /')"
done

exit $fail
