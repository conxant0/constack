#!/usr/bin/env bash
set -u
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$(dirname "$0")/lib-suite.sh"
trap 'suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL suite-wait-test: $1"; echo "Fix: $2"; fail=1; }
now() { date '+%Y-%m-%d %H:%M:%S'; }
time_re='^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
in_window() { [[ $1 =~ $time_re ]] && [ "${1//[!0-9]/}" -ge "${2//[!0-9]/}" ] && [ "${1//[!0-9]/}" -le "${3//[!0-9]/}" ]; }
o=$SUITE_CTL

suite_repo "$d/r1" "$d/w1"
top1=$(git -C "$d/r1" rev-parse --show-toplevel)

t0=$(now); suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC1 the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
t1=$(now)
suite_start "$d/w1"
suite_wait 10 grep -q '^WAIT suite: ' "$o/w1.out" || bad "US-1.AC1 the second run printed no WAIT line within 10 s: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
  "while another full run of the repo holds the turn, print the WAIT line naming its folder and start time (suite-lock.sh suite_lock_take)."
sleep 1.5
[ ! -e "$o/w1.start" ] || bad "US-1.AC1 the second run started its Test command while the first was going" \
  "take the repo's turn (suite_lock_take on the worktree's top folder) before running the Test command, and wait while another run holds it."
suite_end "$d/r1" 1
rc=$(suite_rc "$d/r1")
[ "$rc" = 1 ] || bad "US-1.AC1 the first run exited '$rc', want 1, its Test command's code" "exit with the Test command's exit code unchanged."
suite_holding "$d/w1" || bad "US-1.AC1 the second run did not start its Test command within 10 s of the first one ending" \
  "release the turn when the Test command ends (suite_lock_release), and poll for it about once a second while waiting."
[ -s "$o/r1.end" ] && [ -s "$o/w1.start" ] && [ "$(cat "$o/w1.start")" -ge "$(cat "$o/r1.end")" ] ||
  bad "US-1.AC1 the second run's Test command did not start at or after the first one's end" "start the Test command only once this run holds the turn."
suite_end "$d/w1" 5
rc=$(suite_rc "$d/w1")
[ "$rc" = 5 ] || bad "US-1.AC1 the second run exited '$rc', want 5, its Test command's code" "exit with the Test command's exit code unchanged."
waits=$(grep '^WAIT suite: ' "$o/w1.out")
[ "$(grep -c '^WAIT suite: ' "$o/w1.out")" = 1 ] || bad "US-1.AC1 want one WAIT line, got: $waits" "print the WAIT line once per wait."
pre="WAIT suite: a full run of this repo is going in $top1 since " post="; this run starts when it ends."
case $waits in
  "$pre"*"$post") at=${waits#"$pre"}; at=${at%"$post"}
    in_window "$at" "$t0" "$t1" || bad "US-1.AC1 the WAIT line's time '$at' is not the first run's start ($t0 to $t1, YYYY-MM-DD HH:MM:SS)" \
      "store the holder's start time as local YYYY-MM-DD HH:MM:SS when it takes the turn, and print that." ;;
  *) bad "US-1.AC1 the WAIT line does not name the first run's folder $top1: $waits" \
      "print: WAIT suite: a full run of this repo is going in <holder's top folder> since <its start time>; this run starts when it ends." ;;
esac
suite_start "$d/r1" 0
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-1.AC1 a run with no other run going exited '$rc', want 0: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" "exit with the Test command's exit code unchanged."
! grep -q '^WAIT suite: ' "$o/r1.out" || bad "US-1.AC1 a run with no other run going printed a WAIT line: $(cat "$o/r1.out")" \
  "free the turn when a run ends, so the next run takes it at once."

suite_repo "$d/r2" "$d/w2"
suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC2 the first repo's full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
suite_start "$d/r2"
suite_wait 3 test -s "$o/r2.start" || bad "US-1.AC2 a full run of another repo did not start its Test command within 3 s while the first repo's run was going: $(cat "$o/r2.out")" \
  "key the turn by repo: the lock folder lives under that repo's git rev-parse --git-common-dir, never in a place all repos share."
