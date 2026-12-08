# Shorter tests: final review

Verdict: FAIL
Spec: docs/work/shorter-tests/spec.md
Range: origin/main...7ae3313bbf71d043e6021cb5fec1fba4ca7bc6c1
Mode: full
Date: 2026-12-08

## In short

- Not ready: the build mostly works and both test suites pass, but five gaps need fixing first.
- Next: clear the session, run /direct on the spec to build the five fixes, then run this review again.
- Worth a look: the frozen-test check lets some ways of switching a test off through, and the copy check flags vi.mock blocks it should skip.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d956226 | no | Mutation: mutations/US-1.AC1.diff; bash skills/direct/scripts/test/check-red-green-fix-per-review-test.sh |
| US-2.AC1 | d36a4da | yes | Tries: skills/direct/scripts/dup-test-blocks: `export LC_ALL=C` removed -> dup-test-blocks-test "AC1 byte order by file list"; skills/direct/scripts/dup-test-blocks: leading tabs no longer trimmed -> dup-test-blocks-test "AC1 lines differing only in spaces and tabs at the ends match" |
| US-2.AC2 | 82d6707 | yes | Tries: skills/direct/scripts/dup-test-blocks: a 6-line window no longer has to sit in one run -> dup-test-blocks-test "AC2 six lines with a blank line after the third" and "... import line after the third"; skills/direct/scripts/dup-test-blocks: language group dropped from the block key -> dup-test-blocks-test "AC2 one Python and one TypeScript test file" |
| US-2.AC3 | 9a998fc | yes | Tries: skills/direct/scripts/dup-test-blocks: `wf warn-log` call removed -> dup-test-blocks-test "AC3 log after two runs"; skills/direct/scripts/dup-test-blocks: `--log` folder check removed -> dup-test-blocks-test "AC3 missing --log dir" |

## Full suite

The full suite passed in both lanes, the full one and the clean checkout with no env file.

## Out of Scope

- skills/direct/scripts/dup-test-blocks:35: the spec's Out of Scope line "Copied `vi.mock` calls ... (vitest needs one in every file)" and DECISIONS.md ("copied `vi.mock` calls are not flagged") say these are not flagged, but the check flags them. Probe: two test files each adding the same 6-line `vi.mock('@/api', () => ({ ... }))` block print `__tests__/a.test.ts, __tests__/b.test.ts: 6 copied lines starting "vi.mock('@/api', () => ({". Fix: move the block into one shared test file and call it from each.` and exit 0. In the app repo, 84 of 443 test files hold a `vi.mock` block of 6 or more lines (measured). Decided (fable): new AC US-2.AC6 (F05).

`## Changes without a test`: all 6 lines happened (skills/final-review/SKILL.md steps 5b, 7 and 8; skills/direct/SKILL.md Breaker and Parts; CLAUDE.md code rule; skills/spec/SKILL.md rule 7; DECISIONS.md entry).

## Structure

`wf size`: none
none

## Security

none

Covered: every file in `git diff --name-only origin/main...HEAD` (12 files: 2 scripts, 2 tests, 8 docs and skills). Caller spot-checked: skills/direct/scripts/wf:569 `warn-log`, which writes the line with `printf '%s\n'` and dedupes with `grep -Fxq`, as the report said.

Safe because: dup-test-blocks never runs text from the diff as a shell command; file names and lines only reach `echo` and a quoted `wf warn-log` argument. Proof: `bash /var/folders/p3/2yd3_1p56sq_vg6kkp5dnykr0000gn/T/tmp.4MWRpe8Rnh/proof.sh "$PWD/skills/direct/scripts"` (two test files, one named `__tests__/$(id>PWNED).test.ts`, both adding a 6-line block whose second line is a backtick command writing PWNED2) -> it printed `__tests__/$(id>PWNED).test.ts, __tests__/b.test.ts: 6 copied lines starting "beforeEach(() => {". ...`, exit 0, the log line `dup-test-blocks final-review __tests__/$(id>PWNED).test.ts, __tests__/b.test.ts: beforeEach(() => {`, and `ls` found neither PWNED nor PWNED2.

## Behaviour

- skills/direct/scripts/check-red-green.sh:192: a `test(US-1.AC1): fix per review` commit that only adds lines but switches the frozen test off without one of the 5 listed markers (`exit 0` above the assertion, `xit(`, `it.skipIf(true)(`, `describe.skip.each(`, `test.fails(`, a Python `def test_red(): pass` that shadows the frozen test). Kind: false reply. The user gets `OK   frozen US-1.AC1: <sha> added lines to tests/ac1.sh after its red commit (fix per review)` and exit 0 while the test no longer guards anything; origin/main prints `FAIL frozen ... changed tests/ac1.sh after its red commit` and exit 1. Money: no. Common: no (measured: 0 of 0 `fix per review` commits that add lines to a frozen file; normal path: a helper adds a test after a review and has no reason to switch the old one off). Probe: `bash /tmp/probe.dN5D/p1.sh` -> `OK   frozen US-1.AC1: dfdf1d29 added lines ... (fix per review)`, `exit=0`; `bash /tmp/probe.dN5D/p2.sh` -> OK for all but `@unittest.skip(`. Decided (fable): new AC US-1.AC2 (F02).
- skills/direct/scripts/dup-test-blocks:18: two test files both held the same block before the branch, and the branch only reindents it (wraps each in `describe`). Kind: false reply. The user gets `__tests__/a.test.ts, __tests__/b.test.ts: 6 copied lines starting "beforeEach(() => {". Fix: ...` and, with `--log`, a check-warnings.log line, though the branch copied nothing. Money: no. Common: no (measured: 0 of 0 branches run through the new check; normal path: a branch rarely reindents the same block in two old test files). Probe: `bash /tmp/probe.dN5D/p3.sh` section a -> the line above, exit 0. Decided (fable): new AC US-2.AC4 (F03).
- skills/direct/scripts/dup-test-blocks:18: the branch renames a test file that already had the block (`--no-renames`), and a new test file copies it. Kind: false reply. The user gets `__tests__/c.test.ts, __tests__/new.test.ts: 6 copied lines ...`; US-2.AC2 says a copy of lines a test file had before the branch prints nothing. Money: no. Common: no (measured: 0 of 0 branches run through the new check; normal path: renaming a test file in the same branch that copies from it is rare). Probe: `bash /tmp/probe.dN5D/p3.sh` section b -> that line, exit 0. Decided (fable): new AC US-2.AC4 (F03).
- skills/direct/scripts/dup-test-blocks:23: two new test files whose paths hold a space (`__tests__/my a.test.ts`, `__tests__/my b.test.ts`) with the same 6 lines. Kind: false reply. The user gets no output and exit 0, because git ends a `+++` header holding a space with a tab and the test-file patterns then fail. Money: no. Common: no (measured: 0 of 443 app test paths hold a space). Probe: `bash /tmp/probe.dN5D/p3.sh` section c -> `exit=0`, and `od -c` shows `\t` before `\n` on each `+++` line. Decided (fable): new AC US-2.AC5 (F04).

### Notes

none

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

- F01 other subjects ending fix per review: fixes US-1.AC1
- F02 more skip markers in fix per review: fixes Behaviour line 1 (new US-1.AC2)
- F03 old blocks reindented or renamed: fixes Behaviour lines 2 and 3 (new US-2.AC4)
- F04 test paths holding a space: fixes Behaviour line 4 (new US-2.AC5)
- F05 vi.mock calls not counted: fixes Out of Scope line 1 (new US-2.AC6)

## OPEN

none
