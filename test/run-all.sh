#!/usr/bin/env bash
# A script fails on a non-zero exit or any line starting FAIL or SKIP. Exit 1 on any failure.
set -u
cd "$(dirname "$0")/.." || exit 1
to=; command -v timeout >/dev/null && to="timeout 600" # stock macOS has no timeout
fail=0
for t in test/lint-portable.sh test/lint-skill-paths.sh skills/*/scripts/test/*-test.sh test/*-test.sh; do
  [ -f "$t" ] || continue
  out=$($to bash "$t" 2>&1); rc=$?
  first=$(grep -m1 -E '^(FAIL|SKIP)' <<<"$out")
  if [ $rc = 0 ] && [ -z "$first" ]; then echo "ok   $t"; continue; fi
  echo "FAIL $t: exit $rc: ${first:-$(tail -n 1 <<<"$out")}. Fix: run bash $t and repair what it prints."
  fail=1
done
exit $fail
