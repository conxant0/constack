#!/usr/bin/env bash
set -u
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$(dirname "$0")/lib-suite.sh"
trap 'suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL suite-no-flock-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL

np= i=0
IFS=: read -r -a dirs <<<"$PATH"
for p in "${dirs[@]}"; do
  if [ -e "$p/flock" ]; then
    i=$((i + 1)); mkdir -p "$d/bin$i"
    ln -s "$p"/* "$d/bin$i"/ 2> /dev/null
    rm -f "$d/bin$i/flock"
    p=$d/bin$i
  fi
  np=${np:+$np:}$p
done
if PATH=$np command -v flock > /dev/null; then
  bad "US-1.AC5 flock is still on the PATH built without it: $(PATH=$np command -v flock)" \
    "hide every flock on PATH in this test (each PATH folder holding one is replaced by links to all its other files)."
  exit 1
fi

suite_repo "$d/r1" "$d/w1"
top1=$(git -C "$d/r1" rev-parse --show-toplevel)
PATH=$np suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC5 with no flock on PATH the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "take the turn with the lock folder (mkdir) and kill -0 only; call no flock."
PATH=$np suite_start "$d/w1"
suite_wait 10 grep -qF "WAIT suite: a full run of this repo is going in $top1 since " "$o/w1.out" ||
  bad "US-1.AC5 with no flock on PATH the second run printed no WAIT line naming $top1 within 10 s: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
    "take the turn with the lock folder (mkdir) and kill -0 only; call no flock."
sleep 1.5
[ ! -e "$o/w1.start" ] || bad "US-1.AC5 with no flock on PATH the second run started its Test command while the first was going" \
  "take the turn with the lock folder (mkdir) and kill -0 only; call no flock."
suite_end "$d/r1" 1
rc=$(suite_rc "$d/r1")
[ "$rc" = 1 ] || bad "US-1.AC5 with no flock on PATH the first run exited '$rc', want 1" "exit with the Test command's exit code unchanged."
suite_holding "$d/w1" || bad "US-1.AC5 with no flock on PATH the second run did not start its Test command within 10 s of the first one ending" \
  "release the turn when the Test command ends, and poll for it about once a second while waiting."
[ -s "$o/r1.end" ] && [ -s "$o/w1.start" ] && [ "$(cat "$o/w1.start")" -ge "$(cat "$o/r1.end")" ] ||
  bad "US-1.AC5 with no flock on PATH the second run's Test command did not start at or after the first one's end" "start the Test command only once this run holds the turn."
suite_end "$d/w1" 5
rc=$(suite_rc "$d/w1")
[ "$rc" = 5 ] || bad "US-1.AC5 with no flock on PATH the second run exited '$rc', want 5" "exit with the Test command's exit code unchanged."

PATH=$np suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC5 with no flock on PATH the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "take the turn with the lock folder (mkdir) and kill -0 only; call no flock."
PATH=$np suite_start "$d/w1"
suite_wait 10 grep -q '^WAIT suite: ' "$o/w1.out" || bad "US-1.AC5 with no flock on PATH the second run printed no WAIT line within 10 s: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" \
  "take the turn with the lock folder (mkdir) and kill -0 only; call no flock."
suite_kill "$d/r1"
killed=$(date +%s)
if suite_wait 6 test -s "$o/w1.start"; then
  [ $(($(cat "$o/w1.start") - killed)) -le 5 ] || bad "US-1.AC5 with no flock on PATH the waiting run started $(($(cat "$o/w1.start") - killed)) s after the first run was killed, want at most 5" \
    "check the holder about once a second while waiting."
else
  bad "US-1.AC5 with no flock on PATH the waiting run did not start its Test command within 6 s of the first run being killed with all its processes" \
    "treat the turn as free when the holder's pid is no longer alive (kill -0 fails); call no flock."
fi
suite_end "$d/w1"
rc=$(suite_rc "$d/w1")
[ "$rc" = 0 ] || bad "US-1.AC5 with no flock on PATH the waiting run exited '$rc', want 0" "exit with the Test command's exit code unchanged."

[ $fail = 0 ] && echo "OK suite-no-flock-test"
exit $fail
