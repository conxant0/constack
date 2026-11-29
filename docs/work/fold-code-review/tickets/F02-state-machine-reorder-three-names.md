# F02 state-machine reorder test covers three names

Spec: docs/work/fold-code-review/spec.md
Blocked by: none
Fixes: review.md `## Acceptance criteria` row US-1.AC4 (no: mutations/US-1.AC4.diff, a sort that only orders the first two names, keeps the suite green)

## Delivers

- US-1.AC4: Given the check flags a file during a final review, when the review records its warnings, then the feature's check-warnings log holds the line `state-machine final-review <path>: <names>` for that file, one line per flagged file; when the review runs again after a fix round that moved the flagged lines but kept the same file and names, the log still holds exactly one line for it; and the final review's instructions run the check at the structure step and tell the grader that a `state-machine` line is `real` when the named fields together mean one mode (they are set together or tested together to decide what to show or do), and `false alarm` otherwise.

## Files

- test: skills/build/scripts/test/state-machine-test.sh

## Interfaces

- Consumes: `mk <repo> <path> <content>...`, `fx_commit <repo> <msg> <path> <content>`, `run <repo> <args>...` and `bad <msg>` from skills/build/scripts/test/state-machine-test.sh
- Produces: none

## Tests

### US-1.AC4
File: skills/build/scripts/test/state-machine-test.sh
```bash
# a fix round that reorders three flagged names (same file, same names) keeps exactly one log line
mk "$d/a4t" src/a.ts $'saving: boolean\nloading: boolean\nerror: string | null'; mkdir -p "$d/feat4t"
run "$d/a4t" "$base" --log "$d/feat4t" >/dev/null
fx_commit "$d/a4t" 'fix: reordered' src/a.ts $'loading: boolean\nerror: string | null\nsaving: boolean' >/dev/null
run "$d/a4t" "$base" --log "$d/feat4t" >/dev/null
[ "$(grep -c '^state-machine final-review src/a.ts: ' "$d/feat4t/check-warnings.log")" = 1 ] \
  || bad "AC4 three names reordered re-run: $(cat "$d/feat4t/check-warnings.log")"
```

## Approach

- Place the block right after the existing `a4r` swapped-lines block. It passes on today's code (measured: one line `src/a.ts: error, loading, saving`) and fails with mutations/US-1.AC4.diff applied (measured: a second line `src/a.ts: loading, saving, error`): commit it as `test(US-1.AC4): guard` with that diff under `Mutation:`.

## Constraints

- Every error a check prints carries a `Fix:` (project CLAUDE.md, Code rules).
- No production file changes; existing tests stay as they are.

## Verify

`bash skills/build/scripts/test/state-machine-test.sh`

## Out of scope

- The two-spellings, quoted-path, no-merge-base and compare-then-assign notes in review.md `### Notes`.
- Any change to skills/build/scripts/state-machine.
