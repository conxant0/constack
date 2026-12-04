#!/usr/bin/env bash
set -u
unset SUITE_LOCK_LIMIT_SECONDS
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$(dirname "$0")/lib-suite.sh"
trap 'suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL suite-edge-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL

suite_repo "$d/r1" "$d/w1"
topw=$(git -C "$d/w1" rev-parse --show-toplevel)

suite_start "$d/w1"
suite_holding "$d/w1" || bad "US-1.AC1 the full run in the second worktree did not start its Test command: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
suite_start "$d/r1"
suite_wait 10 grep -q '^WAIT suite: ' "$o/r1.out" || bad "US-1.AC1 the run in the main checkout printed no WAIT line within 10 s: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "while another full run of the repo holds the turn, print the WAIT line naming its folder and start time (suite-lock.sh suite_lock_take)."
waits=$(grep '^WAIT suite: ' "$o/r1.out")
case $waits in
  "WAIT suite: a full run of this repo is going in $topw since "*"; this run starts when it ends.") ;;
  *) bad "US-1.AC1 the run in the main checkout waits for the run in $topw, but its WAIT line names another folder: $waits" \
      "store the holder's own top folder (git -C <its folder> rev-parse --show-toplevel), not the main checkout's, when it takes the turn." ;;
esac
suite_end "$d/w1"
rc=$(suite_rc "$d/w1")
[ "$rc" = 0 ] || bad "US-1.AC1 the run in the second worktree exited '$rc', want 0" "exit with the Test command's exit code unchanged."
suite_end "$d/r1"
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-1.AC1 the run in the main checkout exited '$rc', want 0" "exit with the Test command's exit code unchanged."

same=same-$$
suite_repo "$d/a/$same" "$d/wa"
suite_repo "$d/b/$same" "$d/wb"
suite_start "$d/wa"
suite_holding "$d/wa" || bad "US-1.AC2 the full run of $d/a/$same did not start its Test command: $(cat "$o/wa.out" "$o/wa.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
suite_start "$d/wb"
suite_wait 3 test -s "$o/wb.start" || bad "US-1.AC2 a full run of $d/b/$same did not start its Test command within 3 s while a run of $d/a/$same, another repo whose folder has the same name, was going: $(cat "$o/wb.out")" \
  "key the turn by the repo's git common dir itself (git rev-parse --git-common-dir), never by its folder's name."
! grep -q '^WAIT suite: ' "$o/wb.out" || bad "US-1.AC2 the run of $d/b/$same waited for the run of $d/a/$same, another repo with the same folder name: $(cat "$o/wb.out")" \
  "wait only for a full run of the same repo (same git common dir), not one whose folder has the same name."
suite_end "$d/wb"
rc=$(suite_rc "$d/wb")
[ "$rc" = 0 ] || bad "US-1.AC2 the run of $d/b/$same exited '$rc', want 0" "exit with the Test command's exit code unchanged."
suite_end "$d/wa"
rc=$(suite_rc "$d/wa")
[ "$rc" = 0 ] || bad "US-1.AC2 the run of $d/a/$same exited '$rc', want 0" "exit with the Test command's exit code unchanged."

now() { date '+%Y-%m-%d %H:%M:%S'; }
time_re='^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
in_window() { [[ $1 =~ $time_re ]] && [ "${1//[!0-9]/}" -ge "${2//[!0-9]/}" ] && [ "${1//[!0-9]/}" -le "${3//[!0-9]/}" ]; }
start_fast_clock() { # start_fast_clock <worktree>: suite_start with every sleep in the suite script 10 minutes long on bash's SECONDS clock (and 0.1 s real), logging SECONDS at each call to <name>.sleeps
  (
    export SUITE_SLEEPS=$o/$(basename "$1").sleeps
    sleep() { echo "$SECONDS" >> "$SUITE_SLEEPS"; SECONDS=$((SECONDS + 600)); command sleep 0.1; }
    export -f sleep
    suite_start "$1"
  )
}
top1=$(git -C "$d/r1" rev-parse --show-toplevel)
t0=$(now); suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC4 the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
t1=$(now)
start_fast_clock "$d/w1"
rc=$(suite_rc "$d/w1")
[ "$rc" = 2 ] || bad "US-1.AC4 with SUITE_LOCK_LIMIT_SECONDS unset the waiting run exited '$rc', want 2 once 60 simulated minutes had passed: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
  "wait at most 60 minutes by default (SUITE_LOCK_LIMIT_SECONDS:-3600 in suite-lock.sh), timed on bash's SECONDS, sleeping between checks."
