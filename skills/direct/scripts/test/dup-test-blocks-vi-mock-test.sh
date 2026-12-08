#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL dup-test-blocks-vi-mock-test: $*"; fail=1; }
. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)

SIX='beforeEach(() => {
  server.listen()
  signIn(user)
  vi.useFakeTimers()
  vi.setSystemTime(NOW)
})'
B="vi.mock('@/api')
$SIX"
fx_repo "$d/r"; base=$(git -C "$d/r" rev-parse HEAD)
fx_commit "$d/r" 'feat: x' __tests__/a.test.ts "$B" __tests__/b.test.ts "$B" >/dev/null
out=$(cd "$d/r" && "$s/dup-test-blocks" "$base" 2>&1); rc=$?
want='__tests__/a.test.ts, __tests__/b.test.ts: 6 copied lines starting "beforeEach(() => {". Fix: move the block into one shared test file and call it from each.'
[ "$out" = "$want" ] && [ $rc = 0 ] || bad "a one-line vi.mock call then a copied block: exit $rc, got '$out'"

[ $fail = 0 ] && echo "OK dup-test-blocks-vi-mock-test"; exit $fail
