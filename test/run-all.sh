#!/usr/bin/env bash
# Runs every test script. One fails on a non-zero exit or any line starting FAIL or SKIP. Exit 1 on any failure.
set -u
cd "$(dirname "$0")/.." || exit 1
fail=0
for t in test/*-test.sh; do
  out=$(bash "$t" 2>&1); rc=$?
  first=$(grep -m1 -E '^(FAIL|SKIP)' <<<"$out")
  if [ $rc = 0 ] && [ -z "$first" ]; then echo "ok   $t"; continue; fi
  echo "FAIL $t: exit $rc: ${first:-$(tail -n 1 <<<"$out")}. Fix: run bash $t and repair what it prints."
  fail=1
done
exit $fail
