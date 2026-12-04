# Four fixes for a slow build day

Status: approved
Branch: feature/build-speed-fixes
Base: origin/main
Date: 2026-12-04

## Problem

The ai-agent-pr7b build on the product repo took about 7 hours on 2026-12-04, and about 25 minutes of that was writing code. Four things in this workflow caused most of the waiting (all measured from that build's index and review file):

1. The commit check re-runs each red or guard commit's tests. It runs only the commit's own files when they are backend tests. When the commit touches a frontend test, it runs the whole Test command, about 20 minutes each time, and twice for a guard commit. The check was stopped at its 1-hour limit after 3 of 8 steps, and the lead had to write a shorter command by hand.
2. A failed full-suite lane printed only two failures that were already known. The fallback that prints the last lines of the output only runs when no failure line is found, and the logs are deleted when the script ends. Someone re-ran every stage by hand to find the cause, and it was never found.
3. One backend test failed once in one lane, passed in the other lane, and passed alone 3 of 3 times. The review still re-ran both lanes "for the record", which took 19 minutes.
4. The quality review found, at 13:50, that an armed Delete button stayed armed after History was closed, against an AC. Its brief has no failing check for "the code breaks an AC", so it could only log the bug. The fix waited for the final review's fix round and was built at 15:49.

## User stories

### US-1 The commit check runs only a commit's own frontend tests

As the owner, I want a red or guard commit that touches frontend tests to be judged by those test files alone, so that the commit check takes minutes and not hours.

- US-1.AC1: Given a Test command with a frontend step written `<runner> run test` and a step that puts the runner on PATH with `export PATH=`, when the commit check runs on a branch with one red commit, then the full Test command runs once (for HEAD only) and the red commit's line is `OK   red` with the failure from its own files, for each of these commits: one that touches a single frontend test file; one that touches two frontend test files in the same package; one that touches a frontend test file and a backend test file (both narrowed runs happen, and the commit is red when either fails).
- US-1.AC2: Given the same Test command and a guard commit that touches one frontend test file and carries a Mutation patch, when the commit check runs, then the full Test command runs once (for HEAD only), the guard's line is `OK   guard`, and a guard whose test still passes with the patch applied is still reported as it is today.
- US-1.AC3: Given a red commit that touches a frontend test file, when the commit check runs in any of these cases, then the red commit is judged by the full Test command as it is today: the Test command has no `run test` step; its step is `npm run test`; the commit's frontend test files sit in two packages; the commit also touches a test file that is neither a frontend test nor a backend test.
- US-1.AC4: Given a Test command that sets the Python interpreter in a variable in an earlier step (`PY=<python> && ...`), puts the runner on PATH with `export PATH=`, runs its backend step inside a group (`cd packages/backend && { $PY -m pytest tests/ ... 2>&1 | tail -40; <a second command>; }`) has a frontend step `bun run test`, and its frontend package already holds a passing frontend test file `old.test.ts` committed before the branch, when the commit check runs on a branch with one commit that touches a frontend test file and a backend test file, then the full Test command runs once (for HEAD only) and: a red commit whose backend test fails is `OK   red` with that backend test's failure; a red commit whose frontend test fails and backend test passes is `OK   red` with that frontend test's failure, and the frontend runner was called with only the commit's frontend file (not `old.test.ts`); a red commit whose two tests both pass is `FAIL red` ("verify passed at the red commit") and the check exits non-zero; a guard commit whose two tests pass and that carries a Mutation patch is `OK   guard` with its Mutation result. No line of the check's output holds `syntax error`.

### US-2 A failed lane always shows how it ended

As the owner, I want a failed suite lane to show the end of its output and frontend failure lines, so that nobody re-runs the suite by hand to learn why it failed.

- US-2.AC1: Given a Test command that prints a line starting `FAILED`, then 30 more lines, then exits non-zero, when the lanes run, then the failed lane's body holds the `FAILED` line and, after it, the last 20 lines of the output.
- US-2.AC2: Given a Test command that prints a line ` FAIL  a.test.ts` (one leading space, as the frontend runner writes it) more than 20 lines before the end and exits non-zero, when the lanes run, then the failed lane's body holds that line.

## Changes without a test

- wording: the final review's step that reads the lanes says a test that failed in one lane, passed in the other lane, and passes alone 3 of 3 times is written down as a load failure with the output of those 3 runs; it is not a failure of the review, it is not sent to the decision agent, and the lanes are not run again for it.
- wording: the quality reviewer's brief has one more check that fails the review: code that breaks an acceptance criterion of the spec, naming the AC, the input and the code line.

## Decisions

- Testing seams: each script's printed output and exit code, run on a throwaway git repo with a fake Test command that counts its runs, as the existing tests of both scripts do.
- A frontend test file is one whose name ends `.test` or `.spec` plus `.ts`, `.tsx`, `.js` or `.jsx`. Its package is the nearest folder above it that holds a package manifest.
- The narrowed frontend run is the Test command's own `<runner> run test` step with the commit's files added after it, run from the package folder, after every `export PATH=` step the Test command has. This works for bun, pnpm and yarn. npm needs a different form, so it falls back (US-1.AC3).
- A commit with backend and frontend test files runs the narrowed backend command, then the narrowed frontend command. A red commit is red when either fails. A guard commit passes when both pass.
- When anything is unclear the check falls back to the full Test command. A slow correct check is better than a fast wrong one.
- The existing test "a red with a frontend test runs all" stays as it is: its Test command has no `run test` step, so it is the first fallback case.
- A failed lane prints its failure lines first (at most 40, as today), then the last 20 lines. A line may appear in both. A passing lane prints no body, as today.
- The final check of HEAD still runs the full Test command once.
- The saved time, measured on the day: about 1 hour from US-1, 19 minutes from the lanes wording, about 22 minutes from the quality reviewer wording. US-2 saves the hand re-runs (not timed).

## Out of Scope

- An automatic retry for a test that fails by chance (the wording change covers the case seen; a retry system is more than it needs).
- A new line in the index for a frontend test command (the Test command already holds the step).
- Support for `npm run test` in the narrowed run (no repo that uses this workflow needs it today).
- Keeping the lanes' full log files after the run (the last 20 lines are enough for the case seen).
- Changing the product repo's Test command, which cuts its own output to 40 lines.
- Narrowing the breaker's or the final review's own test runs.

## Manual check

1. In the ai-agent-pr7b worktree of the product repo, run the commit check for fix line F02 with the index's full Test command. The `OK   red US-2.AC5` line appears within about 2 minutes, and the full suite runs once at the end.
2. In any repo, run the lanes script on an index whose Test command is `echo "FAILED known"; seq 1 30; false`. Both lane bodies show `FAILED known` and the lines 11 to 30.
