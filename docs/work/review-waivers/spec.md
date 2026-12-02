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

Each change below is a change to what the behaviour pass instructions say, so it is a wording line with no test (main's rule since test-bloat, 2026-12-01). The final review checks each line against the branch diff.

## Changes without a test

- removal: the behaviour pass's wording test (behaviour-pass-test, whole file) and the comment mutation script with its test (mutate-copy, mutate-copy-test, whole files), as main's test-bloat already removed them; taken in by merging the base.
- wording: the behaviour pass instructions say a Common count over rows that cannot hold the changed behaviour is no evidence (the yes-proof case: "0 of 47 reviews have Tries yet"), that the count covers only rows that can hold it, this review's own included, and that when no row can hold it, Common is answered from the normal path and written as `Common: yes|no (measured: 0 of 0 <what>; normal path: <reason>)`.
- wording: the behaviour pass instructions say a note is `older` only if the code and instructions at `Base:` can produce its input and give the same reply to it, and otherwise it is `neither`.
- wording: the behaviour pass instructions say a bug whose money or common is yes and whose input only this branch's code or instructions can produce is a finding: a `Base:` that cannot produce the input counts as giving a different reply.
- wording: the behaviour pass instructions say `wf check-review` fails a line with no measured count and a `carried from` line with no `file:line`, no real sha or a changed file, say "it does not check whether the counted rows can hold the changed behaviour, so check that yourself", and no longer say it "fails any line that breaks this".

## Decisions

- Checks: no test. The repo's code rule forbids a test of a skill's wording (test-bloat, 2026-12-01), and the behaviour pass's wording test was deleted with it; the final review checks each wording line against the diff by reading (owner, 2026-12-02).
- No review-checker line bans "0 of", because 10 of 23 Behaviour lines in past reviews carry a zero count and several are legitimate (measured), so a mechanical ban would fail real reviews.
- The `older` rule replaces the old meaning in place, on the note line of the sort, so the instructions state it once.
- The finding rule gains one clause on its own line of the sort: a base that cannot produce the input counts as a different reply. Without it the `older` rule only renames a note, and a note never fails the verdict (owner, 2026-12-01). Money and common are still required.

## Out of Scope

- A pass over changed skill text for contradictions.
- The 5-bug cap.
- The yes-proof branch's own bugs.
- Changing the finder's money and common questions.
- A review-checker line that rejects zero counts.

## Manual check

1. Open the behaviour pass instructions and read the sort: the Common counting rule, the new `older` rule and the finding clause for an input the base cannot produce are all there, each in one place.
