# F02 AC2 test with a Range end behind HEAD

Spec: docs/work/behaviour-note-checks/spec.md
Blocked by: none
Fixes: review.md `## Acceptance criteria`, row US-1.AC2 (test checks the AC: no; mutations/US-1.AC2.diff compares against HEAD instead of the Range end and the test still passes)

## Delivers

- US-1.AC2: Given a review whose Range end is commit E and a note `- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from S)`, when `a.sh` differs between S and E, then the review checker exits 1, prints the note's line with a `Fix:` telling the reviewer to re-run the probe and paste its output or drop the note; and when `a.sh` is the same at S and E, it prints nothing about that note.

## Files

- test: skills/build/scripts/test/check-review-warnings-test.sh

## Interfaces

- Consumes: `wf check-review <review.md> [head]` from skills/build/scripts/wf

## Tests

### US-1.AC2
File: skills/build/scripts/test/check-review-warnings-test.sh
```bash
# A Range end E2 that is not HEAD: a.sh changes between S2 and E2, then HEAD puts it back,
# so S2..HEAD is unchanged while S2..E2 is changed; and the reverse case.
echo 1 > "$R/a.sh"; git -C "$R" commit -qam s2; S2=$(git -C "$R" rev-parse --short=7 HEAD)
echo 3 > "$R/a.sh"; git -C "$R" commit -qam e2; E2=$(git -C "$R" rev-parse HEAD)
echo 1 > "$R/a.sh"; git -C "$R" commit -qam back
C2="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $S2)"
review_beh "$E2" 'none' '### Notes' "$C2"
out=$("$wf" check-review "$F")
grep -qF "$F:$(lno "$C2"): note carried from $S2 cites a.sh, which changed between $S2 and the reviewed commit ${E2:0:9}." <<<"$out" || bad "US-1.AC2 [Range end behind HEAD] line: $out"
B2=$(git -C "$R" rev-parse --short=7 HEAD); echo 4 > "$R/a.sh"; git -C "$R" commit -qam later
C3="- a.sh:3: empty input prints nothing. Common: no (measured: 0 of 12 callers). neither (carried from $B2)"
review_beh "$B2" 'none' '### Notes' "$C3"
out=$("$wf" check-review "$F")
grep -qF "note carried from $B2" <<<"$out" && bad "US-1.AC2 [unchanged to Range end, changed after] flagged: $out"
```

## Approach

- Test-only: the code already compares against the Range end; this closes the gap the mutation shows. Both cases must fail with mutations/US-1.AC2.diff applied and pass without it.
- Range end lines may print for E2 or B2 being behind HEAD with a non-doc change since (a.sh is not docs); assert only on the carried-note line and its absence, not on the exit code, where that applies.
- Add only new cases; do not edit existing assertions.

## Constraints

- A check's own test asserts its `Fix:` text (CLAUDE.md, Code rules); the existing AC2 case already asserts the full `Fix:`.

## Verify

`bash skills/build/scripts/test/check-review-warnings-test.sh ~/.local/share/constack/venv/bin/python3`

## Out of scope

- Any change to skills/build/scripts/wf.
