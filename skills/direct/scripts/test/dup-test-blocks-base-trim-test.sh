#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL dup-test-blocks-base-trim-test: $*"; fail=1; }
. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)

SIX='beforeEach(() => {
  server.listen()
  signIn(user)
  vi.useFakeTimers()
  vi.setSystemTime(NOW)
})'
OLD=$(printf '%s\n' "$SIX" | sed 's/^  /	/; s/$/ 	 /')
fx_repo "$d/r"; fx_commit "$d/r" 'feat: old' __tests__/a.test.ts "$OLD" __tests__/b.test.ts "$OLD" >/dev/null
base=$(git -C "$d/r" rev-parse HEAD)
WRAP="describe('x', () => {
$(printf '%s\n' "$SIX" | sed 's/^/  /')
})"
fx_commit "$d/r" 'feat: wrap' __tests__/a.test.ts "$WRAP" __tests__/b.test.ts "$WRAP" >/dev/null
out=$(cd "$d/r" && "$s/dup-test-blocks" "$base" 2>&1); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "old blocks with tabs and trailing spaces at the base, reindented by the branch, printed (exit $rc): $out"

[ $fail = 0 ] && echo "OK dup-test-blocks-base-trim-test"; exit $fail
