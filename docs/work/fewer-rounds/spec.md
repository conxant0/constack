# Fewer review rounds: copied test code is fixed in the build, and full test runs leave a record

Status: approved
Branch: feature/fewer-rounds
Base: origin/main
Date: 2026-12-09

## Problem

The owner's features take many review rounds, and most of the extra rounds change no product code. Measured 2026-12-09 on six merged app features (ai-agent-pr2, pr3, pr4, pr5, a3-look and durable-limit): 8 review rounds changed zero product lines and took 636 minutes of clock time between one review and the next. 9 of the 48 fix lines behind those rounds were a test helper or block copied into two test files. Three checks already find copied test code, but only the final review runs them, so each finding costs a whole round. A count of repeated full test runs could not be trusted (two counting methods gave 120 and 17), because no run leaves a record.

This spec was trimmed on 2026-12-09 (owner's call). The six features were reviewed before four fixes merged on 2026-12-08 and 2026-12-09 (the fix-loop stop, the batched break tries, shorter-tests and loop-cost), so how much of the problem is left is not known yet. The larger change, the final review fixing a weak test itself, waits for two more app features (see Out of Scope).

## User stories

### US-1 Every full test run leaves a record

As the owner, I want each full test run to record when it ran, on what code and for how long, so that repeated runs on unchanged code can be counted instead of guessed.

- US-1.AC1: Given a checkout at commit X with no uncommitted changes, when a full run goes through the suite script, then one tab-separated line is appended to the run log holding, in this order, the start time, the end time, the seconds it waited for another run, the kind of run, commit X, `dirty: no`, the exit code, the checkout's folder and the Test command, in each of these cases: the Test command exits 0 (kind `single`); it exits 1 (the record holds 1 and the script still exits 1); the run first waited for another run to end (the record holds the seconds waited); the checkout had an uncommitted change (`dirty: yes`); the final review's two suites run (two records, kind `full` and kind `clean-checkout`).
- US-1.AC2: Given a run log that cannot be written, when a full run goes through the suite script, then the Test command still runs, the script's exit code is the Test command's, and it prints one line ending with a Fix naming the run log. Given the suite script refuses to start (no index, or it waited 60 minutes), then no record is written.

## Changes without a test

- wording: the build's Suite step runs the three copied-code checks (copied test helpers, copied test blocks, hidden modes) against the Base before the full run, in a first build and in every fix round, without writing to the warning log. A line a check prints is fixed in that round by moving the code into one shared place (for a hidden mode: one explicit status). A line the builder judges a false alarm is left alone: the final review runs the three checks again and grades what is left, as today.
- wording: the decisions file records these two changes with the measured reasons above.

## Decisions

- Data: the run log is one line per run in the repository's shared git folder, outside every checkout, so all worktrees of one repository write to one log and nothing is committed.
- The run record: one field says whether the checkout had uncommitted changes (`dirty: yes` or `dirty: no`), and a separate field names the kind of run (`single`, `full` or `clean-checkout`). The Test command is last because it may hold spaces.
- No new check for copied test code: the final review already runs the three checks and fails on a warning it grades `real`, so the rule stays held by a check. The build running them first only moves the fix earlier.
- Testing seams: both ACs are checked by running the suite script on a small repository and index written for the test, reading its exit code, its printed lines and the run log.

## Out of Scope

- The final review fixing a weak test itself, in the review that found it (to-do item "Weak test fixed inside the review").
- An entry check that stops the final review for copied test code, and false-alarm rulings that silence a warning (to-do item "Copied-code entry check").
- A run report that counts repeats from the run log (to-do item "Run report").
- Skipping a full run because the run log shows a pass on the same code (the to-do item "Final review reuses a passed full run": decide after the log has three features of data).
- Narrowing the clean-checkout suite on a test-only change (same to-do item).
- Running the breaker, the grader or the comment agent on a cheaper model (no measurement yet).
- Dropping the breaker or the grader (measured: the breaker passed all 11 criteria the grader later failed, so neither replaces the other).
- The to-do item "Breaker fresh try".
- Changing what the three copied-code checks flag.
- Any change to a product repository's specs, indexes or tests.

## Manual check

1. On the next app feature: after the build's full run, the shared git folder's run log holds one line for it, with the commit and the exit code.
2. On the next two app features: count the fix lines for copied test code and the review rounds lost to a weak test. Compare with the baseline of 9 copied-code and 17 weak-test fix lines out of 48 over six features, then decide on the three parked to-do items.
