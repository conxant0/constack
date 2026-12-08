# Grader runs its break tries in one call: final review

Verdict: FAIL
Spec: docs/work/grader-batch-tries/spec.md
Range: origin/main...a7cb319b6996e14a400f30da9a1a5845a06fb282
Mode: full
Date: 2026-12-08

## In short

- Not done yet: two tests still miss a break, and a patch that adds a file can leave the tree dirty.
- Run /clear, then /direct on the spec to build the fix lines, then /final-review again.
- Worth a look: running two try-breaks calls at once in one checkout gives false results; recorded as a note only.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 7465bbd | yes | Tries: skills/direct/scripts/try-breaks: FAIL-line match loses its word boundary (OLDFAIL counts) -> try-breaks-fail-line-test "FAILURES and OLDFAIL are not the word FAIL"; skills/direct/scripts/try-breaks: caught line names the absolute patch path, not the patch as typed -> try-breaks-fail-line-test "the first FAILED line is named" |
| US-1.AC2 | 8f717d6 | yes | Tries: skills/direct/scripts/try-breaks: crashed line prints the first output line, not the last -> try-breaks-fail-line-test (expects `crashed p.diff: boom`); skills/direct/scripts/try-breaks: a crash with no output prints an empty tail instead of (no output) -> try-breaks-test "AC2: a crash with no output" |
| US-1.AC3 | 57dabc3 | yes | Tries: skills/direct/scripts/try-breaks: a crashed patch sets bad=0 -> try-breaks-fail-line-test (expects exit 1); skills/direct/scripts/try-breaks: a missed patch sets bad=0 -> try-breaks-test "AC3: a missed patch exits 1" |
| US-1.AC4 | 7dc1f2b | yes | Tries: skills/direct/scripts/patch-lib.sh: patch_restore runs git checkout -q -- . (wipes an unrelated uncommitted change) -> try-breaks-rewrite-test; skills/direct/scripts/try-breaks: patch put back only when the command exits 0 -> try-breaks-fail-line-test. A third try removing the INT and TERM traps was missed, but the AC4 SIGINT and SIGTERM tests passed with it, measuring that bash's EXIT trap still puts the code back, so the AC stays true |
| US-1.AC5 | 780d054 | yes | Tries: skills/direct/scripts/try-breaks: the empty check runs before the does-not-exist check -> try-breaks-test "AC5: missing patch"; skills/direct/scripts/try-breaks: the patch checks stop at the first bad patch -> try-breaks-invalid-test "a cut-off diff and prose are not valid diffs, a blank file is empty" |
| US-1.AC6 | 32f99ff | yes | Tries: skills/direct/scripts/try-breaks: the usage check tests -n "$1" only, so a whitespace-only command is accepted -> try-breaks-test "AC6: a test command of only whitespace"; skills/direct/scripts/try-breaks: the usage check needs only one argument -> try-breaks-invalid-test "outside a git repo the usage check comes first" |
| US-1.AC7 | aca915a | no | Mutation: mutations/US-1.AC7.diff; bash skills/direct/scripts/test/try-breaks-test.sh && bash skills/direct/scripts/test/try-breaks-empty-test.sh && bash skills/direct/scripts/test/try-breaks-fail-line-test.sh && bash skills/direct/scripts/test/try-breaks-invalid-test.sh && bash skills/direct/scripts/test/try-breaks-load-fail-path-test.sh && bash skills/direct/scripts/test/try-breaks-load-fail-test.sh && bash skills/direct/scripts/test/try-breaks-rewrite-test.sh |
| US-1.AC8 | d106f62 | no | Mutation: mutations/US-1.AC8.diff; bash skills/direct/scripts/test/try-breaks-test.sh && bash skills/direct/scripts/test/try-breaks-empty-test.sh && bash skills/direct/scripts/test/try-breaks-fail-line-test.sh && bash skills/direct/scripts/test/try-breaks-invalid-test.sh && bash skills/direct/scripts/test/try-breaks-load-fail-path-test.sh && bash skills/direct/scripts/test/try-breaks-load-fail-test.sh && bash skills/direct/scripts/test/try-breaks-rewrite-test.sh |
| US-1.AC9 | 552513e | yes | Tries: skills/direct/scripts/try-breaks: repo check moved above the usage check -> try-breaks-invalid-test "outside a git repo the usage check comes first"; skills/direct/scripts/try-breaks: invalid-diff check moved after the uncommitted-changes check -> try-breaks-invalid-test "a prose patch beside an uncommitted change is still not a valid diff" |

