#!/usr/bin/env bash
set -u
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
fail=0
bad() { echo "FAIL dup-test-helpers-test: $*"; fail=1; }

. "$(dirname "$0")/lib-fixture.sh"; s=$(cd "$(dirname "$0")/.." && pwd)
dh=$s/dup-test-helpers
fix() { printf '%s: %s. Fix: move %s into one shared test file (conftest.py for pytest fixtures, a shared helpers module for the rest) and import it from there.' "$1" "$2" "$2"; }
mk() { local r=$1; shift; fx_repo "$r"; base=$(git -C "$r" rev-parse HEAD); fx_commit "$r" 'feat: x' "$@" >/dev/null; }
run() { local r=$1; shift; (cd "$r" && "$dh" "$@") 2>&1; }

REPLY='def reply(text):
    return text'

mk "$d/a1" tests/test_b.py "$REPLY" tests/test_a.py "$REPLY"
out=$(run "$d/a1" "$base"); rc=$?
[ "$out" = "$(fix 'tests/test_a.py, tests/test_b.py' reply)" ] || bad "AC1 reply in two test files: got '$out'"
[ $rc = 0 ] || bad "AC1 flagged run exit $rc, want 0"

mk "$d/a1c" tests/test_a.py 'x = 1' tests/test_b.py 'y = 2'
out=$(run "$d/a1c" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC1 clean run: exit $rc, out '$out'"

TWO='def reply(text):
    return text


class FakeModel:
    pass'
mk "$d/a1t" tests/test_a.py "$TWO" tests/test_b.py "$TWO" tests/test_c.py "$REPLY"
out=$(run "$d/a1t" "$base")
grep -qxF "$(fix 'tests/test_a.py, tests/test_b.py, tests/test_c.py' reply)" <<<"$out" || bad "AC1 reply in three files, want all three listed, got: $out"
grep -qxF "$(fix 'tests/test_a.py, tests/test_b.py' FakeModel)" <<<"$out" || bad "AC1 FakeModel in two files, got: $out"
[ "$(grep -c . <<<"$out")" = 2 ] || bad "AC1 two names, want two lines, got: $out"

fx_repo "$d/a1m"; fx_commit "$d/a1m" 'feat: one' tests/test_a.py "$REPLY" tests/old.py 'class Box:
    def reply(text):
        return text' >/dev/null
base=$(git -C "$d/a1m" rev-parse HEAD)
git -C "$d/a1m" mv tests/test_a.py tests/test_c.py
fx_commit "$d/a1m" 'feat: two' tests/old.py 'def reply(text):
    return text' >/dev/null
out=$(run "$d/a1m" "$base")
[ "$out" = "$(fix 'tests/old.py, tests/test_c.py' reply)" ] || bad "AC1 a moved file and a re-indented definition count: got '$out'"

TSX='function reply(text: string) {
  return text
}
const render = (x: number) => x
const build = function (x: number) { return x }'
mk "$d/a1ts" src/a.test.tsx "$TSX" web/__tests__/b.ts "$TSX"
out=$(run "$d/a1ts" "$base")
for n in reply render build; do
  grep -qxF "$(fix 'src/a.test.tsx, web/__tests__/b.ts' "$n")" <<<"$out" || bad "AC1 TS helper $n not flagged, got: $out"
done
[ "$(grep -c . <<<"$out")" = 3 ] || bad "AC1 TS three names, want three lines, got: $out"

PFX='export function alpha() {}
async function beta() {}
export async function gamma() {}
export const delta = async () => 1
const epsilon = async function () { return 1 }
export const zeta = (a: number): number => a'
mk "$d/a1p" tests/one.test.ts "$PFX" tests/two.spec.js "$PFX"
out=$(run "$d/a1p" "$base")
want=$(for n in alpha beta delta epsilon gamma zeta; do fix 'tests/one.test.ts, tests/two.spec.js' "$n"; echo; done)
[ "$out" = "$want" ] || bad "AC1 export and async prefixes count, lines sorted by name: got '$out'"

