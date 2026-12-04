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

[ $fail = 0 ] && echo "OK suite-edge-test"
exit $fail
