# F01 state-machine logs one line per flagged file, stable under reorder

Spec: docs/work/fold-code-review/spec.md
Blocked by: none
Fixes: review.md `## Acceptance criteria` row US-1.AC4 (no: mutations/US-1.AC4.diff survives) and `## Behaviour` finding at skills/build/scripts/state-machine:61 (swapped lines write a second log line)

## Delivers

- US-1.AC4: Given the check flags a file during a final review, when the review records its warnings, then the feature's check-warnings log holds the line `state-machine final-review <path>: <names>` for that file, one line per flagged file; when the review runs again after a fix round that moved the flagged lines but kept the same file and names, the log still holds exactly one line for it; and the final review's instructions run the check at the structure step and tell the grader that a `state-machine` line is `real` when the named fields together mean one mode (they are set together or tested together to decide what to show or do), and `false alarm` otherwise.

## Files

- modify: skills/build/scripts/state-machine
- test: skills/build/scripts/test/state-machine-test.sh

## Interfaces

- Consumes: `wf warn-log <feature-dir> <check> <ticket-id> "<subject>: <text>"` from skills/build/scripts/wf (appends the line unless an exact copy is already in `<feature-dir>/check-warnings.log`)
- Produces: none (command line and stdout unchanged)

## Tests

### US-1.AC4
File: skills/build/scripts/test/state-machine-test.sh
```bash
# two flagged files in one run give two log lines, one per file
mk "$d/a4m" src/a.ts $'loading: boolean\nfailed: boolean' src/b.ts $'loading: boolean\nfailed: boolean'; mkdir -p "$d/feat4m"
run "$d/a4m" "$base" --log "$d/feat4m" >/dev/null
[ "$(grep -c '^state-machine final-review src/[ab].ts: ' "$d/feat4m/check-warnings.log")" = 2 ] \
  && grep -q '^state-machine final-review src/a.ts: ' "$d/feat4m/check-warnings.log" \
  && grep -q '^state-machine final-review src/b.ts: ' "$d/feat4m/check-warnings.log" \
  || bad "AC4 two flagged files: $(cat "$d/feat4m/check-warnings.log")"

# a fix round that swaps the two flagged lines (same file, same names) keeps exactly one log line
mk "$d/a4r" src/app.tsx "$TS_PAIR"; mkdir -p "$d/feat4r"
run "$d/a4r" "$base" --log "$d/feat4r" >/dev/null
fx_commit "$d/a4r" 'fix: swapped' src/app.tsx "$(printf '%s\n' "$TS_PAIR" | tac)" >/dev/null
run "$d/a4r" "$base" --log "$d/feat4r" >/dev/null
[ "$(grep -c '^state-machine final-review src/app.tsx: ' "$d/feat4r/check-warnings.log")" = 1 ] \
  || bad "AC4 swapped lines re-run: $(cat "$d/feat4r/check-warnings.log")"
```

## Approach

- The two-file block passes on today's code and fails with mutations/US-1.AC4.diff applied: commit it as `test(US-1.AC4): guard` with that diff under `Mutation:`. The swapped-lines block fails today: commit it as `test(US-1.AC4): red`.
- Stdout keeps first-seen order and spelling (US-1.AC1 is unchanged and its test must stay green). Only the logged names change: write them in one fixed order (for example sorted by their folded form) so a reorder gives the same line. This amends the Q1 ruling ("the stdout line cut before `. Fix:`") for the log line only; record it as a ruling.
- Any existing AC4 assertion on the exact log text (`state-machine final-review src/app.tsx: busy, error`) stays valid if the fixed order is sorted, since `busy, error` is already sorted.

## Constraints

- Every error a check prints carries a `Fix:` (project CLAUDE.md, Code rules).
- Stdout lines are exactly as US-1.AC1 states; exit 0 whether or not anything was flagged.
- `skills/build/scripts/wf` is not modified; dedup stays exact-match in `wf warn-log`.

## Verify

`bash skills/build/scripts/test/state-machine-test.sh`

## Out of scope

- The no-merge-base exit 0 and the trailing-assignment compare (review.md `### Notes`).
- Any change to stdout format, the mode-word list, or the markers.
