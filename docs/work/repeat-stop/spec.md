# A criterion that fails the final review again gets a decision, not another fix line

Status: approved
Branch: feature/repeat-stop
Base: origin/main
Date: 2026-12-04

## Problem

When the final review grades a criterion's test too weak, it writes a fix line without asking anyone, the build tightens the test, and the next review grades the same criterion again. Nothing counts how often one criterion has come back, so a criterion whose promise the tests cannot see (a colour, a border, what a screen reader says) loops with no end. Measured on ai-agent-a3-look, 2026-12-04: three criteria took 8 fix lines and about 4 hours 40 minutes of machine time, the last 4 hours with no product code changed. The owner builds unattended, so the cure must not stop the run: the decision agent decides a repeat, at most three rounds go into one criterion, and the owner reviews the decisions at the end.

## User stories

### US-1 A repeat failure is decided once and cannot loop

As the owner, I want a criterion that fails the review again to be decided by the decision agent, with one more tightening at most, so that an unattended run neither loops on it nor stops for me.

- US-1.AC1: Given a build index whose fix line F03 lists US-1.AC2 and whose `fixes:` reads `review.md Acceptance criteria row US-1.AC2`, and a review that grades US-1.AC2 `no`, when the repeat check runs on that index and review, then it exits 1 and prints one line that names US-1.AC2 and F03 and ends with a Fix saying: write no fix line for it yet, send it to the decision agent to choose between tightening the test once more and moving what the test cannot see to the Manual check and Out of Scope, and name the Manual check step that already covers it, or say that none does. Given the review also grades US-1.AC6 `no` and fix line F10 lists US-1.AC6 and cites its review row, then it prints two lines, US-1.AC2 first as the review orders them, each ending with that Fix, and exits 1. Given F03's `fixes:` reads instead `review.md Acceptance criteria rows US-1.AC1, US-1.AC2 (a stricter check)`, or `review.md Acceptance criteria, US-1.AC2 row`, then it prints the same one line for US-1.AC2 and exits 1.
- US-1.AC2: Given a review that grades US-1.AC2 `no`, when the repeat check runs on an index where no fix line lists US-1.AC2, or where the only fix line listing it is F07 with `fixes:` naming a pull request comment, or where the only fix line citing a review row lists US-1.AC21 and cites the row of US-1.AC21, or where a fix line lists both US-1.AC2 and US-1.AC3 but cites only the row of US-1.AC3, then it exits 0 and prints nothing. Given a review that grades no criterion `no` and an index with a Parts section, then it exits 0 and prints nothing whatever fix lines and Rulings lines that index holds.
- US-1.AC3: Given the index and review of US-1.AC1's first case plus a Rulings line `US-1.AC2 (fable): repeat, chose: tighten`, when the repeat check runs, then it exits 0 and prints nothing.
- US-1.AC4: Given the index of US-1.AC3 with a further fix line F09, below F03 in the Parts list, that lists US-1.AC2 and cites its review row, and a review that grades US-1.AC2 `no`, when the repeat check runs, then it exits 1 and prints one line that names US-1.AC2 and F09 and ends with a Fix saying: the one extra tightening is used, write no fix line, and the decision agent moves what the test cannot see to the Manual check and Out of Scope.
- US-1.AC5: Given an index with fix line F03 for US-1.AC2 citing its review row and a Rulings line `US-1.AC2 (fable): repeat, chose: manual check`, and a review that still grades US-1.AC2 `no`, when the repeat check runs, then it exits 1 and prints one line that names US-1.AC2 and ends with a Fix saying: it failed again after it was moved to the Manual check, write no fix line, and ask the owner.
- US-1.AC6: Given no arguments, or an index that cannot be read, or a review that cannot be read, or an index with no Parts section, when the repeat check runs, then it exits 2 and prints one line with a Fix saying to pass the feature's index and its review.

## Changes without a test

