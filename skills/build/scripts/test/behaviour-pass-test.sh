#!/usr/bin/env bash
# Checks the behaviour pass's Find prompt items and that its money/common sorting stays as it is.
set -u
root=$(cd "$(dirname "$0")/../../../.." && pwd)
file="$root/skills/final-review/references/behaviour.md"
fail=0

# item N: the text of numbered item N in the Find section, up to the next item or heading.
item() {
  awk -v n="$1" '
    /^## Find/ { infind = 1; next }
    /^## / { infind = 0 }
    !infind { next }
    /^[0-9]+\. / { split($0, a, "."); on = (a[1] == n) }
    on { print }
  ' "$file"
}

# need NAME ITEM TEXT FIX: fail unless item ITEM holds TEXT.
need() {
  if ! item "$2" | grep -qF -- "$3"; then
    echo "FAIL $1: Find item $2 of skills/final-review/references/behaviour.md lacks \"$3\""
    echo "Fix: $4"
    fail=1
  fi
}

need US-2.AC1 1 "the normal path returning the wrong value" \
  "add \"the normal path returning the wrong value\" to item 1's Always consider list."

money_common=$(cat <<'EOF'
5. Answer two questions for each bug, yes or no:
   - **Money:** following the reply charges the customer again, loses what they paid for, or asks them to pay for something they already have.
   - **Common:** a user on the normal path meets it, with no unusual action and no database error, crash or size limit.
EOF
)
if [ "$(item 5)" != "$money_common" ]; then
  echo "FAIL money-common: Find item 5 of skills/final-review/references/behaviour.md changed"
  echo "Fix: restore item 5 to the money and common questions as they were; new bug kinds use that sorting unchanged."
  fail=1
fi

sort_text=$(cat <<'EOF'
## Sort

Re-run each probe yourself and answer money and common again from its output; where your answer differs from the finder's, yours stands. Drop a bug the spec's Decisions or Out of Scope chose on purpose. Then each bug is one of:

- **Finding:** money or common is yes, and the index's `Base:` (also on a delta run, where `<BASE>` is `PREV`) gives a different reply. It fails the verdict and goes to the user in step 8.
- **Note:** everything else. One line under `### Notes` in `## Behaviour`: `file:line`, the state, and `older` (same reply at `Base:`) or `neither`. No ticket, no AC.
EOF
)
got_sort=$(awk '/^## Sort/ { on = 1 } on && /^Every finding/ { exit } on { print }' "$file")
if [ "$got_sort" != "$sort_text" ]; then
  echo "FAIL money-common: the Sort section of skills/final-review/references/behaviour.md changed"
  echo "Fix: restore the Sort section's finding and note rules as they were; new bug kinds use that sorting unchanged."
  fail=1
fi

[ $fail = 0 ] && echo "OK behaviour-pass-test"
exit $fail