What each `no` patch does, with the tests still passing:

- US-1.AC7: skips only summary lines starting `FAILED (errors=`, not every `FAILED (` line, so a lone `FAILED (unexpected successes=1)` or `FAILED (failures=1)` is reported `caught`, not `crashed`. Every lone summary line the tests use starts with `errors=`.
- US-1.AC8: after a run with a patch applied, checks only that patch's own files, not every patch's files, so a command that rewrites another patch's file during that run is not stopped. The only with-patch test case rewrites the applied patch's own file.

## Full suite

The full suite and the clean-checkout suite both passed.

## Out of Scope

none. `wf scope` listed install.sh (adds try-breaks to the chmod list, needed to run it) and six extra try-breaks test files added by the fix lines; no Out of Scope line excludes them. Both lines under Changes without a test happened in skills/final-review/references/grader.md.

## Structure

`wf size`: none
none. The seven try-breaks test files each set up their fixture repo inline, as 15 older tests in skills/direct/scripts/test do; `want()` in try-breaks-test.sh and try-breaks-invalid-test.sh print different messages (the second adds its Fix), and the two `case_()` helpers run different commands, so neither is a duplicate.

## Security

none

Coverage: the finder covered all 29 files in `git diff --name-only origin/main...HEAD`. Caller spot-checked: skills/direct/scripts/breaker-check:32 runs check-mutation, and skills/direct/scripts/check-mutation:12 sources patch-lib.sh, as the report says.

Safe because: try-breaks only applies patches that git confines to the repo's working tree, so a patch cannot write outside it. Proof: `bash <scratchpad>/proof.sh <try-breaks>` (a patch editing `../outside.txt`) -> `FAIL evil.diff: the patch does not apply.`, `try-breaks exit=2`, `outside.txt: secret=1` (unchanged), `status: []`.

## Behaviour

- skills/direct/scripts/try-breaks:11: a test command rewrites a patched file while one of the patches adds a new file; Kind: bad data left; `changed()` runs `git checkout -- $all`, which fails on the removed new file, so try-breaks prints the US-1.AC8 line and exits 2 but leaves the rewritten file modified, which US-1.AC8 forbids; money: no; Common: no (measured: 0 of 26 try-breaks patches this review's graders made add a file; normal path: a break that adds a file plus a command that rewrites source); probe `bash <scratchpad>/p4.sh` -> `before: []`, `error: pathspec 'new.py' did not match any file(s) known to git`, `FAIL ...: the test command changed a.py. ...`, `exit=2`, `after: [ M a.py]`; control `p4b.sh` without the new-file patch -> `after: []`. US-1.AC8 reworded to name this case (F09). Decided (fable): reword US-1.AC8's Given, one fix line with the AC8 test gap

### Notes

- skills/direct/scripts/try-breaks:29: two try-breaks runs at the same time in one checkout; Kind: false reply; Common: no (measured: 0 of 4 graders in this review shared a checkout; normal path: each grader has its own worktree); one run's break fails the other's tests, so a comment-only patch is `caught`; the manual edit, test, restore flow at Base gives the same false catch for two tries at once; older than this branch
- skills/direct/scripts/patch-lib.sh:4: a retry after try-breaks was killed with SIGKILL, which leaves the break applied; Kind: false reply; Common: no (measured: 0 of 4 grader runs in this review were killed; normal path: Ctrl-C, TERM to the group and to the parent all put the code back); the retry says to commit the leftover break, the same text check-mutation prints after the same kill; older than this branch
- skills/direct/scripts/patch-lib.sh:6: a patched path holding a space beside an uncommitted change in that file; Kind: false reply; Common: no (measured: 0 of 26 try-breaks patches this review's graders made touch a path with a space); the unquoted dirty check splits the path, so try-breaks applies the patch over the change (`missed`, exit 1) or says the patch does not apply; origin/main's check-mutation skips the same check for the same input (probe `bash <scratchpad>/space.sh <origin/main check-mutation>` -> `exit=0`, no uncommitted-changes line, `status: [ M "my dir/c.py"]`); older than this branch. Decided (fable): Out of Scope line plus a TODOS.md entry

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

- F08 try-breaks: a lone FAILED ( summary of any kind is crashed: fixes US-1.AC7
- F09 try-breaks: rewrite of another patch's file, and a new-file patch, are put back: fixes US-1.AC8 and Behaviour try-breaks:11

## OPEN

none
