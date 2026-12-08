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

quiet() { local label=$1; shift; mk "$d/q$((++qn))" "$@"; out=$(run "$d/q$qn" "$base"); rc=$?
  [ -z "$out" ] && [ $rc = 0 ] || bad "AC2 $label printed (exit $rc): $out"; }
qn=0
FIVE=$(printf '%s\n' "$SIX" | head -n 5)
quiet 'five lines in two test files' tests/a.test.ts "$FIVE" tests/b.test.ts "$FIVE"
GAP=$(printf '%s\n' "$SIX" | sed '3a\
')
quiet 'six lines with a blank line after the third' tests/a.test.ts "$GAP" tests/b.test.ts "$GAP"
IMP=$(printf '%s\n' "$SIX" | sed "3a\\
import { render } from 'x'")
quiet 'six lines with an import line after the third' tests/a.test.ts "$IMP" tests/b.test.ts "$IMP"
quiet 'one test file and one file that is not a test' tests/a.test.ts "$SIX" src/b.ts "$SIX"
quiet 'one Python and one TypeScript test file' tests/test_a.py "$SIX" tests/b.test.ts "$SIX"
fx_repo "$d/q-pre"; fx_commit "$d/q-pre" 'feat: old' tests/old.test.ts "$SIX" >/dev/null
base=$(git -C "$d/q-pre" rev-parse HEAD); fx_commit "$d/q-pre" 'feat: new' tests/new.test.ts "$SIX" >/dev/null
out=$(run "$d/q-pre" "$base"); [ -z "$out" ] || bad "AC2 a copy of lines another test file had before the branch printed: $out"
IMPORTS="import {
  render,
  screen,
  waitFor,
  within,
  act,
  cleanup,
} from '@/helpers'"
quiet 'an eight-line import list' tests/a.test.ts "$IMPORTS" tests/b.test.ts "$IMPORTS"
quiet 'six lines twice inside one test file' tests/a.test.ts "$(printf '%s\nmid()\n%s\n' "$SIX" "$SIX")"

mk "$d/a3" tests/a.test.ts "$SIX" tests/b.test.ts "$SIX"; mkdir -p "$d/feat3"
run "$d/a3" "$base" --log "$d/feat3" >/dev/null
run "$d/a3" "$base" --log "$d/feat3" >/dev/null
[ "$(cat "$d/feat3/check-warnings.log" 2>&1)" = 'dup-test-blocks final-review tests/a.test.ts, tests/b.test.ts: beforeEach(() => {' ] \
  || bad "AC3 log after two runs: $(cat "$d/feat3/check-warnings.log" 2>&1)"
out=$(run "$d/a3" "$base"); rc=$?
[ "$out" = "$(fix 'tests/a.test.ts, tests/b.test.ts' 6 'beforeEach(() => {')" ] && [ $rc = 0 ] || bad "AC3 no --log run: exit $rc, out '$out'"
[ -z "$(find "$d/a3" -name check-warnings.log)" ] || bad "AC3 no --log run wrote a log: $(find "$d/a3" -name check-warnings.log)"
out=$(run "$d/a3" "$base" --log "$d/nodir"); rc=$?
[ "$out" = "ERROR dup-test-blocks: --log directory $d/nodir does not exist. Fix: pass docs/work/<feature>, the folder holding the spec." ] && [ $rc = 2 ] \
  || bad "AC3 missing --log dir: exit $rc, out '$out'"
[ ! -e "$d/nodir" ] || bad "AC3 missing --log dir was created"
mkdir -p "$d/feat3e"
out=$(run "$d/a3" nosuchref --log "$d/feat3e"); rc=$?
[ "$out" = "ERROR dup-test-blocks: nosuchref is not a commit. Fix: pass the index's Base (e.g. origin/main), and run git fetch if it is a remote branch." ] && [ $rc = 2 ] \
  || bad "AC3 bad base: exit $rc, out '$out'"
