#!/usr/bin/env bash
set -u
fail=0
bad() { echo "FAIL test-reuse-test: $*"; fail=1; }
skill=$(cd "$(dirname "$0")/../.." && pwd)/SKILL.md

step=$(sed -n '/^4\. \*\*Per AC/,/^5\. /p' "$skill" | grep -m1 'Write one test that fails')
grep -qF 'Import a helper or fixture the tests already have instead of writing a copy.' <<<"$step" \
  || bad "US-2.AC1 the per-AC test step does not say to import an existing helper or fixture"
grep -qF 'An AC whose test differs from an existing test only in its data adds a case to that test (a parametrized row or table entry), in its own red or guard commit.' <<<"$step" \
  || bad "US-2.AC1 the per-AC test step does not say to add a case to an existing test"

rule=$(grep '^3\. \*\*Never edit' "$skill")
grep -qF "One more exception: a later red or guard commit in the same part may move a helper from that part's test file into a shared test file, or turn that part's test into a table test, as long as no assertion is removed or loosened." <<<"$rule" \
  || bad "US-2.AC2 hard rule 3 does not allow moving a helper or making a table test in a later red or guard commit"

[ $fail = 0 ] && echo "OK test-reuse-test"; exit $fail
