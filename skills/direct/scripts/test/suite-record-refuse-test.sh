#!/usr/bin/env bash
set -u
unset SUITE_LOCK_LIMIT_SECONDS
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$(dirname "$0")/lib-suite.sh"
trap 'suite_kill_all; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL suite-record-refuse-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL

suite_repo "$d/r1" "$d/w1"
log=$(suite_run_log "$d/r1")
topw=$(git -C "$d/w1" rev-parse --show-toplevel)

suite_start "$d/r1" 0; suite_rc "$d/r1" > /dev/null
n=$(suite_log_lines "$log")
[ "$n" = 1 ] || bad "US-1.AC2 a full run that started left $n lines in the run log $log, want 1" \
  "append one line per full run to suite-runs.tsv in the shared git folder (suite_record in skills/direct/scripts/suite-lock.sh)."

out=$("$suite_bin" "$d/r1/docs/work/f/missing.md" 2>&1); rc=$?
[ "$rc" = 2 ] || bad "US-1.AC2 no index: exit $rc, want 2: $out" "stop with exit 2 when the index file does not exist."
n=$(suite_log_lines "$log")
[ "$n" = 1 ] || bad "US-1.AC2 no index: the run log holds $n lines after a run that refused to start, want 1 (the earlier run's)" \
  "write the record only after the Test command ran."

suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC2 wait limit: the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
SUITE_LOCK_LIMIT_SECONDS=2 suite_start "$d/w1"
rc=$(suite_rc "$d/w1")
[ "$rc" = 2 ] || bad "US-1.AC2 wait limit: the waiting run exited '$rc', want 2: $(cat "$o/w1.out" "$o/w1.err" 2>&1)" "exit 2 when suite_lock_take gives up."
suite_end "$d/r1" 0; suite_rc "$d/r1" > /dev/null
n=$(suite_log_lines "$log")
[ "$n" = 2 ] || bad "US-1.AC2 wait limit: the run log holds $n lines, want 2 (the two runs that started)" "write the record only after the Test command ran."
! grep -qF "$topw" "$log" 2> /dev/null || bad "US-1.AC2 wait limit: the run that gave up waiting left a record: $(grep -F "$topw" "$log")" \
  "write no record when suite_lock_take returns 2."

suite_repo "$d/r2" "$d/w2"
log2=$(suite_run_log "$d/r2")
mkdir "$log2"
idx=$d/r2/docs/work/g/index.md
mkdir -p "$(dirname "$idx")"
printf 'Test command: `touch %s; exit 7`\n' "'$d/marker'" > "$idx"
out=$("$suite_bin" "$idx" 2>&1); rc=$?
[ -e "$d/marker" ] || bad "US-1.AC2 unwritable run log: the Test command did not run: $out" "run the Test command whether or not the run log can be written."
[ "$rc" = 7 ] || bad "US-1.AC2 unwritable run log: exit $rc, want 7, the Test command's code: $out" "exit with the Test command's exit code when the record cannot be written."
want="WARN suite: the run record was not written to $log2. Fix: make $log2 a file you can write (move away what is in its place); the next full run then leaves its record."
[ "$out" = "$want" ] || bad "US-1.AC2 unwritable run log: want the one line '$want', got: $out" \
  "when the append to the run log fails, hide the shell's own error and print that one line."

[ $fail = 0 ] && echo "OK suite-record-refuse-test"
exit $fail
