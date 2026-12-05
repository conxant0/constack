#!/usr/bin/env bash
set -u
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$(dirname "$0")/lib-suite.sh"
trap 'suite_kill_all; rm -rf "$d"' EXIT
export TMPDIR=$d/tmp HOME=$d/home; mkdir -p "$TMPDIR" "$HOME"
fail=0
bad() { echo "FAIL review-lanes-turn-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL
lanes_bin=$(dirname "$suite_bin")/review-lanes

lanes_start() { # lanes_start <worktree>: start review-lanes on <worktree>'s index in the background: lanes.out (its output), lanes.spid, lanes.rc; its full lane's Test command writes <worktree name>.*, its clean lane's clean.*
  rm -f "$o"/lanes.* "$o/$(basename "$1")".* "$o"/clean.*
  ( "$lanes_bin" "$1/docs/work/f/index.md" HEAD > "$o/lanes.out" 2>&1 & echo $! > "$o/lanes.spid"; wait $!; echo $? > "$o/lanes.rc" ) > /dev/null 2>&1 &
}
stamp_of() { cat "$o/$1" 2> /dev/null || echo 0; }

suite_repo "$d/r1" "$d/w1"
git -C "$d/r1" worktree add -q -b wt2 "$d/w2"
git -C "$d/r1" worktree add -q -b wt3 "$d/w3"
top1=$(git -C "$d/r1" rev-parse --show-toplevel)
topw=$(git -C "$d/w1" rev-parse --show-toplevel)
post="; this run starts when it ends."

suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-2.AC1 the full run through the suite script did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
lanes_start "$d/w1"
if suite_wait 10 grep -q '^WAIT suite: ' "$o/lanes.out"; then
  case $(grep '^WAIT suite: ' "$o/lanes.out") in
    "WAIT suite: a full run of this repo is going in $top1 since "*"$post") ;;
    *) bad "US-2.AC1 review-lanes' WAIT line does not name $top1, the folder of the run it waits for: $(cat "$o/lanes.out")" \
         "take the turn with suite_lock_take from suite-lock.sh, which prints the suite script's WAIT line." ;;
  esac
else
  bad "US-2.AC1 review-lanes printed no WAIT line within 10 s while a full run of the repo through the suite script was going: $(cat "$o/lanes.out")" \
    "in review-lanes, take the repo's turn (suite_lock_take \"\$root\" || exit 2, from suite-lock.sh) before starting either lane."
fi
sleep 1.5
[ ! -e "$o/w1.start" ] && [ ! -e "$o/clean.start" ] || bad "US-2.AC1 a suite of review-lanes started while a full run through the suite script was going" \
  "take the turn before starting either lane, and start them only once it is taken."
suite_end "$d/r1"
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-2.AC1 the full run through the suite script exited '$rc', want 0" "exit with the Test command's exit code unchanged."
suite_holding "$d/w1" || bad "US-2.AC1 the full suite did not start within 10 s of the other full run ending: $(cat "$o/lanes.out")" \
  "start the full lane as soon as suite_lock_take returns."

suite_start "$d/w2"
suite_wait 10 grep -q '^WAIT suite: ' "$o/w2.out" || bad "US-2.AC1 a full run started through the suite script while the full suite was going printed no WAIT line within 10 s: $(cat "$o/w2.out")" \
  "hold the turn from before the full lane until the clean lane has ended."
sleep 1.5
[ ! -e "$o/clean.start" ] || bad "US-2.AC1 the clean suite started while the full suite was going" \
  "run the clean lane after the full lane ends (lane_full & wait; lane_clean & wait), not beside it."
suite_end "$d/w1"
suite_wait 10 test -s "$o/clean.start" || bad "US-2.AC1 the clean suite did not start within 10 s of the full suite ending: $(cat "$o/lanes.out")" \
  "start the clean lane right after the full lane ends."
suite_start "$d/w3"
suite_wait 10 grep -q '^WAIT suite: ' "$o/w3.out" || bad "US-2.AC1 a full run started through the suite script while the clean suite was going printed no WAIT line within 10 s: $(cat "$o/w3.out")" \
  "hold the turn until the clean lane has ended."
