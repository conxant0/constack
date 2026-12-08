#!/usr/bin/env bash
set -u
s=$(cd "$(dirname "$0")/.." && pwd)
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
. "$s/test/lib-fixture.sh"
printf 'guard-patch=warn\n' > "$d/c.conf"; export CHECKS_CONF=$d/c.conf
fail=0
bad() { echo "FAIL check-red-green-marker-edge-test: $*"; fail=1; }
fpr='test(US-1.AC1): fix per review'

for row in 'xit(|_xit(1)' 'xdescribe(|2xdescribe(1)' 'xtest(|$xtest(1)'; do
  m=${row%%|*} line=${row#*|}
  r=$d/r; rm -rf "$r"; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD)
  fx_commit "$r" 'test(US-1.AC1): red' tests/ac1.sh 'grep -qx 2 app.txt' tests/ac1.test.ts "it('a', () => {})" >/dev/null
  fx_commit "$r" 'feat(US-1.AC1): green' app.txt 2 >/dev/null
  sha=$(fx_commit "$r" "$fpr" tests/ac1.test.ts "it('a', () => {})
$line")
  out=$("$s/check-red-green.sh" "$r" "$base" "$FX_VERIFY" 2>&1); rc=$?
  want="FAIL frozen US-1.AC1: ${sha:0:8} \"$fpr\" adds $m to tests/ac1.test.ts after its red commit. Fix: a fix per review commit may only add tests or table rows; take the marker out."
  [ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "fix per review adding '$line': exit $rc, want 1 and the one line '$want': $out"
done

[ $fail = 0 ] && echo "OK check-red-green-marker-edge-test"; exit $fail
