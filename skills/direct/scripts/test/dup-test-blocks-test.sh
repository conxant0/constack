#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL dup-test-blocks-test: $*"; fail=1; }

. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)
db=$s/dup-test-blocks
fix() { printf '%s: %s copied lines starting "%s". Fix: move the block into one shared test file and call it from each.' "$1" "$2" "$3"; }
mk() { local r=$1; shift; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD); fx_commit "$r" 'feat: x' "$@" >/dev/null; }
run() { local r=$1; shift; (cd "$r" && "$db" "$@") 2>&1; }

SIX='beforeEach(() => {
  server.listen()
  signIn(user)
  vi.useFakeTimers()
  vi.setSystemTime(NOW)
})'
mk "$d/a1" __tests__/b.test.ts "$SIX" __tests__/a.test.ts "$SIX"
out=$(run "$d/a1" "$base"); rc=$?
[ "$out" = "$(fix '__tests__/a.test.ts, __tests__/b.test.ts' 6 'beforeEach(() => {')" ] || bad "AC1 six lines in two files: got '$out'"
[ $rc = 0 ] || bad "AC1 flagged run exit $rc, want 0"

mk "$d/a1c" __tests__/a.test.ts 'const a = 1' __tests__/b.test.ts 'const b = 2'
out=$(run "$d/a1c" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC1 clean run: exit $rc, out '$out'"

TABS=$(printf '%s\n' "$SIX" | sed 's/^  /	/; s/$/  /')
mk "$d/a1t" __tests__/a.test.ts "$SIX" __tests__/b.test.ts "$TABS"
out=$(run "$d/a1t" "$base")
[ "$out" = "$(fix '__tests__/a.test.ts, __tests__/b.test.ts' 6 'beforeEach(() => {')" ] || bad "AC1 lines differing only in spaces and tabs at the ends match: got '$out'"

EIGHT="$SIX
afterEach(() => server.resetHandlers())
afterAll(() => server.close())"
mk "$d/a1l" tests/one.test.ts "$EIGHT" tests/two.test.ts "$EIGHT"
out=$(run "$d/a1l" "$base")
[ "$out" = "$(fix 'tests/one.test.ts, tests/two.test.ts' 8 'beforeEach(() => {')" ] || bad "AC1 eight-line run prints its full length once: got '$out'"

mk "$d/a1-3" __tests__/c.test.ts "$SIX" __tests__/a.test.ts "$SIX" __tests__/b.test.ts "$SIX"
out=$(run "$d/a1-3" "$base")
[ "$out" = "$(fix '__tests__/a.test.ts, __tests__/b.test.ts, __tests__/c.test.ts' 6 'beforeEach(() => {')" ] || bad "AC1 block in three files: got '$out'"

mk "$d/a1n" tests/a.test.ts "$EIGHT" tests/b.test.ts "$EIGHT" tests/c.test.ts "$SIX"
out=$(run "$d/a1n" "$base")
want="$(fix 'tests/a.test.ts, tests/b.test.ts' 8 'beforeEach(() => {')
$(fix 'tests/a.test.ts, tests/b.test.ts, tests/c.test.ts' 6 'beforeEach(() => {')"
[ "$out" = "$want" ] || bad "AC1 longer run in two of three files prints both lines: got '$out'"

PYSIX='client = make_client()
client.login(USER)
clock = FakeClock(NOW)
server = FakeServer()
server.start()
yield client'
mk "$d/a1o" tests/Zed/test_x.py "$PYSIX" tests/a/test_x.py "$PYSIX" tests/B/test_x.py "$PYSIX" \
  tests/p.test.ts "$EIGHT" tests/q.test.ts "$(printf 'zeta()\n%s\n' "$EIGHT")"
out=$(run "$d/a1o" "$base")
want="$(fix 'tests/B/test_x.py, tests/Zed/test_x.py, tests/a/test_x.py' 6 'client = make_client()')
$(fix 'tests/p.test.ts, tests/q.test.ts' 8 'beforeEach(() => {')"
[ "$out" = "$want" ] || bad "AC1 byte order by file list: got '$out'"

TWO="$PYSIX
zz
$SIX"
mk "$d/a1f" tests/a.test.ts "$TWO" tests/b.test.ts "$(printf '%s\nyy\n%s\n' "$PYSIX" "$SIX")"
out=$(run "$d/a1f" "$base")
want="$(fix 'tests/a.test.ts, tests/b.test.ts' 6 'beforeEach(() => {')
$(fix 'tests/a.test.ts, tests/b.test.ts' 6 'client = make_client()')"
[ "$out" = "$want" ] || bad "AC1 same file list sorted by first line: got '$out'"

[ $fail = 0 ] && echo "OK dup-test-blocks-test"; exit $fail
