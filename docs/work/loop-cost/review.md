# Fewer full test runs in the commit check: final review

Verdict: FAIL
Spec: docs/work/loop-cost/spec.md
Range: origin/main...c621e5a6425687bd3611dafd9e9afbf59ff0c1a4
Mode: full
Date: 2026-12-09

## In short

- The three criteria are built and tested, and both test suites pass, but two edge-case bugs in the commit check fail the review.
- Run /clear, then /direct on the spec to build the two new fix lines, then /final-review again.
- Nothing to decide yourself; the two bugs are rare in this repo (2 of 1157 test files and 0 of 4215 files).

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d725690 | yes | Tries: skills/direct/scripts/check-red-green.sh: helper named only by a second helper no longer followed -> check-red-green-helper-narrow-test.sh (a helper named only by a second helper); skills/direct/scripts/check-red-green.sh: name search limited to `.test.` files -> check-red-green-helper-narrow-test.sh (a backend module named by import and by from-import) |
| US-1.AC2 | 25c5ca3 | yes | Tries: skills/direct/scripts/check-red-green.sh: index file no longer forces the full run -> check-red-green-helper-full-test.sh (the changed helper is an index file); skills/direct/scripts/check-red-green.sh: setup file no longer forces the full run -> check-red-green-helper-full-test.sh (a frontend test setup file) |
| US-1.AC3 | 9f642e9 | yes | Tries: skills/direct/scripts/check-red-green.sh: SKIP only when the failure count is 2 -> check-red-green-skip-test.sh (a red commit and HEAD after a FAIL); skills/direct/scripts/check-red-green.sh: HEAD prints SKIP whenever it needs the full run -> check-red-green-skip-test.sh (no FAIL line) |

## Full suite

Both the full lane and the clean-checkout lane passed.

## Out of Scope

none

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder listed the full `git diff --stat origin/main...HEAD` and covered skills/direct/scripts/check-red-green.sh (every changed function and its callers) and skills/direct/SKILL.md, with every test, doc and index file marked read or skipped. Spot-check: I opened `expand_helpers`'s call at the HEAD block of skills/direct/scripts/check-red-green.sh:273 and its use of `named_by` at :147; both exist and do what the report says.

Safe because: every test file name that reaches a shell string goes through `printf %q` or `xargs -0` with `grep -F --`, so a file name cannot run a command. Proof: a throwaway repo with the test file `tests/test_$(touch PWNED);`touch PWNED2`;x.py` run through `skills/direct/scripts/check-red-green.sh --part-tests` -> printed `OK   red US-1.AC1 074d1fc5` and `FAIL green HEAD e551a916: no tests ran`, and `find` found no `PWNED` or `PWNED2` file.

## Behaviour

- skills/direct/scripts/check-red-green.sh:110 (`named_by`), state: a part changes a shared helper and one test file that names it has a non-ASCII path, Kind: false reply. `git ls-files` prints that path quoted, grep cannot open it, and the error is hidden, so that test is left out of the narrowed run and HEAD prints `OK   green HEAD <sha>: part tests only` with exit 0 while that test fails at HEAD. Money: no. Common: no (measured: 0 of 4215 tracked files in the product repo have a non-ASCII path). Probe: `bash /tmp/lc-probe.exhX/probe.sh` (PROBE 2) -> `OK   green HEAD 367d0ff0: part tests only`, `exit=0`, and the full Test command on the same HEAD exits 1; the same probe against origin/main prints `FAIL green HEAD e4f58a94: broken-by-helper`, exit 1.
- skills/direct/scripts/check-red-green.sh:121 (`runner_loaded`, applied at :134), state: a part's red commit changes an ordinary test file with `setup` in its name (for example `Picker.setupSummary.test.ts`), Kind: false reply. It is treated as a file the runner loads before every test, so the full Test command runs twice and HEAD loses the `part tests only` note, and after an earlier FAIL the red commit prints `SKIP red` instead of its own FAIL line, which hides that it failed. Money: no. Common: no (measured: 2 of 1157 test files in the product repo have `setup` in the name). Probe: `bash /tmp/lc-probe.exhX/probe.sh` (PROBE 1 and 1b) -> `OK   green HEAD 0fea2fb9` with `full_runs=2`, then `SKIP red US-1.AC2 bbd4dfd2: an earlier check failed.`; the same probe against origin/main prints `OK   green HEAD 265b3ab3: part tests only`, `full_runs=0`, and `FAIL red US-1.AC2 69c4e103` for the second red commit.

### Notes

none

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

F01 Narrowed run keeps a test file with a non-ASCII path: fixes US-1.AC4 (new, Behaviour finding at skills/direct/scripts/check-red-green.sh:110). Decided (fable): new AC and fix line.
F02 Narrowed run keeps a test file with setup in its name: fixes US-1.AC5 (new, Behaviour finding at skills/direct/scripts/check-red-green.sh:121). Decided (fable): new AC covering any test file with `setup` in its name.

## OPEN

none