sleep 1.5
[ ! -e "$o/w2.start" ] && [ ! -e "$o/w3.start" ] || bad "US-2.AC1 a full run through the suite script started while the final review's suites were going" \
  "give the turn back (suite_lock_release) only after the clean lane has ended."
w2wait=$(grep '^WAIT suite: ' "$o/w2.out") w3wait=$(grep '^WAIT suite: ' "$o/w3.out")
case $w2wait in
  "WAIT suite: a full run of this repo is going in $topw since "*"$post") ;;
  *) bad "US-2.AC1 the run waiting for the final review's suites does not name their folder $topw: $w2wait" "take the turn with suite_lock_take \"\$root\", the top folder of the worktree holding the index." ;;
esac
[ "$w2wait" = "$w3wait" ] || bad "US-2.AC1 the runs that waited during the full suite and during the clean suite saw different turns: '$w2wait' and '$w3wait'" \
  "take the turn once before the full lane and give it back once after the clean lane, never between them."
suite_end "$d/w2"
suite_end "$d/w3"
suite_end clean
rc=$(suite_rc lanes)
[ "$rc" = 0 ] || bad "US-2.AC1 review-lanes exited '$rc', want 0 with both suites passing: $(cat "$o/lanes.out")" "exit 0 when both lanes pass."
for w in w2 w3; do
  rc=$(suite_rc "$d/$w")
  [ "$rc" = 0 ] && [ "$(stamp_of $w.start)" -ge "$(stamp_of clean.end)" ] || bad "US-2.AC1 the run in $w (exit '$rc') did not start its Test command at or after the clean suite's end" \
    "give the turn back (suite_lock_release) after the clean lane, so a waiting run starts then."
done
[ "$(stamp_of w1.start)" -ge "$(stamp_of r1.end)" ] && [ "$(stamp_of clean.start)" -ge "$(stamp_of r1.end)" ] ||
  bad "US-2.AC1 a suite started before the full run it waited for ended" "start the lanes only once suite_lock_take has returned."
fe=$(sed -n 's/^LANE full: [A-Z]* start=[0-9]* end=\([0-9]*\)$/\1/p' "$o/lanes.out")
cs=$(sed -n 's/^LANE clean: [A-Z]* start=\([0-9]*\) .*/\1/p' "$o/lanes.out")
[ -n "$fe" ] && [ -n "$cs" ] && [ "$fe" -le "$cs" ] || bad "US-2.AC1 the full suite's end is not at or before the clean suite's start in their headers: $(grep '^LANE ' "$o/lanes.out")" \
  "run the lanes one after the other, full first: lane_full & wait; lane_clean & wait."

suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-2.AC1 the full run through the suite script did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
SUITE_LOCK_LIMIT_SECONDS=2 lanes_start "$d/w1"
rc=$(suite_rc lanes)
[ "$rc" = 2 ] || bad "US-2.AC1 review-lanes exited '$rc' within 10 s of a 2 s wait limit, want 2: $(cat "$o/lanes.out")" \
  "stop on the wait limit: suite_lock_take \"\$root\" || exit 2."
[ ! -e "$o/w1.start" ] && [ ! -e "$o/clean.start" ] && ! grep -q '^LANE ' "$o/lanes.out" ||
  bad "US-2.AC1 review-lanes ran a suite though it never got the turn: $(cat "$o/lanes.out")" "on the wait limit, exit 2 before starting either lane."
case $(grep -A1 '^ERROR suite: ' "$o/lanes.out") in
  "ERROR suite: waited 2 seconds for the full run in $top1 started "*"; it is still going."$'\n'"Fix: look at that run (it may be stuck) and end it yourself if so; this script never stops another session's run. Then run this again.") ;;
  *) bad "US-2.AC1 on the wait limit review-lanes did not print the suite script's ERROR and Fix: lines naming $top1: $(cat "$o/lanes.out")" \
       "take the turn with suite_lock_take from suite-lock.sh, which prints them." ;;
esac
suite_end "$d/r1"
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-2.AC1 the full run through the suite script exited '$rc', want 0" "exit with the Test command's exit code unchanged."

[ $fail = 0 ] && echo "OK review-lanes-turn-test"
exit $fail
