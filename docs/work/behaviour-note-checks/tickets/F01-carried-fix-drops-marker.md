# F01 Carried-note Fix says to drop the marker after a re-run

Spec: docs/work/behaviour-note-checks/spec.md
Blocked by: none
Fixes: review.md `## Behaviour`, the finding at skills/build/scripts/wf:559 (re-running a changed carried note's probe as the Fix says leaves the marker, so the same line prints again)

## Delivers

- US-1.AC4: Given a note carried from S whose file changed between S and the reviewed commit, when the review checker runs, then the line it prints keeps US-1.AC2's `Fix:` and adds that after a re-run the reviewer drops `carried from <sha>` from the line; and given that note rewritten with the probe's output pasted and no `carried from`, it prints nothing about it.

## Files

- modify: skills/build/scripts/wf
- modify: skills/final-review/references/behaviour.md
- test: skills/build/scripts/test/check-review-warnings-test.sh

## Interfaces

- Consumes: `wf check-review <review.md> [head]` from skills/build/scripts/wf
- Produces: the changed-note line becomes `<f>:<n>: note carried from <sha> cites <path>, which changed between <sha> and the reviewed commit <end:0:9>. Fix: re-run the note's probe and paste its output, or drop the note. After a re-run, drop "carried from <sha>" from the line.` (with the note's sha filled in)

## Tests

### US-1.AC4
File: skills/build/scripts/test/check-review-warnings-test.sh
```bash
# after the US-1.AC2 [changed] block, reusing $C, $S, $E, $F
review_beh "$E" 'none' '### Notes' "$C"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 1 ] || bad "US-1.AC4 [changed] exit $rc, want 1: $out"
grep -qF "$F:$(lno "$C"): note carried from $S cites a.sh, which changed between $S and the reviewed commit ${E:0:9}. Fix: re-run the note's probe and paste its output, or drop the note. After a re-run, drop \"carried from $S\" from the line." <<<"$out" || bad "US-1.AC4 [fix text] line: $out"
P='- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither. Probe: `cat a.sh` -> 2'
review_beh "$E" 'none' '### Notes' "$P"
out=$("$wf" check-review "$F"); rc=$?
[ $rc = 0 ] || bad "US-1.AC4 [re-run, marker dropped] exit $rc, want 0: $out"
```

## Approach

- Append the new sentence after the existing `Fix:` text; do not reword it. The US-1.AC2 assertion (a `grep -qF` substring match) stays untouched, per the Fable ruling.
- behaviour.md: "else re-run its probe" becomes "else re-run its probe and write the note without `carried from`". This rides under the spec's Decision that the behaviour pass instructions state the carried rule.
- The new sentence must not contain "Range end" (/pr reads those lines as a stale range; see index Rulings).

## Constraints

- Every check prints a `Fix:`, and a check's own test asserts the `Fix:` text (CLAUDE.md, Code rules).
- Do not edit the existing US-1.AC2 assertion; changing it is an owner decision (decide.md, Escalate).

## Verify

`bash skills/build/scripts/test/check-review-warnings-test.sh ~/.local/share/constack/venv/bin/python3`

## Out of scope

- Everything except the carried-note `Fix:` sentence, its test, and the one behaviour.md clause.
