#!/usr/bin/env bash
set -u
root=$(cd "$(dirname "$0")/../../../.." && pwd)
file="$root/skills/final-review/references/behaviour.md"
fail=0

item() {
  awk -v n="$1" '
    /^## Find/ { infind = 1; next }
    /^## / { infind = 0 }
    !infind { next }
    /^[0-9]+\. / { split($0, a, "."); on = (a[1] == n) }
    on { print }
  ' "$file"
}

need() {
  if ! item "$2" | grep -qF -- "$3"; then
    echo "FAIL $1: Find item $2 of skills/final-review/references/behaviour.md lacks \"$3\""
    echo "Fix: $4"
    fail=1
  fi
}

need US-2.AC1 1 "the normal path returning the wrong value" \
  "add \"the normal path returning the wrong value\" to item 1's Always consider list."

for t in "what the code left behind" "data saved" "messages sent" "outside calls made" \
  "For a script or command, the user is whoever runs it" "what it prints" \
  "whether it crashes or exits non-zero" "the files it writes"; do
  need US-2.AC2 2 "$t" \
    "item 2 must say to write what the code left behind (data saved, messages sent, outside calls made), and that for a script or command the user is whoever runs it, so what it prints, whether it crashes or exits non-zero, and the files it writes are its reply."
done
need US-2.AC2 3 "leaves wrong, duplicate or missing data behind while the reply looks fine" \
  "add \"leaves wrong, duplicate or missing data behind while the reply looks fine\" to item 3's bug list."
need US-2.AC2 3 "calling the code and then reading what it saved" \
  "in item 3, say that bug is reproduced by calling the code and then reading what it saved."

for t in "two calls at the same time" "a change between two calls" "a controlled clock" \
  "Drop a bug only if none of these reproduces it"; do
  need US-2.AC3 4 "$t" \
    "item 4 must say: if one call does not reproduce a bug, try two calls at the same time, a change between two calls, and a controlled clock; drop a bug only if none of these reproduces it."
done
if item 4 | grep -qF "Drop any you cannot reproduce"; then
  echo "FAIL US-2.AC3: Find item 4 of skills/final-review/references/behaviour.md still drops a bug after one failed call"
  echo "Fix: replace \"Drop any you cannot reproduce\" with the two-calls, change-between-calls and controlled-clock tries."
  fail=1
fi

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

- **Finding:** money or common is yes, and the index's `Base:` (also on a delta run, where `<BASE>` is `PREV`) gives a different reply; a `Base:` whose code and instructions cannot produce the input counts as giving a different reply. It fails the verdict and goes to the user in step 8.
- **Note:** everything else. One line under `### Notes` in `## Behaviour`: `file:line`, the state, and `older` or `neither`: a note is `older` only if the code and instructions at `Base:` can produce its input and give the same reply to it, otherwise it is `neither`. No ticket, no AC.
EOF
)
got_sort=$(awk '/^## Sort/ { on = 1 } on && /^Every finding/ { exit } on { print }' "$file")
if [ "$got_sort" != "$sort_text" ]; then
  echo "FAIL money-common: the Sort section of skills/final-review/references/behaviour.md changed"
  echo "Fix: restore the Sort section's finding and note rules as they were; new bug kinds use that sorting unchanged."
  fail=1
fi

sort_need() {
  if ! awk '/^## Sort/ { on = 1 } on' "$file" | tr '\n' ' ' | grep -qF -- "$2"; then
    echo "FAIL $1: the Sort section of skills/final-review/references/behaviour.md lacks \"$2\""
    echo "Fix: $3"
    fail=1
  fi
}

for t in "a count over rows that cannot hold the changed behaviour is no evidence" \
  "count only rows that can hold it, this review's own included" \
  "when no row can hold it, answer Common from the normal path" \
  'Common: yes|no (measured: 0 of 0 <what>; normal path: <reason>)'; do
  sort_need US-1.AC1 "$t" \
    "in the Sort section's Common paragraph, say a count over rows that cannot hold the changed behaviour is no evidence; count only rows that can hold it, this review's own included; when no row can hold it, answer Common from the normal path and write \"Common: yes|no (measured: 0 of 0 <what>; normal path: <reason>)\"."
done

for t in 'a note is `older` only if the code and instructions at `Base:` can produce its input and give the same reply to it' \
  'otherwise it is `neither`'; do
  sort_need US-1.AC2 "$t" \
    "on the Sort section's Note line, say a note is \`older\` only if the code and instructions at \`Base:\` can produce its input and give the same reply to it, otherwise it is \`neither\`."
done

sort_need US-1.AC3 'a `Base:` whose code and instructions cannot produce the input counts as giving a different reply' \
  "on the Sort section's Finding line, after \"gives a different reply\", say a \`Base:\` whose code and instructions cannot produce the input counts as giving a different reply, so a money or common bug only this branch can reach is a finding."

for t in '`wf check-review` fails a line with no measured count' \
  'a `carried from` line with no `file:line`, no real sha or a changed file' \
  'it does not check whether the counted rows can hold the changed behaviour, so check that yourself'; do
  sort_need US-1.AC4 "$t" \
    "end the Sort section's Common paragraph with: \`wf check-review\` fails a line with no measured count and a \`carried from\` line with no \`file:line\`, no real sha or a changed file; it does not check whether the counted rows can hold the changed behaviour, so check that yourself."
done
if awk '/^## Sort/ { on = 1 } on' "$file" | grep -qF "fails any line that breaks this"; then
  echo "FAIL US-1.AC4: the Sort section of skills/final-review/references/behaviour.md still says \`wf check-review\` \"fails any line that breaks this\""
  echo "Fix: replace \"fails any line that breaks this\" with what \`wf check-review\` checks (a measured count, and a \`carried from\` line's \`file:line\`, real sha and unchanged file), and say it does not check whether the counted rows can hold the changed behaviour."
  fail=1
fi

[ $fail = 0 ] && echo "OK behaviour-pass-test"
exit $fail