[ ! -e "$o/r1.end" ] || bad "US-1.AC2 the first repo's run ended before the other repo's run started" "end the first run only after the check (suite_end)."
! grep -q '^WAIT suite: ' "$o/r2.out" || bad "US-1.AC2 the other repo's run printed a WAIT line: $(cat "$o/r2.out")" \
  "wait only for a full run of the same repo (same git common dir)."
suite_end "$d/r2"
rc=$(suite_rc "$d/r2")
[ "$rc" = 0 ] || bad "US-1.AC2 the other repo's run exited '$rc', want 0" "exit with the Test command's exit code unchanged."
suite_end "$d/r1"
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-1.AC2 the first repo's run exited '$rc', want 0" "exit with the Test command's exit code unchanged."

suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC3 the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
suite_start "$d/w1"
suite_wait 10 grep -q '^WAIT suite: ' "$o/w1.out" || bad "US-1.AC3 the second run printed no WAIT line within 10 s: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
  "while another full run of the repo holds the turn, print the WAIT line (suite-lock.sh suite_lock_take)."
suite_kill "$d/r1"
killed=$(date +%s)
if suite_wait 6 test -s "$o/w1.start"; then
  [ $(($(cat "$o/w1.start") - killed)) -le 5 ] || bad "US-1.AC3 the waiting run started its Test command $(($(cat "$o/w1.start") - killed)) s after the first run was killed, want at most 5" \
    "check the holder about once a second while waiting."
else
  bad "US-1.AC3 the waiting run did not start its Test command within 6 s of the first run being killed with all its processes" \
    "treat the turn as free when the holder's pid is no longer alive (kill -0 fails): remove its lock folder and take the turn."
fi
suite_end "$d/w1"
rc=$(suite_rc "$d/w1")
[ "$rc" = 0 ] || bad "US-1.AC3 the waiting run exited '$rc', want 0" "exit with the Test command's exit code unchanged."

t0=$(now); suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC4 the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
t1=$(now)
SUITE_LOCK_LIMIT_SECONDS=2 suite_start "$d/w1"
rc=$(suite_rc "$d/w1")
[ "$rc" = 2 ] || bad "US-1.AC4 the waiting run exited '$rc' within 10 s of a 2 s limit, want 2: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
  "after waiting SUITE_LOCK_LIMIT_SECONDS (3600 by default), print the ERROR and Fix: lines and return 2 from suite_lock_take; suite exits 2."
[ ! -e "$o/w1.start" ] || bad "US-1.AC4 the run that gave up started its Test command" "on the limit, stop without running the Test command."
err=$(grep '^ERROR suite: ' "$o/w1.out")
case $err in
  "ERROR suite: waited "*" for the full run in $top1 started "*"; it is still going.")
    at=${err##*" started "}; at=${at%"; it is still going."}
    in_window "$at" "$t0" "$t1" || bad "US-1.AC4 the ERROR line's time '$at' is not the first run's start ($t0 to $t1, YYYY-MM-DD HH:MM:SS)" \
      "print the start time the holder stored when it took the turn." ;;
  *) bad "US-1.AC4 no ERROR line naming the folder $top1 of the run it waited for: $(cat "$o/w1.out")" \
      "print: ERROR suite: waited <limit> for the full run in <holder's top folder> started <its start time>; it is still going." ;;
esac
fixl=$(grep -A1 '^ERROR suite: ' "$o/w1.out" | sed -n 2p)
[ "$fixl" = "Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again." ] ||
  bad "US-1.AC4 the line after the ERROR line is not the Fix: line: '$fixl'" \
    "print right after the ERROR line: Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again."
[ ! -e "$o/r1.end" ] && kill -0 "$(cat "$o/r1.spid")" 2> /dev/null || bad "US-1.AC4 the run it waited for is no longer going after the other gave up" \
  "on the limit, leave the holder and its lock folder alone."
suite_end "$d/r1"
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-1.AC4 the first run exited '$rc', want 0" "exit with the Test command's exit code unchanged."

[ $fail = 0 ] && echo "OK suite-wait-test"
exit $fail