mk "$d/a1o" tests/Zed/test_x.py "$REPLY" tests/a/test_x.py "$REPLY" tests/B/test_x.py "$REPLY" \
  tests/a.test.ts 'function reply() {}' tests/b.test.ts 'function reply() {}' \
  tests/test_q.py 'class Zoo: pass' tests/test_r.py 'class Zoo: pass' tests/test_q2.py 'def Ant(): pass' tests/test_r2.py 'def Ant(): pass'
out=$(run "$d/a1o" "$base")
want="$(fix 'tests/test_q2.py, tests/test_r2.py' Ant)
$(fix 'tests/test_q.py, tests/test_r.py' Zoo)
$(fix 'tests/B/test_x.py, tests/Zed/test_x.py, tests/a/test_x.py' reply)
$(fix 'tests/a.test.ts, tests/b.test.ts' reply)"
[ "$out" = "$want" ] || bad "AC1 byte order: names, then file lists, one line per language group: got '$out'"

quiet() { local label=$1; shift; mk "$d/q$((++qn))" "$@"; out=$(run "$d/q$qn" "$base"); rc=$?
  [ -z "$out" ] && [ $rc = 0 ] || bad "AC2 $label printed (exit $rc): $out"; }
qn=0
quiet 'one Python and one TypeScript copy' tests/test_a.py "$REPLY" tests/a.test.ts 'function reply(text: string) { return text }'
fx_repo "$d/q-pre"; fx_commit "$d/q-pre" 'feat: old' tests/test_old.py "$REPLY" >/dev/null
base=$(git -C "$d/q-pre" rev-parse HEAD); fx_commit "$d/q-pre" 'feat: new' tests/test_new.py "$REPLY" >/dev/null
out=$(run "$d/q-pre" "$base"); [ -z "$out" ] || bad "AC2 a copy of a helper another test file had before the branch printed: $out"
quiet 'two test functions' tests/test_a.py 'def test_sends(client):
    assert client' tests/test_b.py 'def test_sends(client):
    assert client'
quiet 'two test classes' tests/test_a.py 'class TestSends:
    pass' tests/test_b.py 'class TestSends:
    pass'
quiet 'two files that are not tests' src/a.py "$REPLY" src/b.py "$REPLY"
quiet 'indented definitions' tests/test_a.py 'class Box:
    def reply(text):
        return text' tests/test_b.py 'def outer():
    def reply(text):
        return text'
quiet 'a const that is not a function' tests/a.test.ts 'const api = vi.mocked(sendMessage)' tests/b.test.ts 'const api = vi.mocked(sendMessage)'
quiet 'a const whose value only passes an arrow to a call' tests/a.test.ts 'const rows = (items as Row[]).map((r) => r.id)' tests/b.test.ts 'const rows = (items as Row[]).map((r) => r.id)'
quiet 'export default function' tests/a.test.ts 'export default function reply() {}' tests/b.test.ts 'export default function reply() {}'

mk "$d/a3" tests/test_a.py "$REPLY" tests/test_b.py "$REPLY"; mkdir -p "$d/feat3"
run "$d/a3" "$base" --log "$d/feat3" >/dev/null
run "$d/a3" "$base" --log "$d/feat3" >/dev/null
[ "$(cat "$d/feat3/check-warnings.log" 2>&1)" = 'dup-test-helpers final-review tests/test_a.py, tests/test_b.py: reply' ] \
  || bad "AC3 log after two runs: $(cat "$d/feat3/check-warnings.log" 2>&1)"
skill=$s/../../final-review/SKILL.md
s5b=$(grep '^5b\. ' "$skill"); s7=$(grep '^7\. ' "$skill"); s8=$(sed -n '/^8\. /,/^9\. /p' "$skill")
grep -qF 'scripts/dup-test-helpers "$BASE" --log docs/work/<feature>` with the index'"'"'s Base, also on a delta run' <<<"$s5b" \
  || bad "AC3 SKILL.md step 5b does not run dup-test-helpers with --log on every run"
