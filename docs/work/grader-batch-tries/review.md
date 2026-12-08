# Grader runs its break tries in one call: final review

Verdict: FAIL
Spec: docs/work/grader-batch-tries/spec.md
Range: origin/main...2e9531339f653a30f66e9152ce4ab6ad870a2899
Mode: full
Date: 2026-12-08

## In short

- Not done yet: three tests miss a break, and try-breaks gives a false answer in four cases.
- Run /clear, then /direct on the spec to build the fix lines, then /final-review again.
- Worth a look: a break that stops vitest or unittest loading counts as caught; that one would mislead real graders.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 7465bbd | no | Mutation: mutations/US-1.AC1.diff; bash skills/direct/scripts/test/try-breaks-test.sh && bash skills/direct/scripts/test/try-breaks-empty-test.sh && bash skills/direct/scripts/test/try-breaks-fail-line-test.sh |
| US-1.AC2 | 8f717d6 | yes | Tries: skills/direct/scripts/try-breaks: last() uses head -n 1 instead of tail -n 1 -> try-breaks-test "AC2: a break that stops the tests running is crashed, not caught"; skills/direct/scripts/try-breaks: last() prints "" instead of (no output) -> try-breaks-test "AC2: a crash with no output" |
| US-1.AC3 | 57dabc3 | no | Mutation: mutations/US-1.AC3.diff; bash skills/direct/scripts/test/try-breaks-test.sh && bash skills/direct/scripts/test/try-breaks-empty-test.sh && bash skills/direct/scripts/test/try-breaks-fail-line-test.sh |
| US-1.AC4 | 7dc1f2b | yes | Tries: skills/direct/scripts/patch-lib.sh: patch_restore runs git checkout -- . instead of git apply -R -> try-breaks-test "AC4: a patch whose test command crashes, beside an uncommitted change"; skills/direct/scripts/patch-lib.sh: the EXIT/INT/TERM trap line removed -> try-breaks-test "AC4: SIGINT" and "AC4: SIGTERM" |
| US-1.AC5 | 780d054 | no | Mutation: mutations/US-1.AC5.diff; bash skills/direct/scripts/test/try-breaks-test.sh && bash skills/direct/scripts/test/try-breaks-empty-test.sh && bash skills/direct/scripts/test/try-breaks-fail-line-test.sh |
| US-1.AC6 | 32f99ff | yes | Tries: skills/direct/scripts/try-breaks: argument check -ge 1 instead of -ge 2 -> try-breaks-test "AC6: a test command and no patches"; skills/direct/scripts/try-breaks: usage exits 1 instead of 2 -> try-breaks-test "AC6: no test command" |

What each `no` patch does, with the tests still passing:

- US-1.AC1: checks for a FAIL line before the exit code, so a command that exits 0 but prints `FAIL: x` is reported `caught`, not `missed`. No test runs a command that exits 0 and prints a FAIL line.
- US-1.AC3: a `caught` patch resets the exit code, so missed-then-caught exits 0, not 1. The only exit-code test puts caught first.
- US-1.AC5: checks "does not apply" before "has uncommitted changes". The dirty-file test's local edit still lets the patch apply, so the order is never tested.

## Full suite

The full suite and the clean-checkout suite both passed.

## Out of Scope

none. `wf scope` listed install.sh (adds try-breaks to the chmod list, needed to run it) and two extra try-breaks test files; no Out of Scope line excludes them. Both lines under Changes without a test happened in skills/final-review/references/grader.md.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 13 files in `git diff --name-only origin/main...HEAD`. Caller spot-checked: skills/direct/scripts/breaker-check:32 runs check-mutation on the breaker's result, as the report says.

Safe because: try-breaks only applies patches that git confines to the repo's working tree, so a patch cannot write outside it. Proof: `bash <scratchpad>/proof.sh` (a patch editing `../outside.txt`) -> `try-breaks exit=2`, `FAIL evil.diff: the patch does not apply.`, `outside.txt: secret=1` (unchanged).

