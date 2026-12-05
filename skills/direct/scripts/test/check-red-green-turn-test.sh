#!/usr/bin/env bash
# check-red-green-turn-test.sh [<python>]: while a full run of the repo goes through the suite script, the commit check
# judges a red commit it can narrow at once, starts each of its full runs (HEAD's, a red commit's it cannot narrow) only
# after that run ends, and a full run started through the suite script waits while one of the check's full runs goes.
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$s/test/lib-suite.sh"
. "$s/test/lib-frontend-fixture.sh"
py=$(fe_python "${1:-}" check-red-green-turn-test) || { echo "$py"; exit 1; }
trap 'kill -9 $(cat "$d/check.pid" 2> /dev/null) 2> /dev/null; suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL check-red-green-turn-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL log=$d/full.log
export BE_LOG=$d/be.log

suite_repo "$d/r" "$d/w"
top=$(git -C "$d/r" rev-parse --show-toplevel)
cat > "$d/full.sh" <<'EOF'
echo "start $(git rev-parse HEAD) $(date +%s)" >> "$1"
n=0
while [ -f "$1.pause" ] && [ $n -lt 300 ]; do sleep 0.1; n=$((n + 1)); done
rc=0
(cd pkg && "$2" -m pytest -q -p no:cacheprovider) || rc=1
for t in tests/*.sh; do [ ! -f "$t" ] || bash "$t" || rc=1; done
echo "end $(git rev-parse HEAD) $(date +%s)" >> "$1"
exit $rc
EOF
verify="sh $d/full.sh $log $py"
base=$(fx_commit "$d/w" 'chore: app' pkg/src.py 'X = 1' app.txt 1)

check_start() { # check_start [<VAR=value>...]: run check-red-green.sh on the worktree w in the background; $d/check.out, .pid, .rc
  rm -f "$d"/check.*
  ( env "$@" "$s/check-red-green.sh" "$d/w" "$base" "$verify" > "$d/check.out" 2>&1 & echo $! > "$d/check.pid"; wait $!; echo $? > "$d/check.rc" ) > /dev/null 2>&1 &
}
check_rc() { suite_wait 30 test -s "$d/check.rc" && cat "$d/check.rc"; }

row() { # row <name> <commit of the check's first full run> <want full runs>
  local name=$1 head rc sha at rs re s1 e1
  head=$(git -C "$d/w" rev-parse HEAD)
  rm -f "$log" "$log.pause"
  suite_start "$d/r"
  suite_holding "$d/r" || bad "$name: the suite script's full run did not start its Test command: $(cat "$o/r.out" "$o/r.err" 2>&1)" \
    "make skills/direct/scripts/suite run the index's Test command."
  check_start
  suite_wait 20 grep -qE '^OK   red US-1\.AC1 [0-9a-f]{8}: .*test_new' "$d/check.out" ||
    bad "$name: the red commit whose test file the check can narrow was not judged while the other full run was going: $(cat "$d/check.out")" \
      "run a red commit's own test files without taking the repo's turn; only a run of the whole verify command waits for it."
  suite_wait 5 grep -qF "WAIT suite: a full run of this repo is going in $top since " "$d/check.out" ||
    bad "$name: the check printed no WAIT line naming $top: $(cat "$d/check.out")" \
      "call suite_lock_take (suite-lock.sh) on the worktree right before each run of the whole verify command."
  sleep 1
  [ ! -s "$log" ] || bad "$name: the check started a full run while the other full run was going: $(cat "$log")" \
    "wait for the repo's turn (suite_lock_take) before each run of the whole verify command."
  touch "$log.pause"
  suite_end "$d/r"
  rc=$(suite_rc "$d/r")
  [ "$rc" = 0 ] || bad "$name: the suite script's run exited '$rc', want 0" "exit with the Test command's exit code."
  suite_wait 10 grep -q '^start ' "$log" || bad "$name: the check's full run did not start within 10 s of the other run ending: $(cat "$d/check.out")" \
    "poll for the turn about once a second while waiting (suite_lock_take)."
  read -r _ sha at < <(grep -m1 '^start ' "$log")
  [ "${sha:-}" = "$2" ] || bad "$name: the check's first full run was at '${sha:-}', want $2" \
    "run the whole verify command for a red commit whose test files cannot be narrowed, and for HEAD."
  [ "${at:-0}" -ge "$(cat "$o/r.end" 2> /dev/null || echo 0)" ] && [ -s "$o/r.end" ] ||
    bad "$name: the check's first full run started at ${at:-?}, before the other run ended at $(cat "$o/r.end" 2> /dev/null)" \
      "start the whole verify command only once the check holds the repo's turn."
  suite_start "$d/r"
  suite_wait 5 grep -q '^WAIT suite: ' "$o/r.out" ||
    bad "$name: a full run started through the suite script while the check's full run was going printed no WAIT line: $(cat "$o/r.out" "$o/r.err" 2>&1)" \
      "hold the repo's turn for the whole of each of the check's full runs, and release it right after (suite_lock_release)."
  sleep 1
  [ ! -e "$o/r.start" ] || bad "$name: the suite script's run started its Test command while the check's full run was going" \
    "hold the repo's turn for the whole of each of the check's full runs."
  rm -f "$log.pause"
  suite_end "$d/r"
  rc=$(check_rc)
  [ "$rc" = 0 ] && grep -qxF "OK   green HEAD ${head:0:8}" "$d/check.out" ||
    bad "$name: the check exited '$rc', want 0 and the line OK   green HEAD ${head:0:8}: $(cat "$d/check.out")" \
      "release the turn after each full run (suite_lock_release), so the check's next full run can take it."
  [ "$(grep -c '^start ' "$log")" = "$3" ] || bad "$name: the check ran the whole verify command $(grep -c '^start ' "$log") times, want $3: $(cat "$log")" \
    "run the whole verify command only for HEAD and for a red or guard commit whose test files cannot be narrowed."
  rc=$(suite_rc "$d/r")
  [ "$rc" = 0 ] || bad "$name: the second suite script run exited '$rc', want 0: $(cat "$o/r.out" "$o/r.err" 2>&1)" "exit with the Test command's exit code."
  rs=$(cat "$o/r.start" 2> /dev/null) re=$(cat "$o/r.end" 2> /dev/null)
  while read -r s1 e1; do
    [ -n "$rs" ] && [ -n "$re" ] && { [ "$e1" -le "$rs" ] || [ "$re" -le "$s1" ]; } ||
      bad "$name: the suite script's run ($rs to $re) overlapped a full run of the check ($s1 to $e1)" \
        "take the repo's turn before each of the check's full runs and hold it until that run ends."
  done < <(awk '/^start/ { s = $3 } /^end/ { print s, $3 }' "$log")
}

fx_commit "$d/w" 'test(US-1.AC1): red' pkg/tests/test_new.py "$(be_test 2)" > /dev/null
fx_commit "$d/w" 'feat(US-1.AC1): green' pkg/src.py 'X = 2' > /dev/null
row "US-2.AC2 HEAD's full run" "$(git -C "$d/w" rev-parse HEAD)" 1
red2=$(fx_commit "$d/w" 'test(US-1.AC2): red' tests/ac2.sh 'grep -qx 2 app.txt')
fx_commit "$d/w" 'feat(US-1.AC2): green' app.txt 2 > /dev/null
row "US-2.AC2 the full run of a red commit it cannot narrow" "$red2" 2

name="US-2.AC2 the wait limit"
rm -f "$log" "$log.pause"
suite_start "$d/r"
suite_holding "$d/r" || bad "$name: the suite script's full run did not start its Test command: $(cat "$o/r.out" "$o/r.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command."
check_start SUITE_LOCK_LIMIT_SECONDS=2
rc=$(check_rc)
[ "$rc" = 2 ] || bad "$name: the check exited '$rc' after a 2 s limit, want 2: $(cat "$d/check.out")" \
  "exit 2 when suite_lock_take gives up waiting for the turn."
grep -qF "ERROR suite: waited 2 seconds for the full run in $top started " "$d/check.out" &&
  [ "$(grep -A1 '^ERROR suite: ' "$d/check.out" | sed -n 2p)" = "Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again." ] ||
  bad "$name: no ERROR suite: line naming $top followed by the Fix: line: $(cat "$d/check.out")" \
    "let suite_lock_take print its two lines on the limit, then exit 2."
[ ! -s "$log" ] || bad "$name: the check ran the whole verify command although it never got the turn: $(cat "$log")" \
  "on the limit, stop without running the whole verify command."
suite_end "$d/r"
rc=$(suite_rc "$d/r")
[ "$rc" = 0 ] || bad "$name: the suite script's run exited '$rc', want 0" "exit with the Test command's exit code."

[ $fail = 0 ] && echo "OK check-red-green-turn-test"
exit $fail