grep -qF 'a `dup-test-helpers` line is `real` when the copies do the same job, and `false alarm` when the same name does different things' <<<"$s7" \
  || bad "AC3 SKILL.md step 7 does not tell the grader how to grade a dup-test-helpers line"
grep -qF 'a `real` `dup-test-helpers` line: its fix line logs `wf ruling <index> "<F id> (final-review): <test files> may change: move <name> into one shared test file"`' <<<"$s8" \
  || bad "AC3 SKILL.md step 8 does not log a ruling that the named test files may change"
grep -qi 'duplicated test helpers' "$s/../references/quality-reviewer.md" \
  && bad "AC3 quality-reviewer.md still logs duplicated test helpers"

mk "$d/a4" tests/test_a.py "$REPLY" tests/test_b.py "$REPLY"
out=$(run "$d/a4" "$base"); rc=$?
[ "$out" = "$(fix 'tests/test_a.py, tests/test_b.py' reply)" ] && [ $rc = 0 ] || bad "AC4 no --log run: exit $rc, out '$out'"
[ -z "$(find "$d/a4" -name check-warnings.log)" ] || bad "AC4 no --log run wrote a log: $(find "$d/a4" -name check-warnings.log)"
out=$(run "$d/a4" "$base" --log "$d/nodir"); rc=$?
[ "$out" = "ERROR dup-test-helpers: --log directory $d/nodir does not exist. Fix: pass docs/work/<feature>, the folder holding the spec." ] && [ $rc = 2 ] \
  || bad "AC4 missing --log dir: exit $rc, out '$out'"
[ ! -e "$d/nodir" ] || bad "AC4 missing --log dir was created"
mkdir -p "$d/feat4e"
out=$(run "$d/a4" nosuchref --log "$d/feat4e"); rc=$?
[ "$out" = "ERROR dup-test-helpers: nosuchref is not a commit. Fix: pass the index's Base (e.g. origin/main), and run git fetch if it is a remote branch." ] && [ $rc = 2 ] \
  || bad "AC4 bad base: exit $rc, out '$out'"
orphan=$(git -C "$d/a4" commit-tree -m orphan "$(git -C "$d/a4" hash-object -t tree /dev/null)")
out=$(run "$d/a4" "$orphan" --log "$d/feat4e"); rc=$?
[ "$out" = "ERROR dup-test-helpers: cannot diff $orphan...HEAD. Fix: run git fetch --unshallow, or pass a Base that shares history with HEAD." ] && [ $rc = 2 ] \
  || bad "AC4 base with no shared history: exit $rc, out '$out'"
[ -z "$(ls -A "$d/feat4e")" ] || bad "AC4 an error run wrote to the log dir: $(ls -A "$d/feat4e")"
for args in '' "$base --log" "$base --log ''"; do
  out=$(eval run '"$d/a4"' $args); rc=$?
  [ "$out" = 'ERROR dup-test-helpers: wrong arguments. Fix: run dup-test-helpers <BASE> [--log <feature-dir>] from the repo root.' ] && [ $rc = 2 ] \
    || bad "AC4 wrong arguments '$args': exit $rc, out '$out'"
done
fx_repo "$d/a4n"
out=$(run "$d/a4n" HEAD); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC4 branch with no changes: exit $rc, out '$out'"

mk "$d/a5" __tests__/a.test.ts 'const pair = (
  left: string,
  right: string,
): Pair => ({ left, right })' __tests__/b.test.ts 'const pair = (left: string, right: string): Pair => ({ left, right })'
out=$(run "$d/a5" "$base"); rc=$?
[ "$out" = "$(fix '__tests__/a.test.ts, __tests__/b.test.ts' pair)" ] && [ $rc = 0 ] || bad "AC5 wrapped arrow helper: exit $rc, got '$out'"
TOTAL='const total = (
  1 +
  2
)'
mk "$d/a5c" __tests__/a.test.ts "$TOTAL" __tests__/b.test.ts "$TOTAL"
out=$(run "$d/a5c" "$base"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "AC5 wrapped non-arrow const printed (exit $rc): $out"

[ $fail = 0 ] && echo "OK dup-test-helpers-test"; exit $fail