[ ! -e "$o/w1.start" ] || bad "US-1.AC4 the run that gave up started its Test command" "on the limit, stop without running the Test command."
last=$(sort -n "$o/w1.sleeps" 2> /dev/null | tail -n 1)
[ "${last:-0}" -ge 3000 ] || bad "US-1.AC4 with SUITE_LOCK_LIMIT_SECONDS unset the waiting run stopped waiting before 50 minutes (its last sleep began at $((${last:-0} / 60)) simulated minutes)" \
  "wait 60 minutes by default: SUITE_LOCK_LIMIT_SECONDS:-3600 in suite-lock.sh."
[ "${last:-0}" -lt 3600 ] || bad "US-1.AC4 with SUITE_LOCK_LIMIT_SECONDS unset the waiting run still slept at $((${last:-0} / 60)) simulated minutes, past the 60-minute limit" \
  "give up at the first check once 60 minutes have passed: SUITE_LOCK_LIMIT_SECONDS:-3600 in suite-lock.sh."
err=$(grep '^ERROR suite: ' "$o/w1.out")
case $err in
  "ERROR suite: waited 60 minutes for the full run in $top1 started "*"; it is still going.")
    at=${err##*" started "}; at=${at%"; it is still going."}
    in_window "$at" "$t0" "$t1" || bad "US-1.AC4 the ERROR line's time '$at' is not the first run's start ($t0 to $t1, YYYY-MM-DD HH:MM:SS)" \
      "print the start time the holder stored when it took the turn." ;;
  *) bad "US-1.AC4 with SUITE_LOCK_LIMIT_SECONDS unset, want the line 'ERROR suite: waited 60 minutes for the full run in $top1 started <time>; it is still going.', got: $(cat "$o/w1.out")" \
      "wait 60 minutes by default (SUITE_LOCK_LIMIT_SECONDS:-3600 in suite-lock.sh), then print that line." ;;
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

idx=$d/w1/docs/work/g/index.md
mkdir -p "$(dirname "$idx")"
printf '# G: build index\n\nBase: HEAD\nTest command:\nTest command: `touch %s; exit 7`\n' "'$d/marker'" > "$idx"
out=$("$suite_bin" "$idx" 2>&1); rc=$?
[ "$rc" = 2 ] || bad "US-1.AC6 an empty first \"Test command:\" line followed by a second one: exit $rc, want 2: $out" \
  "take only the first \"Test command:\" line, and stop with exit 2 when it is empty."
[ ! -e "$d/marker" ] || bad "US-1.AC6 an empty first \"Test command:\" line followed by a second one: the second line's command ran" \
  "take only the first \"Test command:\" line (sed ... | head -1, empty or not), and run nothing when it is empty."
case $out in
  "ERROR $idx: "*". Fix: add the full suite command to the index (skills/direct/assets/index-template.md).") ;;
  *) bad "US-1.AC6 an empty first \"Test command:\" line followed by a second one: want the line 'ERROR $idx: <problem>. Fix: add the full suite command to the index (skills/direct/assets/index-template.md).', got: $out" \
      "print that one line when the first \"Test command:\" line is empty." ;;
esac

[ $fail = 0 ] && echo "OK suite-edge-test"
exit $fail
