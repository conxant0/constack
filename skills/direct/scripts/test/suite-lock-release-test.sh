#!/usr/bin/env bash
set -u
d=$(cd "$(mktemp -d)" && pwd -P)
other=
trap '[ -z "$other" ] || kill "$other" 2> /dev/null; rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL suite-lock-release-test: $1"; echo "Fix: $2"; fail=1; }
lib=$(cd "$(dirname "$0")/.." && pwd)/suite-lock.sh
. "$(dirname "$0")/lib-fixture.sh"
fx_repo "$d/r"

sleep 60 > /dev/null 2>&1 &
other=$!
(
  . "$lib"
  suite_lock_take "$d/r" > /dev/null || exit 3
  echo "$other" > "$suite_lock_dir/pid"
  suite_lock_release
)
rc=$?
[ "$rc" = 0 ] || bad "a run could not take the free turn of $d/r (exit $rc)" "make suite_lock_take take a free turn and return 0."
out=$(. "$lib"; SUITE_LOCK_LIMIT_SECONDS=0 suite_lock_take "$d/r" 2>&1); rc=$?
[ "$rc" = 2 ] || bad "a run gave back a turn that another live run (pid $other) had taken over, and a new run then got the turn (exit $rc): $out" \
  "in suite_lock_release, remove the lock folder only when its pid file holds this process's pid."

[ $fail = 0 ] && echo "OK suite-lock-release-test"
exit $fail
