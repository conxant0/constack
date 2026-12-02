# A lint script kept in a test folder counts as code, not as a test

Status: approved
Branch: feature/lint-not-test
Base: origin/main
Date: 2026-12-03

## Problem

The shared pattern that says which paths are test files counts every file in a test folder, so a lint script kept there (a file named `lint-<name>.sh`) is treated as a test. check-red-green then reports a guard commit's Mutation patch against such a lint as "changes a test file" and never applies it. In the shared-scripts build on 2026-12-01 this was a false warning that a Fable decision had to wave through.

## User stories

### US-1 A Mutation patch against a lint script is applied

As the owner, I want a guard commit's Mutation patch that breaks a lint script kept in a test folder to be checked like any other production change, so that the guard for a lint rule is proven by the check and not waved through.

- US-1.AC1: Given a guard commit whose Mutation patch changes only a file named `lint-<name>.sh` inside a test folder, and whose test fails with the patch applied, when check-red-green runs, then it prints no "Mutation patch changes a test file" finding for that commit and reports the guard patch as passing.
- US-1.AC2: Given a guard commit whose Mutation patch changes a test script in the same folder (a file whose name ends `-test.sh`), when check-red-green runs, then it still prints the "Mutation patch changes a test file" finding with its `Fix:`.

## Changes without a test

- removal: the TODOS entry "test-re.sh counts `test/lint-*.sh` as test files".

## Decisions

- The one shared test-file pattern changes, so every script that uses it agrees: a `lint-<name>.sh` file is not a test file wherever it sits. A file named `lint-<name>-test.sh` is still a test file.
- Boundaries: a red or guard commit that changes a `lint-<name>.sh` file is now told it touches a non-test file, by the check that exists today. That follows from the pattern and gets no AC of its own.
- Testing seams: check-red-green run on a scratch repo with a guard commit; its printed lines and exit code.
- The index uses the full suite command the earlier indexes in this repo use.
- Least code: change the pattern only. No new option, no second pattern, no per-repo setting.

## Out of Scope

- Lint files in other languages or with other names.
- Moving lint scripts out of the test folder.
- Any other change to check-red-green.

## Manual check

1. Run the suite: it passes.
2. In a scratch repo, make a guard commit whose Mutation patch breaks a `lint-<name>.sh` file in a test folder and run check-red-green: no "changes a test file" line appears.
