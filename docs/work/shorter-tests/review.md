# Shorter tests: final review

Verdict: FAIL
Spec: docs/work/shorter-tests/spec.md
Range: origin/main...da664e33957adfa15e1b0df64028f6cf685ae9c7
Mode: full
Date: 2026-12-08

## In short

- Not ready: both test suites pass and security is clean, but three tests miss a break and three edge cases misbehave.
- Next: clear the session, run /direct on the spec to build the six fixes, then run this review again.
- Worth a look: a review ruling naming two test files covers neither, so a fix moving a copied block would be refused.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d956226 | no | Mutation: mutations/US-1.AC1.diff; bash skills/direct/scripts/test/check-red-green-fix-per-review-test.sh && bash skills/direct/scripts/test/check-red-green-review-subject-test.sh && bash skills/direct/scripts/test/check-red-green-marker-edge-test.sh |
| US-1.AC2 | 86f2572 | yes | Tries: skills/direct/scripts/check-red-green.sh: the `;` strip dropped from the whole-line `exit 0`/`return` match -> check-red-green-fix-per-review-test.sh (`exit 0;` and `return;` rows); skills/direct/scripts/check-red-green.sh: the non-letter guard before `xit(` dropped -> check-red-green-fix-per-review-test.sh (`process.exit(1)` row) |
| US-2.AC1 | d36a4da | yes | Tries: skills/direct/scripts/dup-test-blocks: LC_ALL=C changed to en_US.UTF-8 -> dup-test-blocks-test "AC1 byte order by file list"; skills/direct/scripts/dup-test-blocks: trailing spaces and tabs no longer trimmed -> dup-test-blocks-test "AC1 lines differing only in spaces and tabs at the ends match" |
| US-2.AC2 | 82d6707 | yes | Tries: skills/direct/scripts/dup-test-blocks: language group dropped from the block key -> dup-test-blocks-test "AC2 one Python and one TypeScript test file printed"; skills/direct/scripts/dup-test-blocks: name-and-comma lines no longer end a run -> dup-test-blocks-test "AC2 an eight-line import list printed" |
| US-2.AC3 | 9a998fc | yes | Tries: skills/direct/scripts/dup-test-blocks: log written with a plain append instead of wf warn-log -> dup-test-blocks-test "AC3 log after two runs"; skills/direct/scripts/dup-test-blocks: the --log folder check removed -> dup-test-blocks-test "AC3 missing --log dir" |
| US-2.AC4 | 9bfa9cf | no | Mutation: mutations/US-2.AC4.diff; bash skills/direct/scripts/test/dup-test-blocks-test.sh && bash skills/direct/scripts/test/dup-test-blocks-base-trim-test.sh && bash skills/direct/scripts/test/dup-test-blocks-vi-mock-test.sh |
| US-2.AC5 | 7102e98 | yes | Tries: skills/direct/scripts/dup-test-blocks: path cut at the first space -> dup-test-blocks-test "AC5 test paths holding a space"; skills/direct/scripts/dup-test-blocks: trailing tab kept in the path -> same test |
| US-2.AC6 | f239c40 | no | Mutation: mutations/US-2.AC6.diff; bash skills/direct/scripts/test/dup-test-blocks-test.sh && bash skills/direct/scripts/test/dup-test-blocks-base-trim-test.sh && bash skills/direct/scripts/test/dup-test-blocks-vi-mock-test.sh |

## Full suite

The full suite passed in both lanes, the full one and the clean checkout with no env file.

## Out of Scope

none

`wf scope` listed 4 test files no part line names: skills/direct/scripts/test/check-red-green-marker-edge-test.sh (ba6b82f), check-red-green-review-subject-test.sh (f4c6087), dup-test-blocks-base-trim-test.sh (a890a2d) and dup-test-blocks-vi-mock-test.sh (1beae2a). Each was added by a `test(<AC>): fix per review` commit of the part that owns that AC, and holds only tests for it; no Out of Scope line excludes them.

`## Changes without a test`: all 6 lines happened (skills/final-review/SKILL.md steps 5b, 7 and 8; skills/direct/SKILL.md Breaker and Parts; CLAUDE.md code rule; skills/spec/SKILL.md rule 7; DECISIONS.md entry "Shorter tests (2026-12-08)").

## Structure

`wf size`: none
none

## Security

none

Covered: every file in `git diff --name-only origin/main...HEAD` (27 files: 2 scripts, 6 tests, 19 docs and skills). Caller spot-checked: skills/direct/scripts/wf:575 `warn-log`, which takes its arguments quoted, writes the line with `printf '%s\n'` and dedupes with `grep -Fxq`, as the report said.

Safe because: neither changed script runs text from the diff or a commit as a shell command; file names and lines reach only `echo`, awk through `ENVIRON`, and a quoted `wf warn-log` argument. Proof: `bash /tmp/fr-shorter.ctD5/proof/proof.sh "$PWD/skills/direct/scripts"` (two test files, one named `__tests__/$(touch PWNED).test.ts`, both adding a 6-line block whose lines hold `` `touch PWNED2` `` and `$(touch PWNED3)`, run with `--log`) -> printed `__tests__/$(touch PWNED).test.ts, __tests__/b.test.ts: 6 copied lines starting "beforeEach(() => {". Fix: ...`, `exit=0`, the log line `dup-test-blocks final-review __tests__/$(touch PWNED).test.ts, __tests__/b.test.ts: beforeEach(() => {`, and `planted files: 0`; then a red commit adding `tests/$(touch${IFS}PWNED4).sh` and a `test(US-1.AC1): fix per review` commit adding lines holding `` `touch PWNED5` ``, `$(touch PWNED6)` and `def test_x$(touch${IFS}PWNED7)(` -> the red and green check printed `OK   frozen US-1.AC1: <sha> added lines to tests/$(touch${IFS}PWNED4).sh after its red commit (fix per review)`, `crg exit=0`, and `planted files (red/green): 0; in cwd: 0`.

