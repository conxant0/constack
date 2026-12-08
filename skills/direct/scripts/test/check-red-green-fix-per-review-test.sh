#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-fixture.sh"
printf 'guard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
bad() { echo "FAIL check-red-green-fix-per-review-test: $*"; fail=1; }

later() {
  rm -rf "$1"; fx_repo "$1"; base=$(git -C "$1" rev-parse HEAD)
  fx_commit "$1" 'test(US-1.AC1): red' tests/ac1.sh 'grep -qx 2 app.txt' >/dev/null
  fx_commit "$1" 'feat(US-1.AC1): green' app.txt 2 >/dev/null
  sha=$(fx_commit "$1" "$2" tests/ac1.sh "$3")
  out=$("$s/check-red-green.sh" "$1" "$base" "$FX_VERIFY" 2>&1); rc=$?
}
today() { echo "FAIL frozen US-1.AC1: ${sha:0:8} \"$1\" changed tests/ac1.sh after its red commit. Fix:"; }
fpr='test(US-1.AC1): fix per review'

later "$d/add" "$fpr" 'grep -qx 2 app.txt
grep -c 2 app.txt >/dev/null'
[ $rc = 0 ] && ! grep -q '^FAIL frozen' <<<"$out" || bad "fix per review adding lines: exit $rc, want 0 and no FAIL frozen line: $out"

later "$d/chg" "$fpr" 'grep -x 2 app.txt >/dev/null'
[ $rc = 1 ] && grep -qF "$(today "$fpr")" <<<"$out" || bad "fix per review changing a line: exit $rc, want 1 and today's FAIL frozen line: $out"

for m in '.skip(' '.only(' '.todo(' 'pytest.mark.skip' 'xfail'; do
  later "$d/mk" "$fpr" "grep -qx 2 app.txt
# it$m"
  want="FAIL frozen US-1.AC1: ${sha:0:8} \"$fpr\" adds $m to tests/ac1.sh after its red commit. Fix: a fix per review commit may only add tests or table rows; take the marker out."
  [ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "fix per review adding $m: exit $rc, want 1 and the one line '$want': $out"
done

later "$d/two" "$fpr" 'grep -qx 2 app.txt
# xfail here
# it.only( there'
want="FAIL frozen US-1.AC1: ${sha:0:8} \"$fpr\" adds .only( to tests/ac1.sh after its red commit. Fix: a fix per review commit may only add tests or table rows; take the marker out."
[ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "two markers name the first in the AC's order: exit $rc: $out"

later "$d/other" 'feat(US-1.AC1): more' 'grep -qx 2 app.txt
grep -c 2 app.txt >/dev/null'
[ $rc = 1 ] && grep -qF "$(today 'feat(US-1.AC1): more')" <<<"$out" || bad "another subject adding lines: exit $rc, want 1 and today's FAIL frozen line: $out"

for subj in 'feat(US-1.AC1): fix per review' 'fix per review' 'docs: fix per review'; do
  later "$d/pre" "$subj" 'grep -qx 2 app.txt
grep -c 2 app.txt >/dev/null'
  [ $rc = 1 ] && grep -qF "$(today "$subj")" <<<"$out" || bad "subject '$subj' adding lines: exit $rc, want 1 and today's FAIL frozen line: $out"
done

[ $fail = 0 ] && echo "OK check-red-green-fix-per-review-test"; exit $fail
