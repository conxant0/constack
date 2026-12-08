# Fewer full test runs and fewer review rounds per fix round

Status: approved
Branch: feature/loop-cost
Base: origin/main
Date: 2026-12-08

## Problem

A small fix round costs about 1.5 hours of machine time for a fix that takes 5 to 10 minutes by hand. On ai-agent-pr5 (2026-12-08), 77 of the 87 minutes of one /direct fix round were 7 runs of the full Test command, because each new test changed a shared test helper and the commit check falls back to the full suite whenever a commit touches a test-folder file that is not itself a test (measured from the session logs). The final review then ran the full suite twice more, taking 12 to 56 minutes, on code /direct had just passed (measured). The branch needed 4 reviews. Every one of its 5 weak-test failures had been graded `yes` by the breaker's single try. 5 of its 14 fix lines merged copied test helpers that /direct never checked for (measured from its index and review files).

## User stories

### US-1 The commit check runs only the tests a fix touches

As the owner, I want the commit check to run only the tests a fix's commits reach, and to stop running the full suite once it has found a failure, so that a fix line takes about a minute of test time instead of 8 to 19.

- US-1.AC1: Given a part whose commits change a shared test helper (a file in a test folder that is not itself a test file) and test files that import it, when the commit check runs with the part-tests option, then the full Test command does not run, the red commit is judged by a narrowed run, and HEAD's line is `OK   green HEAD <sha>: part tests only`, in each of these cases: a frontend helper imported by two frontend test files, where both test files run, including the one the part did not change; a backend helper module imported by one backend test file with `import <module>` and by another with `from <module> import <name>`, where both run; a helper imported only by a second helper that a test file imports, where that test file runs; a frontend helper re-exported by an index file that a test file imports, where that test file runs.
- US-1.AC2: Given the part-tests option, when a part's commits change a file in a test folder that is not a test file, then the full Test command still runs for HEAD (and for a red commit that changes that file), in each of these cases: no test file imports the changed helper; the only test files naming the helper mention it in a comment or a string; the only test file importing that name imports a same-named file in another package; the only import chain from a test file to the helper crosses into another package; the part also changes a second helper that a test file imports, besides one of the other cases here; the changed file is a file the test runner loads before every test (a backend shared-fixture file or `__init__` module, or a frontend test setup file); the changed file is a data file the tests read but do not import (for example a JSON fixture).
- US-1.AC3: Given a commit check whose output already holds a `FAIL` line of any kind (red, guard, frozen, delivers or green), when it reaches, in its usual order (red and guard commits oldest first, then the delivers check, then HEAD), a run of the full Test command (for HEAD, or for a red commit it cannot narrow), then it does not start that run, prints `SKIP green HEAD <sha>: an earlier check failed. Fix: fix the FAIL lines above and run the check again.` (or the same line with `red`/`guard` and the commit for a red or guard commit), and exits 1. A `SKIP` line is not itself a failure. Narrowed runs after the `FAIL` still run, so every failing commit is still listed. With no `FAIL` line, no `SKIP` line is printed and the full runs happen as today.

### US-2 The final review reuses a full run that already passed

As the owner, I want the final review to skip a full run of code that has already passed the full suite, and to check only the changed tests without the env file on a test-only change, so that a review's test runs take minutes, not 12 to 56.

- US-2.AC1: Given the suite script exited 0 on a commit, when the final review's suites run at a HEAD whose only changes since that commit are paths under `docs/` or the files `README.md`, `TODOS.md`, `DECISIONS.md` or `CHANGELOG.md`, and the index's Test command is the same text as for that run, then the full suite does not run its Test command and its header is `LANE full: PASS reused=<short sha of that commit>`, in each of these cases: the pass was at HEAD itself; the pass was two commits before HEAD and both later commits change only an index file under `docs/`; a commit's run failed and a later run at that same commit, with the same Test command, passed.
- US-2.AC2: Given the same setup, when the final review's suites run, then the full suite runs its Test command as today, in each of these cases: a test file changed since the passing commit; a product file changed since; the index's Test command changed since; the newest run at that commit with that Test command exited non-zero, even when an earlier run there passed; the passing commit is not an ancestor of HEAD; the passing run was in a different repo. The clean-checkout suite never reuses a run.
- US-2.AC3: Given the changed-tests option and a ref, when the final review's suites run at a HEAD whose changes since that ref are test files and docs only, then the clean-checkout suite runs only the changed test files, narrowed the way the commit check narrows them (US-1.AC1 included), with the env variables removed as today, and its header adds `tests=<number of test files it ran>`. With a frontend and a backend test file changed, both run and `tests=2`; with only docs changed (the four named `.md` files included), it runs nothing and passes with `tests=0`; a test file deleted since the ref is not run and not counted; a test file renamed since the ref runs under its new name and counts once.
- US-2.AC4: Given the changed-tests option, when the final review's suites run, then the clean-checkout suite runs the whole Test command as today, in each of these cases: a product file changed since the ref; a changed test file cannot be narrowed (a shell test, or a helper as in US-1.AC2); the ref is not an ancestor of HEAD.

### US-3 The breaker breaks each criterion two ways, as the grader does

As the owner, I want /direct's breaker to need two different caught breaks before it grades a criterion `yes`, so that the holes the final review's grader finds are found before the review.