orphan=$(git -C "$d/a3" commit-tree -m orphan "$(git -C "$d/a3" hash-object -t tree /dev/null)")
out=$(run "$d/a3" "$orphan" --log "$d/feat3e"); rc=$?
[ "$out" = "ERROR dup-test-blocks: cannot diff $orphan...HEAD. Fix: run git fetch --unshallow, or pass a Base that shares history with HEAD." ] && [ $rc = 2 ] \
  || bad "AC3 base with no shared history: exit $rc, out '$out'"
[ -z "$(ls -A "$d/feat3e")" ] || bad "AC3 an error run wrote to the log dir: $(ls -A "$d/feat3e")"
fx_repo "$d/a3n"
out=$(run "$d/a3n" HEAD); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC3 branch with no changes: exit $rc, out '$out'"


fx_repo "$d/a4"; fx_commit "$d/a4" 'feat: old' __tests__/a.test.ts "$SIX" __tests__/b.test.ts "$SIX" >/dev/null
base=$(git -C "$d/a4" rev-parse HEAD)
WRAP="describe('x', () => {
$(printf '%s\n' "$SIX" | sed 's/^/  /')
})"
fx_commit "$d/a4" 'feat: wrap' __tests__/a.test.ts "$WRAP" __tests__/b.test.ts "$WRAP" >/dev/null
out=$(run "$d/a4" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC4 old blocks reindented in two test files printed (exit $rc): $out"

fx_repo "$d/a4r"; fx_commit "$d/a4r" 'feat: old' __tests__/old.test.ts "$SIX" >/dev/null
base=$(git -C "$d/a4r" rev-parse HEAD)
git -C "$d/a4r" mv __tests__/old.test.ts __tests__/new.test.ts
fx_commit "$d/a4r" 'feat: rename and copy' __tests__/c.test.ts "$SIX" >/dev/null
out=$(run "$d/a4r" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC4 a renamed test file and a new copy printed (exit $rc): $out"

fx_repo "$d/a4n"; fx_commit "$d/a4n" 'feat: old' __tests__/a.test.ts "$SIX" >/dev/null
base=$(git -C "$d/a4n" rev-parse HEAD)
fx_commit "$d/a4n" 'feat: copies' __tests__/b.test.ts "$SIX" __tests__/c.test.ts "$SIX" >/dev/null
out=$(run "$d/a4n" "$base"); rc=$?
[ "$out" = "$(fix '__tests__/b.test.ts, __tests__/c.test.ts' 6 'beforeEach(() => {')" ] && [ $rc = 0 ] || bad "AC4 two new copies of an old block: exit $rc, got '$out'"

mk "$d/a5" "__tests__/my a.test.ts" "$SIX" "__tests__/my b.test.ts" "$SIX"
out=$(run "$d/a5" "$base"); rc=$?
[ "$out" = "$(fix '__tests__/my a.test.ts, __tests__/my b.test.ts' 6 'beforeEach(() => {')" ] && [ $rc = 0 ] || bad "AC5 test paths holding a space: exit $rc, got '$out'"

VIM="vi.mock('@/api', () => ({
  getA: vi.fn(),
  getB: vi.fn(),
  getC: vi.fn(),
  getD: vi.fn(),
}))"
mk "$d/a6" __tests__/a.test.ts "$VIM" __tests__/b.test.ts "$VIM"
out=$(run "$d/a6" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC6 a six-line vi.mock call in two test files printed (exit $rc): $out"
ONE=$(printf '%s\n' "$SIX" | sed "3a\\
vi.mock('@/api')")
mk "$d/a6o" __tests__/a.test.ts "$ONE" __tests__/b.test.ts "$ONE"
out=$(run "$d/a6o" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC6 six lines with a one-line vi.mock call after the third printed (exit $rc): $out"
mk "$d/a6b" __tests__/a.test.ts "$VIM
$SIX" __tests__/b.test.ts "$VIM
$SIX"
out=$(run "$d/a6b" "$base"); rc=$?
[ "$out" = "$(fix '__tests__/a.test.ts, __tests__/b.test.ts' 6 'beforeEach(() => {')" ] && [ $rc = 0 ] || bad "AC6 a vi.mock call then a copied block: exit $rc, got '$out'"
[ $fail = 0 ] && echo "OK dup-test-blocks-test"; exit $fail