- wording: the final review's fail step runs the repeat check before it writes any fix line for a failed criterion. A criterion the check prints gets no fix line until the check's Fix is done.
- wording: on a "choose" line the final review sends the criterion to the decision agent with the change that beat its tests. The decision agent picks "tighten" when that change is one a builder could make by accident and the test can see it where the spec says the criterion is tested; otherwise it picks "manual check". Either way it names the Manual check step that covers the criterion, or adds one.
- wording: the final review logs the decision in the index's Rulings as `<criterion id> (fable): repeat, chose: <tighten or manual check>; step: <the Manual check step>; why: <one sentence>`. On "tighten" it then writes the fix line. On "manual check" it rewords the criterion so its Then states only what the test reads, adds the Out of Scope line, commits that spec change alone with its sha in the ruling, writes no fix line, and grades the criterion again against its new wording.
- wording: the decision rules say a repeat decision is the decision agent's, not an escalation, and that it never deletes or loosens a test that exists. Their escalation list gains one item: a criterion that fails again after it was moved to the Manual check.

## Decisions

- Data: the check reads two things. From the review, the criteria graded `no`, in the review's order. From the index, the fix lines under Parts that list a criterion and cite that criterion's review row, and the Rulings lines that record a repeat decision for it.
- Matching: a fix line counts for a criterion when it lists that criterion's id and its `fixes:` text holds "Acceptance criteria" and, anywhere in it, the same id. Ids match whole. A fix line that lists two criteria counts for each one whose id its `fixes:` text holds. This covers the three ways past reviews cited a row: `Acceptance criteria row US-1.AC2`, `Acceptance criteria rows US-1.AC1, US-1.AC2 (...)` and `Acceptance criteria, US-1.AC2 row`.
- A fix line that cites anything other than the criterion's review row (a pull request comment, a verify row, a security or behaviour finding) does not count: it was not written for a weak test.
- A dropped fix line is one whose line is gone from the Parts list, so it does not count. The check invents no marker for it (the drop was already the owner's decision).
- The three lines, by state. A criterion with a "manual check" decision that is graded `no`: the "ask the owner" line. Otherwise, with no "tighten" decision and at least one counted fix line: the "choose" line. With a "tighten" decision: nothing while it has one counted fix line, the "used" line once it has two or more.
- Each line names the counted fix line lowest in the Parts list.
- At most three rounds go into one criterion: the first fix line, one tightening the decision agent may grant, then it leaves the tests.
- The owner sees every repeat decision at the end: the build's hand-off and the unattended run's alert already list each Rulings line marked `(fable)`. Undoing a "manual check" decision is reverting its one spec commit.
- The owner's rule that only they may weaken a check changes by this much: the decision agent may move a promise from a test to the Manual check on a repeat (the owner's choice, 2026-12-04). Deleting or loosening a test stays the owner's.
- Testing seams: every AC is checked by running the repeat check as a command on a small index and review written for the test, reading its exit code and printed lines.

## Out of Scope

- A spec check that flags a criterion about a look or a screen reader with no Manual check step (later, if repeat decisions keep showing up).
- Tests that read real browser styles in any product repo, and "check it in a real browser" as a choice for the decision agent (costly, per product, and no help for screen readers).
- Telling the grader or the breaker to read the spec's Decisions, or limiting which changes they may try (a prompt rule with no check).
- A cap on the breaker's own tries inside one build (it already has one, per part).
- Any change to the ai-agent-a3-look spec, index or tests (the owner decides that branch by hand).
- The "Breaker fresh try" item in the to-do list: not built here, and it would add tries to a loop like this one.

## Manual check

1. Run the repeat check on the index and review at the tip of the ai-agent-a3-look branch: it exits 1 and prints three "choose" lines, naming US-1.AC1 with F11, US-1.AC2 with F12 and US-1.AC6 with F13.
2. Run it on the index and review of a feature that passed its final review and whose index has a Parts section: it exits 0 and prints nothing.
3. After the next unattended feature with a repeat: the end summary lists the decision with its Manual check step, and no criterion has more than three fix lines for a weak test.
