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

for subj in 'feat(US-1.AC1): fix per review' 'fix per review' 'docs: fix per review' 'chore: test(US-1.AC1): fix per review'; do
  later "$d/pre" "$subj" 'grep -qx 2 app.txt
grep -c 2 app.txt >/dev/null'
  [ $rc = 1 ] && grep -qF "$(today "$subj")" <<<"$out" || bad "subject '$subj' adding lines: exit $rc, want 1 and today's FAIL frozen line: $out"
done


later_in() {
  rm -rf "$1"; fx_repo "$1"; base=$(git -C "$1" rev-parse HEAD)
  fx_commit "$1" 'test(US-1.AC1): red' tests/ac1.sh 'grep -qx 2 app.txt' "$2" "$3" >/dev/null
  fx_commit "$1" 'feat(US-1.AC1): green' app.txt 2 >/dev/null
  sha=$(fx_commit "$1" "$fpr" "$2" "$3
$4")
  out=$("$s/check-red-green.sh" "$1" "$base" "$FX_VERIFY" 2>&1); rc=$?
}
marked() { echo "FAIL frozen US-1.AC1: ${sha:0:8} \"$fpr\" adds $1 to $2 after its red commit. Fix: a fix per review commit may only add tests or table rows; take the marker out."; }
TS="it('works', () => {
  expect(run()).toBe(2)
})"

for row in ".skip.|describe.skip.each([1])('x', () => {})" ".only.|it.only.each([1])('x', () => {})" \
  "skipIf(|it.skipIf(true)('x', () => {})" "runIf(|it.runIf(false)('x', () => {})" ".fails(|test.fails('x', () => {})" \
  "xit(|xit('x', () => {})" "xdescribe(|  xdescribe('x', () => {})" "xtest(|// xtest(" \
  "exit 0|	exit 0;" "return|  return  " "return|return;"; do
  m=${row%%|*} line=${row#*|}
  later_in "$d/mk2" tests/ac1.test.ts "$TS" "$line"
  want=$(marked "$m" tests/ac1.test.ts)
  [ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "fix per review adding '$line': exit $rc, want 1 and the one line '$want': $out"
done

for line in 'process.exit(1)' 'return result' 'if (!el) return' "it('more', () => expect(run()).toBe(2))"; do
  later_in "$d/ok2" tests/ac1.test.ts "$TS" "$line"
  [ $rc = 0 ] && ! grep -q '^FAIL frozen' <<<"$out" || bad "fix per review adding '$line': exit $rc, want 0 and no FAIL frozen line: $out"
done

later_in "$d/ord2" tests/ac1.test.ts "$TS" "xtest('a', () => {})
it.skip.each([1])('b', () => {})
it.todo('c')"
want=$(marked .todo\( tests/ac1.test.ts)
[ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "markers of both ACs name US-1.AC1's first: exit $rc: $out"

later_in "$d/ord3" tests/ac1.test.ts "$TS" "xtest('a', () => {})
it.skip.each([1])('b', () => {})"
want=$(marked .skip. tests/ac1.test.ts)
[ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "two US-1.AC2 markers name the first in the listed order: exit $rc: $out"

PY='def test_red():
    assert run() == 2'
for line in 'def test_red():' '    async def test_red(self):'; do
  later_in "$d/def2" tests/test_ac1.py "$PY" "$line
    pass"
  want="FAIL frozen US-1.AC1: ${sha:0:8} \"$fpr\" adds a second def test_red( to tests/test_ac1.py after its red commit. Fix: a fix per review commit may only add tests or table rows; give the new test a name the file does not have yet."
  [ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "fix per review adding '$line' again: exit $rc, want 1 and the one line '$want': $out"
done

later_in "$d/def3" tests/test_ac1.py "$PY" 'def test_red_more():
    assert run() == 2'
[ $rc = 0 ] && ! grep -q '^FAIL frozen' <<<"$out" || bad "fix per review adding def test_red_more(: exit $rc, want 0 and no FAIL frozen line: $out"

later_in "$d/def4" tests/test_ac1.py "$PY" 'def test_red():
    xit(1)'
want=$(marked xit\( tests/test_ac1.py)
[ $rc = 1 ] && [ "$(grep '^FAIL frozen' <<<"$out")" = "$want" ] || bad "a marker and a second def name the marker: exit $rc: $out"
[ $fail = 0 ] && echo "OK check-red-green-fix-per-review-test"; exit $fail
