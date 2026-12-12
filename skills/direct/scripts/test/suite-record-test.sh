#!/usr/bin/env bash
set -u
unset SUITE_LOCK_LIMIT_SECONDS
d=$(cd "$(mktemp -d)" && pwd -P)
SUITE_CTL=$d/ctl; mkdir -p "$SUITE_CTL"
. "$(dirname "$0")/lib-suite.sh"
trap 'suite_kill_all; rm -rf "$d"' EXIT
export TMPDIR=$d/tmp HOME=$d/home; mkdir -p "$TMPDIR" "$HOME"
fail=0
bad() { echo "FAIL suite-record-test: $1"; echo "Fix: $2"; fail=1; }
o=$SUITE_CTL
lanes_bin=$(dirname "$suite_bin")/review-lanes
utc() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
time_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'
shape='append one line to suite-runs.tsv in the shared git folder (suite_record in skills/direct/scripts/suite-lock.sh) with 9 tab-separated fields: start time, end time, seconds waited, kind, commit, "dirty: yes" or "dirty: no", exit code, folder, Test command.'

suite_repo "$d/r1" "$d/w1"
log=$(suite_run_log "$d/r1")
top1=$(git -C "$d/r1" rev-parse --show-toplevel)
topw=$(git -C "$d/w1" rev-parse --show-toplevel)
sha=$(git -C "$d/r1" rev-parse HEAD)
cmd=$(printf 'bash hold.sh %q' "$SUITE_CTL")
t0=$(utc)

record_is() {
  local what=$1 line n want i
  f=()
  line=$(sed -n "${2}p" "$log" 2> /dev/null)
  [ -n "$line" ] || { bad "US-1.AC1 $what: the run log $log has no line $2" "$shape"; return; }
  n=$(awk -F'\t' '{ print NF }' <<<"$line")
  [ "$n" = 9 ] || { bad "US-1.AC1 $what: line $2 of the run log has $n tab-separated fields, want 9: $line" "$shape"; return; }
  IFS=$'\t' read -r -a f <<<"$line"
  [[ ${f[0]} =~ $time_re ]] && [[ ${f[1]} =~ $time_re ]] && [[ ! $t0 > ${f[0]} ]] && [[ ! ${f[0]} > ${f[1]} ]] && [[ ! ${f[1]} > $(utc) ]] ||
    bad "US-1.AC1 $what: the start '${f[0]}' and end '${f[1]}' are not UTC times (YYYY-MM-DDTHH:MM:SSZ) in order, between the test's start $t0 and now" \
      "write the time the Test command started and the time it ended with date -u '+%Y-%m-%dT%H:%M:%SZ'."
  want=("" "" "" "$3" "$sha" "dirty: $4" "$5" "$6" "$cmd")
  for i in 3 4 5 6 7 8; do
    [ "${f[$i]}" = "${want[$i]}" ] || bad "US-1.AC1 $what: field $((i + 1)) of line $2 is '${f[$i]}', want '${want[$i]}'" "$shape"
  done
}

suite_start "$d/r1" 0
rc=$(suite_rc "$d/r1")
[ "$rc" = 0 ] || bad "US-1.AC1 exit 0: the run exited '$rc', want 0: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" "exit with the Test command's exit code unchanged."
record_is 'exit 0' 1 single no 0 "$top1"
[ "${f[2]:-}" = 0 ] || bad "US-1.AC1 exit 0: the seconds waited are '${f[2]:-}' for a run that waited for no other run, want 0" \
  "write 0 when suite_lock_take took the turn at once."

suite_start "$d/r1" 1
rc=$(suite_rc "$d/r1")
[ "$rc" = 1 ] || bad "US-1.AC1 exit 1: the run exited '$rc', want 1, its Test command's code" "exit with the Test command's exit code after writing the record."
record_is 'exit 1' 2 single no 1 "$top1"

suite_start "$d/r1"
suite_holding "$d/r1" || bad "US-1.AC1 waited: the first full run did not start its Test command: $(cat "$o/r1.out" "$o/r1.err" 2>&1)" \
  "make skills/direct/scripts/suite run the index's Test command from the worktree's top folder."
suite_start "$d/w1"
suite_wait 10 grep -q '^WAIT suite: ' "$o/w1.out" || bad "US-1.AC1 waited: the second run printed no WAIT line within 10 s" "keep suite_lock_take's wait."
sleep 2
suite_end "$d/r1" 0; suite_rc "$d/r1" > /dev/null
suite_holding "$d/w1" || bad "US-1.AC1 waited: the second run did not start after the first ended" "release the turn when the Test command ends."
suite_end "$d/w1" 0; suite_rc "$d/w1" > /dev/null
record_is 'waited (the run waited for)' 3 single no 0 "$top1"
first_end=${f[1]:-}
record_is 'waited' 4 single no 0 "$topw"
case ${f[2]:-} in
  '' | *[!0-9]*) bad "US-1.AC1 waited: the seconds waited are '${f[2]:-}', want a whole number" "write the seconds suite_lock_take spent waiting (SECONDS after the wait minus SECONDS before it)." ;;
  *) [ "${f[2]}" -ge 1 ] && [ "${f[2]}" -le 15 ] || bad "US-1.AC1 waited: the seconds waited are ${f[2]} for a run that waited about 2 s, want 1 to 15" \
       "write the seconds suite_lock_take spent waiting (SECONDS after the wait minus SECONDS before it)." ;;
esac
[ -n "$first_end" ] && [[ ! $first_end > ${f[0]:-} ]] || bad "US-1.AC1 waited: the waiting run's start time '${f[0]:-}' is before the end '$first_end' of the run it waited for" \
  "take the start time after the wait, when the Test command starts; the wait has its own field."

echo '# changed' >> "$d/r1/hold.sh"
suite_start "$d/r1" 0; suite_rc "$d/r1" > /dev/null
record_is 'uncommitted change' 5 single yes 0 "$top1"
git -C "$d/r1" checkout -q -- hold.sh

rm -f "$o"/w1.* "$o"/clean.*
echo 0 > "$o/w1.go"; echo 3 > "$o/clean.go"
out=$("$lanes_bin" "$d/w1/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 1 ] || bad "US-1.AC1 final review: review-lanes exited '$rc' with a failing clean-checkout suite and a passing full suite, want 1: $out" \
  "keep review-lanes' exit code: 1 when a suite fails."
record_is "final review's clean-checkout suite" 6 clean-checkout no 3 "$topw"
record_is "final review's full suite" 7 full no 0 "$topw"

rm -f "$o"/w1.* "$o"/clean.*
echo 0 > "$o/clean.go"
out=$("$lanes_bin" "$d/w1/docs/work/f/index.md" HEAD 2>&1); rc=$?
[ "$rc" = 0 ] || bad "US-1.AC1 final review pass: review-lanes exited '$rc' with a passing clean-checkout suite, want 0: $out" \
  "exit 0 when clean-checkout passes."
record_is "final review's passing clean-checkout suite" 8 clean-checkout no 0 "$topw"
n=$(suite_log_lines "$log")
[ "$n" = 8 ] || bad "US-1.AC1 the run log holds $n lines after 5 suite runs, one failing review-lanes (2 lines) and one passing review-lanes (1 line), want 8: $(cat "$log" 2>&1)" \
  "write one line per full run: one in suite, one in review-lanes when clean passes, two (clean-checkout then full) when clean fails."

[ $fail = 0 ] && echo "OK suite-record-test"
exit $fail
