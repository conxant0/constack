# Fewer review rounds: test-only findings stop costing a whole round

Status: approved
Branch: feature/fewer-rounds
Base: origin/main
Date: 2026-12-09

## Problem

The owner's features take many review rounds, and most of the extra rounds change no product code. Measured 2026-12-09 on six merged app features (ai-agent-pr2, pr3, pr4, pr5, a3-look and durable-limit): 8 review rounds changed zero product lines and took 636 minutes of clock time between one review and the next; the 4 of them with session logs cost 10.9M weighted tokens, 16% of what those four features spent. The rounds came from two kinds of finding: a test too weak to see a wrong change (17 of 48 fix lines) and a test helper or block copied into two test files (9 of 48). A replay of two of those weak-test fixes, done as one small agent task with the saved wrong change in hand, took 66 and 70 seconds and 0.15M tokens each, against 32 and 52 minutes and 1.35M and 3.15M tokens for the rounds that built them. Two of the 8 rounds (a3-look) came before the repeat limit of 2026-12-04 and would be shorter today, so the saving on future features is smaller than these totals. A count of repeated full test runs could not be trusted (two counting methods gave 120 and 17), because no run leaves a record.

## User stories

### US-1 Copied test code is settled before the final review starts

As the owner, I want a copied test helper, a copied test block or a hidden mode to be fixed or ruled on during the build, so that the final review never fails for one.

- US-1.AC1: Given a feature whose index marks every part done, when the final review's entry check runs, then it exits 1 and prints one line per warning, each naming the check, the files and the name or first copied line, and each ending with a Fix saying to move the code into one shared place (for a hidden mode: one explicit status) or to record the warning in the index's Rulings as a false alarm with a reason, in each of these cases: the branch defines a test helper named `renderAnswer` in two test files; the branch copies the same 6 lines into two test files; the branch adds two boolean fields to one object that together mean a mode.
- US-1.AC2: Given the first case of US-1.AC1 and a Rulings line recording the `renderAnswer` warning for those two files as a false alarm with a reason, when the entry check runs, then it prints nothing for that warning and exits 0. Given instead a Rulings line that records a false alarm for a helper named `renderReply` in the same two files, or for `renderAnswer` in only one of the two files, or one with no reason after `why:`, then the entry check still prints the `renderAnswer` line and exits 1.
- US-1.AC3: Given a feature whose index marks every part done and whose branch has none of the three kinds of copied code, when the entry check runs, then it prints nothing for these checks and exits as it does today.

### US-2 A weak test is fixed inside the review that found it

As the owner, I want the final review to add the missing test itself when a test is too weak, so that a finding which changes no product code does not cost a build round and a second review.

- US-2.AC1: Given a review whose row for US-1.AC2 is graded `yes` and whose Note reads `Fixed in review <sha>; Mutation: <saved wrong change>; <test command>`, where that commit comes after the commit the review ran at, has exactly the subject `test(US-1.AC2): fix in review`, changes only test files, and the test command passes at HEAD and fails with the saved wrong change applied, when the review check and the wrong-change check run, then both print nothing for that row and a verdict of PASS is accepted. Given the commit also changes one existing line of a test file and that line is an import, then both checks still print nothing for the row.
- US-2.AC2: Given the review of US-2.AC1 with one thing different, when the review check runs, then it exits 1 and prints one line naming US-1.AC2 that ends with a Fix saying to undo that commit, grade the row `no` and write a fix line, in each of these cases: the commit also changes a file that is not a test file; the commit changes or removes an existing line of a test file that is an assertion; the same for a line that calls a helper; the same for a line that sets a constant or fixture value; the same for a line whose only change is its spacing; the commit adds a skip marker; the commit's subject names US-1.AC3; the subject reads `test(US-1.AC2): fix in review 2`; the commit is not on the branch; the commit is the one the review ran at or comes before it; the Note has no test command; the Note has no `Mutation:` part.
- US-2.AC3: Given an index whose Rulings hold `US-1.AC2 (final-review): fixed in review <sha>` and no fix line for US-1.AC2, and a later review that grades US-1.AC2 `no`, when the repeat check runs, then it exits 1 and prints the same "choose" line it prints today for a criterion with one fix line citing its review row, naming US-1.AC2 and that commit. Given the same index plus a Rulings line recording a "tighten" decision for US-1.AC2, then it exits 0 and prints nothing; given further a second `fixed in review` line or a fix line citing the row of US-1.AC2, then it prints the "used" line. Given a `fixed in review` line for US-1.AC21 only, then it prints nothing for US-1.AC2.
- US-2.AC4: Given the review of US-2.AC1 with one thing different, when the wrong-change check runs, then it exits 1 and prints one line naming US-1.AC2 that ends with a Fix saying to undo the in-review commit, grade the row `no` and write a fix line, in each of these cases: the test command still passes with the saved wrong change applied; the saved wrong change is missing or empty. Given the test command fails at HEAD with no wrong change applied, then it exits 2 and prints one line with a Fix saying to correct the command in the Note.

### US-3 Every full test run leaves a record

As the owner, I want each full test run to record when it ran, on what code and for how long, so that repeated runs on unchanged code can be counted instead of guessed.

