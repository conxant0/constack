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

## Decisions

- Testing seams: the text of the behaviour pass's instructions, checked by the behaviour pass's existing wording test, which prints a `Fix:` line for each rule it finds missing (US-1.AC1, US-1.AC2).
- Check type: a wording test, not a review-checker line, because 10 of 23 Behaviour lines in past reviews carry a zero count and several are legitimate (measured), so a mechanical ban on "0 of" would fail real reviews.
- The `older` rule replaces the old meaning in place, on the note line of the sort, so the instructions state it once. The existing test that pins that line verbatim changes only on that line.
- The finding rule ("the base gives a different reply") is unchanged: the new `older` rule applies to notes only.

## Out of Scope

- A pass over changed skill text for contradictions.
- The 5-bug cap.
- The yes-proof branch's own bugs.
- Changing the finder's money and common questions, or the finding rule.
- A review-checker line that rejects zero counts.

## Manual check

1. Open the behaviour pass instructions and read the sort: the Common counting rule and the new `older` rule are both there, each in one place.
2. Run the behaviour pass's wording test: it prints `OK behaviour-pass-test`.
3. Delete the "this review's own included" words from the instructions and run the test again: it prints a FAIL line and a `Fix:` line, then restore the words.
