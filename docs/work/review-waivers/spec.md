# The behaviour sort stops waiving bugs on empty evidence

Status: approved
Branch: feature/review-waivers
Base: origin/main
Date: 2026-12-01

## Problem

The final review's behaviour sort let two bugs through on evidence that could not have shown them. The yes-proof review called a bug rare from "0 of 47 reviews", when none of those 47 could hold the format that branch added, and it called a test-file wipe `older` because the base gave the same reply, when only that branch could produce the input.

## User stories

### US-1 Common and older rest on rows and inputs that can show the bug

As the owner, I want the behaviour sort to count only rows that can hold the changed behaviour, and to call a note older only when the base can produce its input, so that a bug is not waived on a count or a base reply that could never have shown it.

- US-1.AC1: Given the behaviour pass instructions, when a reviewer writes a Common count for a bug in a format this branch adds (the yes-proof case: "0 of 47 reviews have Tries yet"), then the instructions say a count over rows that cannot hold the changed behaviour is no evidence, that the count covers only rows that can hold it, this review's own included, and that when no row can hold it, Common is answered from the normal path and written as `Common: yes|no (measured: 0 of 0 <what>; normal path: <reason>)`.
- US-1.AC2: Given the behaviour pass instructions, when a reviewer labels a note whose input only this branch's code or instructions can produce (the yes-proof case: a `Tries:` tail that only the new format writes, which the base would run the same way), then the instructions say a note is `older` only if the code and instructions at `Base:` can produce its input and give the same reply to it, and otherwise it is `neither`.
- US-1.AC3: Given the behaviour pass instructions, when a reviewer sorts a bug whose money or common is yes and whose input only this branch's code or instructions can produce (the yes-proof case: the base runs a `Tries:` tail the same way, but nothing at the base writes one), then the instructions say it is a finding: a `Base:` that cannot produce the input counts as giving a different reply.
- US-1.AC4: Given the behaviour pass instructions, when a reviewer reads what `wf check-review` checks on a Behaviour line (the yes-proof case: `wf check-review` exits 0 on a note with `Common: no (measured: 0 of 47 reviews have Tries yet)`, a count over rows that cannot hold the changed behaviour), then the instructions say `wf check-review` fails a line with no measured count and a `carried from` line with no `file:line`, no real sha or a changed file, say "it does not check whether the counted rows can hold the changed behaviour, so check that yourself", and no longer say it "fails any line that breaks this".

## Decisions

- Testing seams: the text of the behaviour pass's instructions, checked by the behaviour pass's existing wording test, which prints a `Fix:` line for each rule it finds missing (US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4).
- Check type: a wording test, not a review-checker line, because 10 of 23 Behaviour lines in past reviews carry a zero count and several are legitimate (measured), so a mechanical ban on "0 of" would fail real reviews.
- The `older` rule replaces the old meaning in place, on the note line of the sort, so the instructions state it once. The existing test that pins the sort's Finding and Note lines verbatim changes only on those two lines.
- The finding rule gains one clause on its own line of the sort: a base that cannot produce the input counts as a different reply. Without it the `older` rule only renames a note, and a note never fails the verdict (owner, 2026-12-01). Money and common are still required.

## Out of Scope

- A pass over changed skill text for contradictions.
- The 5-bug cap.
- The yes-proof branch's own bugs.
- Changing the finder's money and common questions.
- A review-checker line that rejects zero counts.

## Manual check

1. Open the behaviour pass instructions and read the sort: the Common counting rule, the new `older` rule and the finding clause for an input the base cannot produce are all there, each in one place.
2. Run the behaviour pass's wording test: it prints `OK behaviour-pass-test`.
3. Delete the "this review's own included" words from the instructions and run the test again: it prints a FAIL line and a `Fix:` line, then restore the words.