## Behaviour

- skills/direct/scripts/try-breaks:28: a patch stops the test runner loading the tests (a broken import); Kind: false reply; vitest prints ` FAIL  src/calc.test.ts [ src/calc.test.ts ]` and unittest `FAILED (errors=1)`, so try-breaks prints `caught` and exits 0, though no test ran; money: no; Common: yes (measured: 0 of 0 try-breaks runs; normal path: frontend ACs in the app run `vitest run`, and a try that leaves a missing import is an ordinary mistake); probe `bash /tmp/beh-finder-gbt/p4.sh` -> `caught .../imp.diff:  FAIL  src/calc.test.ts [ src/calc.test.ts ]`, `rc=0`; `bash /tmp/beh-finder-gbt/p3.sh` -> `caught .../imp.diff: FAILED (errors=1)`, `rc=0`. New US-1.AC7, US-1.AC1 reworded (F04). Decided (fable): two kinds of FAIL line never count
- skills/direct/scripts/try-breaks:25: the test command rewrites a file the patch touches (a formatter or codegen step); Kind: false reply; the patch fails to apply or restore unnoticed, so try-breaks prints `missed` for breaks that are caught and leaves the file changed; money: no; Common: no (measured: 0 of 0 try-breaks runs; normal path: test commands do not usually rewrite source); probe `bash /tmp/beh-finder-gbt/p8.sh` -> `error: calc.py: patch does not apply`, `missed .../limit.diff`, `rc=1`, `status: [ M calc.py]`. New US-1.AC8 (F05). Decided (fable): refuse the command with one FAIL line, put the files back, exit 2
- skills/direct/scripts/try-breaks:3: the test command is an empty string; Kind: false reply; every patch is `missed` (which means every test passed) though no test ran; money: no; Common: no (measured: 0 of 0 try-breaks runs; normal path: the grader fills in a real command); probe `bash /tmp/beh-finder-gbt/p6.sh` -> `== empty test command`, `missed .../limit.diff`, `missed .../neg.diff`, `rc=1`. US-1.AC6 reworded (F06). Decided (fable): an empty or blank command gets the usage line
- skills/direct/scripts/try-breaks:14: a corrupt patch file, or a run outside a git repo; Kind: false reply; a corrupt patch gets `FAIL ...: the patch is empty`, and outside a repo a good patch gets `the patch does not apply`; money: no; Common: no (measured: 0 of 0 try-breaks runs; normal path: patches come from git diff, run from the repo root); probe `bash /tmp/beh-finder-gbt/p8.sh` -> `FAIL .../corrupt.diff: the patch is empty. Fix: make the break first...`, `error: corrupt patch at line 10`. New US-1.AC9 (F07). Decided (fable): separate 'not a valid diff' and 'not in a git repo' lines

### Notes

- skills/direct/scripts/try-breaks:15: a retry after try-breaks was killed with SIGKILL, which leaves the break applied; Kind: false reply; Common: no (measured: 0 of 0 try-breaks runs; normal path: Ctrl-C, TERM, HUP and SIGPIPE all put the code back); the retry's Fix says to commit the leftover break, the same text check-mutation prints after the same kill; older than this branch

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

- F01 try-breaks: exit 0 with a FAIL line is missed: fixes US-1.AC1
- F02 try-breaks: missed then caught exits 1: fixes US-1.AC3
- F03 try-breaks: uncommitted change reported before does-not-apply: fixes US-1.AC5
- F04 try-breaks: runner load failures are crashed, not caught: fixes Behaviour try-breaks:28 (US-1.AC7)
- F05 try-breaks: a test command that rewrites a patched file is refused: fixes Behaviour try-breaks:25 (US-1.AC8)
- F06 try-breaks: empty test command gets the usage line: fixes Behaviour try-breaks:3 (US-1.AC6)
- F07 try-breaks: corrupt patch and outside-a-repo messages: fixes Behaviour try-breaks:14 (US-1.AC9)

## OPEN

none
