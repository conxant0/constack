# Fewer full test runs in the commit check

Status: approved
Branch: feature/loop-cost
Base: origin/main
Date: 2026-12-08

## Problem

A small fix round costs about 1.5 hours of machine time for a fix that takes 5 to 10 minutes by hand. On ai-agent-pr5 (2026-12-08), 77 of the 87 minutes of one /direct fix round were 7 runs of the full Test command, because each new test changed a shared test helper and the commit check falls back to the full suite whenever a commit touches a test-folder file that is not itself a test (measured from the session logs). The commit check also keeps starting full runs after it has already found a failure, so a failing part costs the most time (inferred from the same logs).

## User stories

### US-1 The commit check runs only the tests a fix touches

As the owner, I want the commit check to run only the tests a fix's commits reach, and to stop running the full suite once it has found a failure, so that a fix line takes about a minute of test time instead of 8 to 19.

- US-1.AC1: Given a part whose commits change a shared test helper (a file in a test folder that is not itself a test file) and test files that name it, when the commit check runs with the part-tests option, then the full Test command does not run, the red commit is judged by a narrowed run, and HEAD's line is `OK   green HEAD <sha>: part tests only`, in each of these cases: a frontend helper named by two frontend test files, where both test files run, including the one the part did not change; a backend helper module named by one backend test file with `import <module>` and by another with `from <module> import <name>`, where both run; a helper named only by a second helper that a test file names, where that test file runs; a test file that names the helper only in a comment, where it runs too.
- US-1.AC2: Given the part-tests option, when a part's commits change a file in a test folder that is not a test file, then the full Test command still runs for HEAD (and for a red commit that changes that file), in each of these cases: no test file names the changed helper; the changed helper, or a helper on the way from it to a test file, is an index file or an `__init__` module; the changed file is a file the test runner loads before every test (a backend shared-fixture file, or a frontend test setup file); the changed file is a data file the tests read but do not import (for example a JSON fixture); a test file that names the helper is one the narrowed run cannot run (for example a shell test).
- US-1.AC3: Given a commit check whose output already holds a `FAIL` line of any kind (red, guard, frozen, delivers or green), when it reaches, in its usual order (red and guard commits oldest first, then the delivers check, then HEAD), a run of the full Test command (for HEAD, or for a red commit it cannot narrow), then it does not start that run, prints `SKIP green HEAD <sha>: an earlier check failed. Fix: fix the FAIL lines above and run the check again.` (for a red or guard commit, `SKIP red <US-n.ACm> <sha>: an earlier check failed. Fix: fix the FAIL lines above and run the check again.`, or the same with `guard`; a skipped guard commit gets that one line and no Mutation check; `<sha>` is the 8-character sha the check's other lines print), and exits 1. A `SKIP` line is not itself a failure. Narrowed runs after the `FAIL` still run, so every failing commit is still listed. With no `FAIL` line, no `SKIP` line is printed and the full runs happen as today.
- US-1.AC4: Given a part that changes a shared test helper named by a test file whose path holds a non-ASCII character (for example `é.test.ts`), when the commit check runs with the part-tests option, then the full Test command does not run and that test file is in the narrowed run, so a failure in it at HEAD prints `FAIL green HEAD <sha>` and the check exits 1.
- US-1.AC5: Given a part whose red commit changes a test file the narrowed run can run that has `setup` in its name in any letter case (for example `Picker.setupSummary.test.ts` or `test_setup_flow.py`) and changes no file that US-1.AC2 sends to the full Test command, when the commit check runs with the part-tests option, then the full Test command does not run, the red commit is judged by a narrowed run, and HEAD's line is `OK   green HEAD <sha>: part tests only`; after an earlier `FAIL` line that red commit prints its own `OK   red` or `FAIL red` line, not `SKIP`.

## Changes without a test

- wording: /direct's fix round says a break in a test outside the fix line shows up in its one full Suite run at the end, not in the fix-line check.

## Decisions

- A test file names a helper when its text holds the helper's file name without its extension as a whole word, anywhere in the file (imports, comments and strings alike). This runs a few extra tests at times and never misses an import by path or module name, alias paths included. A helper named by another helper counts, to any depth. Every test file in the repo is searched, not only the part's package.
- An index file or `__init__` module on the way stops the narrowing, because a test imports it by its folder name, which the file-name search does not see. The full Test command runs, as today.
- The narrowed run is the existing narrowed command over the test files the part changed plus the test files that name a changed helper. When the commit check cannot narrow (US-1.AC2), it runs the full Test command, as today.
- The full suite still runs once per /direct round, at its Suite step. A test outside the fix line that the fix breaks is found there, not tied to the line that caused it (accepted by the owner, 2026-12-08).
- The helper handling applies to a red or guard commit's own run with or without the part-tests option; the option still decides only HEAD's run. A changed file in a test folder is a helper only when it is a code file (.py, .ts, .tsx, .js, .jsx); any other file there is a data file, and the full Test command runs.
- Existing tests that pin the old fallback (a red commit that also touches a helper runs the full Test command) change, because US-1.AC1 changes that contract; the build logs each as a ruling.
- Testing seams: the commit check's exit code and printed lines, run on throwaway git repos with a fake Test command that counts its runs, as its existing tests do.
- Expected result (inferred from the ai-agent-pr5 runs): a fix round's test time drops from about 77 minutes to about 15.

## Out of Scope

- Tracing real imports (resolving paths, aliases and re-exports per language). Revisit if the file-name search runs enough extra tests to cost minutes.
- The final review reusing a full run that already passed, and narrowing its clean-checkout run on a test-only change (a TODOS.md entry).
- The breaker needing two caught breaks per criterion (the existing TODOS.md entry "Breaker fresh try" holds the condition for building it).
- /direct merging copied test helpers before its hand-off (a TODOS.md entry).
- Running the final review's bug finder during /direct (it found 4 of the 14 fix lines on ai-agent-pr5; finding new bugs is the review's job).
- Using GitHub CI in place of the review's suites (CI runs only once a PR exists, after the review passes).
- Narrowing the breaker's or the grader's own test runs.
- A fix-line check whose only `FAIL` is about a commit before the start (for example an older red commit that touches a non-test file) still skips the fix line's own full runs, as US-1.AC3 says for a `FAIL` of any kind; the fix line cannot clear that `FAIL`, so its own red commit and HEAD are not judged until the decision agent settles the older commit (a TODOS.md entry).

## Manual check

1. In a product-repo worktree, add a test that edits a shared frontend test helper, commit it as a red commit, and run the commit check with the part-tests option. Within about 2 minutes it prints `part tests only` for HEAD, and the full suite does not run.
2. In the same worktree, make one red commit pass at its own commit (so the check prints a `FAIL red` line) and run the check again. It prints `SKIP green HEAD` instead of running the full suite, and exits 1.