- US-3.AC1: Given a checkout at commit X with no uncommitted changes, when a full run goes through the suite script, then one tab-separated line is appended to the run log holding, in this order, the start time, the end time, the seconds it waited for another run, the kind of run, commit X, `dirty: no`, the exit code, the checkout's folder and the Test command, in each of these cases: the Test command exits 0 (kind `single`); it exits 1 (the record holds 1 and the script still exits 1); the run first waited for another run to end (the record holds the seconds waited); the checkout had an uncommitted change (`dirty: yes`); the final review's two suites run (two records, kind `full` and kind `clean-checkout`).
- US-3.AC2: Given a run log that cannot be written, when a full run goes through the suite script, then the Test command still runs, the script's exit code is the Test command's, and it prints one line ending with a Fix naming the run log. Given the suite script refuses to start (no index, or it waited 60 minutes), then no record is written.
- US-3.AC3: Given a run log with five records, in this order: commit X passed, commit X passed, commit X failed, commit Y passed, and commit X passed with `dirty: yes`, all with the same Test command, when the run report runs, then it prints 5 runs, 2 distinct code states, 2 repeats, and the total minutes run and minutes waited as whole numbers. Given the same log where the second record ran in a different checkout folder, then the counts are the same. Given the same log where the second record has a different Test command, then it prints 3 distinct code states and 1 repeat. Given an empty or missing run log, then it prints 0 runs and exits 0.

## Changes without a test

- wording: the build's Suite step runs the three copied-code checks before the full run, in a first build and in every fix round. A line it prints is fixed in that round, or recorded with the ruling command as a false alarm with a reason.
- wording: the final review copies each false-alarm ruling into its Check warnings section and grades it as it grades a warning today. One it grades `real` becomes a fix line, as today.
- wording: the final review's read-only rule gains one exception: a commit that adds a test for a row graded `no`.
- wording: after its suites have ended and the repeat check has run, the final review sends each `no` row the repeat check did not print to one fresh agent per part, with the criterion's text, the saved wrong change and the criterion's test files. The agent adds one test that fails with the wrong change and passes without it, commits it as `test(<criterion id>): fix in review`, and reports the commit or that the fix needs product code.
- wording: for a reported commit the final review runs the wrong-change check, grades the row `yes` with the Note of US-2.AC1, and logs `<criterion id> (final-review): fixed in review <sha>` with the ruling command. A row whose agent reports that it needs product code, or whose commit a check refuses, stays `no` and gets a fix line as today.
- wording: the final review grades no row a second time with a fresh wrong change in the same review.
- wording: the decisions file records these three changes with the measured reasons above and what each gives up.

## Decisions

- Data: a false alarm is one Rulings line, `<part or fix line id> (direct): false alarm: <check> <files>: <name or first copied line>; why: <reason>`. An in-review fix is one Rulings line, `<criterion id> (final-review): fixed in review <sha>`. The run log is one line per run in the repository's shared git folder, outside every checkout, so all worktrees of one repository write to one log and nothing is committed.
- Matching a false alarm: the check name, the whole set of files and the name (or first copied line) must all equal the warning's. Anything less does not silence it.
- Who judges a false alarm: the builder records it, and the final review still grades it. The second look stays, with no extra agent.
- An in-review fix counts for the repeat limit exactly as a fix line that cites the criterion's review row. So at most three rounds still go into one criterion.
- An in-review commit may add lines to a test file, add a new test file, and change an import line. It may not change or remove any other existing line, a change of spacing included. Its subject is exactly `test(<criterion id>): fix in review` and it comes after the commit the review ran at.
- Which check refuses what: the review check judges the commit and the Note (files, changed lines, skip marker, subject, place on the branch, the Note's shape). The wrong-change check judges the saved wrong change (missing, empty, or the tests still pass with it applied).
- The run record: one field says whether the checkout had uncommitted changes (`dirty: yes` or `dirty: no`), and a separate field names the kind of run (`single`, `full` or `clean-checkout`). The Test command is last because it may hold spaces.
- A code state is a commit and a Test command. A repeat is a run with `dirty: no` on a code state that an earlier run with `dirty: no` already passed. The checkout folder is not part of the match, a run with `dirty: yes` never counts as a repeat, and a fail after a pass does.
- No full run after an in-review commit: the review's suites ran before it, the commit holds tests only, and the test command in the Note ran. The pull request's CI runs the whole suite.
- Boundaries: a `no` row the repeat check prints is not fixed in review until its Fix is done. A review with an in-review fix and nothing else failed ends PASS.
- What this gives up, measured 2026-12-09: on a3-look, the reviews that would no longer run raised 5 more weak-test lines, none of which changed product code (1 dropped by the owner, 1 moved to the Manual check, 3 built as 191 lines of tests). Of 3 replayed in-review tests, 2 were still beaten by the next review's wrong changes. Of 14 graded warnings, 4 were false alarms the builder must now judge.
- Testing seams: every AC is checked by running a command (the entry check, the review check, the wrong-change check, the repeat check, the suite script, the run report) on a small repository, index and review written for the test, reading its exit code, its printed lines and the run log.

## Out of Scope

- Skipping a full run because the run log shows a pass on the same code (the to-do item "Final review reuses a passed full run": decide after the log has three features of data).
- Narrowing the clean-checkout suite on a test-only change (same to-do item).
- Running the breaker, the grader or the comment agent on a cheaper model (no measurement yet).
- Dropping the breaker or the grader (measured: the breaker passed all 11 criteria the grader later failed, so neither replaces the other).
- The to-do item "Breaker fresh try".
- Changing what the three copied-code checks flag, or quieting lines no review graded.
- A weak-test finding that needs product code: it stays a fix line built by the build, as today.
- Any change to a product repository's specs, indexes or tests.

## Manual check

1. In the product repository, check out the commit ai-agent-pr3's first review ran at and run the entry check: it exits 1 and prints 10 lines (3 copied helpers, 7 copied blocks), each ending with a Fix.
2. On the next app feature whose review finds a weak test: the review ends PASS in the same session, the branch holds a `test(<id>): fix in review` commit, and no fix line was written for that row.
3. After three app features: run the run report on the product repository's run log and read the repeat count. Compare reviews per feature with the baseline of 24 reviews and 14 review-triggered fix rounds over six features.