## Behaviour

- skills/final-review/SKILL.md:59 (with the ruling lookup at skills/direct/scripts/check-red-green.sh:115): the final review grades a `dup-test-blocks` line `real` and logs the one ruling the step words, `<F id> (final-review): <test files> may change: ...`, with the check's comma-joined file list. Kind: false reply. The ruling lookup matches only `): <one path> may change:`, so the ruling covers no file: /direct's fix commit moving the block gets `FAIL frozen ... changed tests/a.test.sh after its red commit` and the same for b, exit 1, though the skill says the ruling lets /direct move the copies. Money: no. Common: yes (measured: 0 of 0 `real` dup-test-blocks lines graded so far; normal path: every dup-test-blocks line names 2 or more test files, so every such ruling has a comma-joined list). Probe: `bash /tmp/fr-shorter.ctD5/behaviour/p1b-ruling-real-fix-round.sh` -> the ruling `F01 (final-review): tests/a.test.sh, tests/b.test.sh may change: ...`, then two `FAIL frozen US-1.AC1: ... changed tests/<a|b>.test.sh after its red commit` lines, `exit 1`. On origin/main the same ruling text gets the same two `FAIL frozen` lines and exit 1 (`bash /tmp/fr-shorter.ctD5/behaviour/p1b-main.sh`, the flaw sits in its `dup-test-helpers` line); it is still a finding because origin/main cannot produce a `dup-test-blocks` line, and the promise at skills/final-review/SKILL.md:59 is new on this branch. Decided (fable): new AC US-2.AC7, the ruling lookup reads a comma-joined list (F09).
- skills/direct/scripts/dup-test-blocks:22: the branch moves two test files that already shared a 6-line block to a new folder and fixes each one's relative import, so git reports a rename with edits (R080). Kind: false reply. The user gets `__tests__/screens/a.test.ts, __tests__/screens/b.test.ts: 6 copied lines starting "beforeEach(() => {". Fix: move the block into one shared test file and call it from each.`, though the branch copied nothing. Money: no. Common: no (measured: 0 of 0 branches run through the check that move test files; normal path: moving test files during feature work is rare). Probe: `bash /tmp/fr-shorter.ctD5/behaviour/p6-rename-with-import-edit.sh` -> `R080` for both files, then that line, `exit 0`. origin/main has no copied-block check. Decided (fable): new AC US-2.AC8, a file git's default rename detection reports as renamed counts as the file it was (F10).
- skills/direct/scripts/dup-test-blocks:43: in a test file the branch edits only the first line of an existing multi-line `vi.mock(` call, and further down adds the same 6-line `beforeEach` block it also puts in a new test file. Kind: false reply. The check keeps the `vi.mock` call open into the next hunk, takes `beforeEach(() => {` as the call's closing line, and prints nothing, exit 0, though the block was copied. Money: no. Common: no (measured: 0 of 0 branches run through the check; normal path: editing one line of a `vi.mock` call in the same file that gains a copied block is rare). Probe: `bash /tmp/fr-shorter.ctD5/behaviour/p4-vimock-across-hunks.sh` -> the diff with a `@@ -1 +1 @@` hunk on the `vi.mock` line and a second hunk adding the 6 lines, then no check output, `exit 0`. origin/main has no copied-block check. Decided (fable): new AC US-2.AC9, an open `vi.mock` call ends at the first line the branch did not add (F11).

### Notes

- skills/direct/scripts/check-red-green.sh:192: a `test(US-1.AC1): fix per review` commit only adds lines to a frozen test file whose name holds a non-ASCII letter (`tests/café.sh`); git quotes the path, so the adds-only allowance never applies and it prints `FAIL frozen ... changed "tests/caf\303\251.sh"`, exit 1. Kind: false reply. Common: no (measured: 0 of 361 tracked paths in this repo hold a non-ASCII character). Older than this branch.
- skills/direct/scripts/check-red-green.sh:187: a frozen test file whose path holds a space; `for f in $files` splits the path, so the check prints no `frozen` line for that file at all, whatever a later commit does to it. Kind: false reply. Common: no (measured: 0 of 361 tracked paths in this repo hold a space). Older than this branch.

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

- F06 fix per review subject with a prefix: fixes US-1.AC1 (repeat; decided tighten)
- F07 old block in a changed file: fixes US-2.AC4
- F08 blank line inside a vi.mock call: fixes US-2.AC6
- F09 ruling naming several files: fixes Behaviour line 1 (new US-2.AC7)
- F10 test files renamed with edits: fixes Behaviour line 2 (new US-2.AC8)
- F11 vi.mock call ends at an unchanged line: fixes Behaviour line 3 (new US-2.AC9)

## OPEN

none
