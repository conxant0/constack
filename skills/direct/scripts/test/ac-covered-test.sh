#!/usr/bin/env bash
set -u
fail=0
bad() { echo "FAIL ac-covered-test: $*"; fail=1; }
. "$(dirname "$0")/../ac-covered.sh"
spec=$'intro\n- US-1.AC1: a\n- US-1.AC2: b\n- US-2.AC7b: c\n  - US-3.AC1: nested, not an AC line\n- US-4.AC1: d\n- US-4.AC2: e'
subjects=$'test(US-1.AC1): refusal on a bad id\nproof(US-1.AC2): verify run\ntest(US-2.AC7): not 7b\nfeat: US-4.AC1\nfeat(US-4.AC2): green'

out=$(ac_uncovered "$subjects" - <<<"$spec"); rc=$?
[ "$out" = $'4 US-2.AC7b\n6 US-4.AC1\n7 US-4.AC2' ] || bad "prints \"<line> <id>\" only for ACs with no test(<id>): or proof(<id>): subject, from stdin with -; got: $out"
[ $rc = 1 ] || bad "exit $rc when it printed uncovered ACs, want 1"

all=$'test(US-1.AC1): red\ntest(US-1.AC2): guard\nproof(US-2.AC7b): curl output\ntest(US-4.AC1): x\nproof(US-4.AC2): y'
f=$(mktemp); trap 'rm -f "$f"' EXIT; printf '%s\n' "$spec" > "$f"
out=$(ac_uncovered "$all" "$f"); rc=$?
[ -z "$out" ] && [ $rc = 0 ] || bad "fully covered file: exit $rc, output: $out, want exit 0 and no output"

[ $fail = 0 ] && echo "PASS ac-covered-test"
exit $fail
