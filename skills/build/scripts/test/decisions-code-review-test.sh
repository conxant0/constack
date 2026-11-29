#!/usr/bin/env bash
# Checks the decision log says /code-review is not needed after /final-review.
set -u
root=$(cd "$(dirname "$0")/../../../.." && pwd)
file="$root/DECISIONS.md"
fail=0

hits=$(grep -nE "may (type|run) /code-review|/code-review (on|for) large branches" "$file")
if [ -n "$hits" ]; then
  printf '%s\n' "$hits"
  echo "FAIL US-3.AC1: DECISIONS.md still says the user may type /code-review on large branches"
  echo "Fix: remove that claim; /code-review is not needed after /final-review (see the 2026-11-29 entry)."
  fail=1
fi

entry=$(awk '/^## / { on = ($0 ~ /\(2026-11-29\)/) } on { print }' "$file")
if [ -z "$entry" ]; then
  echo "FAIL US-3.AC1: DECISIONS.md has no section headed with (2026-11-29)"
  echo "Fix: add a \"## <title> (2026-11-29)\" section at the end saying /code-review is not needed after /final-review, and why."
  fail=1
else
  for t in "/code-review" "not needed after" "/final-review" "state-machine check" "normal path" \
    "what the code leaves behind" "harder reproduction" "cleanups" "low-confidence findings" \
    "bugs no script reproduces" "on purpose"; do
    if ! printf '%s\n' "$entry" | grep -qF -- "$t"; then
      echo "FAIL US-3.AC1: the 2026-11-29 section of DECISIONS.md lacks \"$t\""
      echo "Fix: say there that /code-review is not needed after /final-review, naming the state-machine check, the behaviour pass's normal path, what the code leaves behind and harder reproduction, and that cleanups, low-confidence findings and bugs no script reproduces are dropped on purpose."
      fail=1
    fi
  done
fi

[ $fail = 0 ] && echo "OK decisions-code-review-test"
exit $fail