- US-3.AC1: Given a breaker result, when the breaker check reads a `yes` row, then it prints `FAIL breaker <AC>: ...` with a `Fix:` saying to make two different breaks and name both, and exits 1, in each of these cases: the Note does not start `Tries:`; it names one try; it names two tries with the same change. A Note `Tries: <file>: <change> -> <test that failed>; <file>: <different change> -> <test that failed>` passes.
- US-3.AC2: Given a breaker result whose folder holds a patch file for a criterion graded `yes` (a row the breaker regraded after the builder added a test), when the breaker check reads that row, then it passes only when the Note's tries are that patch file and one different break, and otherwise prints `FAIL breaker <AC>: ...` with a `Fix:` saying to make one new break besides the old patch, and exits 1, in each of these cases: the Note names only the old patch; it names two new breaks and not the old patch.

## Changes without a test

- wording: the breaker brief makes two tries per criterion from two different mistake types, grades `yes` only when a test catches both, writes the Note as `Tries: ...` as the grader brief does, and on a regrade re-applies the old patch and makes one new break.
- wording: /direct, before its hand-off (solo: after the Suite step; with helpers: after the last merge's suite), runs the copied-helper check against the Base. Each line whose copies do the same job is merged into one shared test file: logged with a ruling that those test files may change, committed as a refactor, then the part's tests run again. A line whose copies do different jobs is listed in the hand-off as a false alarm.
- wording: the final review passes the changed-tests option to its suites only on a test-only delta whose previous review wrote that both suites passed, and its Full suite section names the reused commit when the full suite was reused.
- wording: /direct's fix round says a break in a test outside the fix line shows up in its one full Suite run at the end, not in the fix-line check.
- removal: the TODOS.md entry "Breaker fresh try" (US-3.AC2 builds it).

## Decisions

- A test helper is imported by a test file when one of the test file's import lines resolves to the helper, the way the language resolves it. Frontend: `import ... from`, `export ... from` and `require`, with a relative or alias path to the file, without its extension. Backend: `import <module>` and `from <module> import <name>`. A helper imported by a helper (a re-export through an index file included) counts, to any depth, within the same package. A mention in a comment or a string is not an import. A chain that crosses into another package counts as not knowing, so the full Test command runs.
- The narrowed run is the existing narrowed command over the test files the part changed plus the test files that import a changed helper. When the commit check cannot tell which tests reach a changed file, it runs the full Test command, as today (US-1.AC2).
- The full suite still runs once per /direct round, at its Suite step, and the final review relies on it (US-2.AC1). A test outside the fix line that the fix breaks is found there, not tied to the line that caused it (accepted by the owner, 2026-12-08).
- The suite script records each run's commit, its Test command text (exactly as it runs it, backticks removed) and its exit code. The final review reuses the nearest commit before HEAD whose newest run with the same Test command passed and after which only docs changed. The records live in the repo's shared git folder, so every worktree of the repo sees it. Only runs through the suite script are recorded.
- The changed-tests option makes the suites narrow the clean-checkout run; the ref the suites already take is the one changes are counted from.
- A test-only change uses the same file list as the final review's test-only delta: test files, paths under `docs/`, and `README.md`, `TODOS.md`, `DECISIONS.md`, `CHANGELOG.md`. Every other `.md` file is product code.
- The breaker's two tries use the grader brief's mistake types and Note format, so a breaker `yes` and a grader `yes` mean the same thing.
- Existing tests that pin the old fallback (a red commit that also touches a helper runs the full Test command) change, because US-1.AC1 changes that contract; the build logs each as a ruling.
- Testing seams: each script's exit code and printed lines, run on throwaway git repos with a fake Test command that counts its runs, as the existing tests of the commit check, the suites and the breaker check do.
- Expected result (inferred from the ai-agent-pr5 runs): a fix round's test time drops from about 77 minutes to about 15, a review's test runs from 12 to 56 minutes to about 2, and that branch would have needed 2 or 3 reviews instead of 4.

## Out of Scope

- Running the final review's bug finder during /direct (it found 4 of the 14 fix lines on ai-agent-pr5; finding new bugs is the review's job).
- Fewer graders on a test-only delta when a shared helper sits on many parts' file lists (6 graders re-ran on ai-agent-pr5's last review; later, a TODOS.md entry).
- Graders running tests while the review's suites run, which may have slowed the last review's suites to 56 minutes (a guess; later).
- Using GitHub CI in place of the review's suites (CI runs only once a PR exists, after the review passes).
- A check that refuses /direct's hand-off while copied helpers remain (the final review's copied-helper check still fails the verdict).
- Reusing a passing run of the commit check's own full runs (only the suite script records runs).
- Narrowing the breaker's or the grader's own test runs.

## Manual check

1. In a product-repo worktree, add a test that edits a shared frontend test helper, commit it as a red commit, and run the commit check with the part-tests option. Within about 2 minutes it prints `part tests only` for HEAD, and the full suite does not run.
2. Run /direct to its end, then /final-review on the same branch with no new commit. The full suite's header says `reused=` with /direct's last commit, and the review's suites finish in a few minutes.
3. Run /direct on a spec with one criterion. The breaker's result row for it names two tries.
