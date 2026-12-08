#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-fixture.sh"
printf 'guard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
bad() { echo "FAIL check-red-green-review-subject-test: $*"; fail=1; }

for subj in 'test(US-1.AC1): fix per review and more' 'test(US-1.AC1): fix per reviewer'; do
  r=$d/r; rm -rf "$r"; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
  fx_commit "$r" 'test(US-1.AC1): red' tests/ac1.sh 'grep -qx 2 app.txt' >/dev/null
  fx_commit "$r" 'feat(US-1.AC1): green' app.txt 2 >/dev/null
  sha=$(fx_commit "$r" "$subj" tests/ac1.sh 'grep -qx 2 app.txt
grep -c 2 app.txt >/dev/null')
  out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" 2>&1); rc=$?
  want="FAIL frozen US-1.AC1: ${sha:0:8} \"$subj\" changed tests/ac1.sh after its red commit. Fix:"
  [ $rc = 1 ] && grep -qF "$want" <<<"$out" || bad "subject '$subj' adding lines: exit $rc, want 1 and today's FAIL frozen line: $out"
done

[ $fail = 0 ] && echo "OK check-red-green-review-subject-test"; exit $fail
