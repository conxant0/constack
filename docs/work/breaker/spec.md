# Each part's tests are broken on purpose before it merges

Status: approved
Branch: feature/breaker
Base: origin/main
Date: 2026-12-02

## Problem

On the ai-agent-pr1 run, 17 of 37 fix lines were weak tests: tests that stayed green when the code they cover was broken. Seven were caught by the first final review and eight more only by the second, each costing a build-and-review round (about 5.7 hours by commit times). /direct merges a part without anyone trying to break its tests, and the final review's graders are not told how to try.

## User stories

### US-1 Weak tests are caught before a part merges

As the /direct lead, I want each part's tests checked against changes that break its ACs before the part merges, so that weak tests are fixed at part time instead of in a second round after the final review.

- US-1.AC1: Given a part whose breaker result has the row `| US-1.AC2 | <sha> | no | Mutation: US-1.AC2.diff; <test command> |`, and the part's tests still pass with that patch applied, when the breaker check runs before the merge, then it exits 1, names US-1.AC2 and the patch, and prints a `Fix:` line saying to send it back to the helper for a test that fails on that patch.
- US-1.AC2: Given a part with no breaker result, or a breaker result missing a row for one of the part's ACs, when the breaker check runs, then it exits 1, names each AC without a row, and prints a `Fix:` line naming the breaker step.
- US-1.AC3: Given a part whose every row is graded `yes`, when the breaker check runs, then it exits 0.

## Changes without a test

- wording: /direct's steps say that before a part merges (solo: before its Suite step; fix lines too), a fresh breaker agent gets the part's ACs and diff without the helper's conversation, tries for each AC one production change that makes it false, runs the part's tests, writes the breaker result, and the lead runs the breaker check; a surviving patch goes back to the same helper, at most 2 tries, then the decision agent.
- wording: the breaker brief tells the breaker to pick its break from the six mistake types the grader brief lists.
- wording: a grader brief for the final review says a `yes` needs at least two tried breaks of what the AC's Then states, each caught by a test, and lists six mistake types to try, with one example each: `edge value`, `wrong default`, `partial match`, `missing case`, `wrong source`, `rule not passed on`.
- wording: the final review's step 4 says that when the index lists more than one part, the lead sends one grading agent per part in a single message, each given only that part's ACs and its own copy of the branch, and that with one part the lead grades alone; either way grading follows the grader brief.

## Decisions

- Reuse: an earlier build of US-1 and the breaker brief exists on branch feature/afk-fixes (merges 56a1b5b and bb9c2fa), and an earlier grader brief and step 4 text on feature/yes-proof (commit a96aae6 and the step 4 change in that branch). Port them onto main's current layout rather than rewriting; keep their tests' red-before-green order.
- Breaker result: one file per part, beside its patches under the feature's folder, holding a copy of the final review's acceptance-criteria table (`| AC | Red commit | Test checks the AC | Note |`). A `no` row's Note is `Mutation: <patch>; <test command>`.
- Breaker check: its own command, run before the merge beside the red and green check. It checks that every AC in the part has a row, then runs the existing mutation re-checker on the result, which applies each `no` patch, runs its command, and flags wording-only patches.
- The breaker does not re-check its own `yes` rows; the final review's end-of-run mutation check stays and catches a wrong `yes`.
- Once the helper's new test fails on a surviving patch, the breaker regrades that row `yes`.
- Testing seams: the breaker check's output and exit code on throwaway parts and breaker results.

## Out of Scope

- A known-failures baseline and the run-and-compare test command (feature/afk-fixes US-2 to US-5; cut 2026-12-02 after a second opinion: it caused 7 of that branch's 8 fix lines).
- Any check that reads a `Tries:` list in a review row (feature/yes-proof US-1; held until the graders' results are measured over 3 features).
- Changes to the final review's behaviour finder or its bug cap (separate spec).
- Random mutation tools such as mutmut (too slow, not tied to ACs).

## Manual check

1. On the next multi-part /direct run, a part whose test replaces the line it should check is held back: the breaker check exits 1 naming the AC, and the part merges only after the helper's new test fails on that patch.
2. On that feature's /final-review, the session starts one grading agent per part in one message.
