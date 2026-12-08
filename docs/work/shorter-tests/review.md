# Shorter tests: final review

Verdict: PASS
Spec: docs/work/shorter-tests/spec.md
Range: origin/main...dd6b7a918d286214963064aaf48526e88c52f15c
Mode: delta since da664e33957adfa15e1b0df64028f6cf685ae9c7
Date: 2026-12-09

## In short

- Ready: both test suites pass, security is clean, and every criterion's tests catch a deliberate break.
- Next: run the spec's Manual check, then open the pull request against origin/main.
- Worth a look: three rare check gaps went to Out of Scope at your call, and two criteria were reworded to match their tests.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | d956226 | yes | Tries: skills/direct/scripts/check-red-green.sh: the `^` removed from the start of review_re -> check-red-green-fix-per-review-test "subject 'chore: test(US-1.AC1): fix per review' adding lines: exit 0, want 1"; skills/direct/scripts/check-red-green.sh: the removed-line count check loosened from `= 0` to `-le 1` -> check-red-green-fix-per-review-test "fix per review changing a line: exit 0, want 1"; skills/direct/scripts/check-red-green.sh: `xfail` dropped from the marker list -> check-red-green-fix-per-review-test "fix per review adding xfail: exit 0, want 1" |
| US-1.AC2 | 86f2572 | yes | Tries: skills/direct/scripts/check-red-green.sh: the xit/xdescribe/xtest lookbehind widened to `[^A-Za-z0-9_$]` -> check-red-green-marker-edge-test "fix per review adding '_xit(1)' got exit 0, want 1"; skills/direct/scripts/check-red-green.sh: the `s/;$//` strip dropped from the exit 0/return whole-line match -> check-red-green-fix-per-review-test "fix per review adding '<tab>exit 0;' got exit 0, want 1"; skills/direct/scripts/check-red-green.sh: optional `async ` removed from the added-line second-def match -> check-red-green-fix-per-review-test "fix per review adding '    async def test_red(self):' again got exit 0, want 1" |
| US-2.AC1 | d36a4da | yes | Tries: skills/direct/scripts/dup-test-blocks: spaces and tabs at the end of a line no longer dropped -> dup-test-blocks-test "AC1 lines differing only in spaces and tabs at the ends match"; skills/direct/scripts/dup-test-blocks: `export LC_ALL=C` removed -> dup-test-blocks-test "AC1 byte order by file list"; skills/direct/scripts/dup-test-blocks: a run no longer grows past 6 lines -> dup-test-blocks-test "AC1 eight-line run prints its full length once" |
| US-2.AC2 | 82d6707 | yes | Tries: skills/direct/scripts/dup-test-blocks: lines holding only a name and a comma no longer skipped -> dup-test-blocks-test "AC2 an eight-line import list printed"; skills/direct/scripts/dup-test-blocks: language group dropped from the block key -> dup-test-blocks-test "AC2 one Python and one TypeScript test file printed"; skills/direct/scripts/dup-test-blocks: file count counts each copy, not each file -> dup-test-blocks-test "AC2 six lines twice inside one test file printed" |
| US-2.AC3 | 9a998fc | yes | Tries: skills/direct/scripts/dup-test-blocks: log line writes the length in place of the first line -> dup-test-blocks-test "AC3 log after two runs"; skills/direct/scripts/dup-test-blocks: check that the --log folder exists removed -> dup-test-blocks-test "AC3 missing --log dir: exit 0"; skills/direct/scripts/dup-test-blocks: check that the base is a commit removed -> dup-test-blocks-test "AC3 bad base: exit 2" |
| US-2.AC4 | 9bfa9cf | yes | Tries: skills/direct/scripts/dup-test-blocks: the base-run rule switched off (`if (0)`) -> dup-test-blocks-test "AC4 old blocks reindented in two test files printed"; skills/direct/scripts/dup-test-blocks: an unchanged rename read as the new path instead of the old file's -> dup-test-blocks-test "AC4 a renamed test file and a new copy printed" |
| US-2.AC5 | 7102e98 | yes | carried from da664e3: Tries: skills/direct/scripts/dup-test-blocks: path cut at the first space -> dup-test-blocks-test "AC5 test paths holding a space"; skills/direct/scripts/dup-test-blocks: trailing tab kept in the path -> same test |
| US-2.AC6 | f239c40 | yes | Tries: skills/direct/scripts/dup-test-blocks: an open vi.mock call ended by the first non-blank added line whatever its indent -> dup-test-blocks-test "AC6 a vi.mock call then a copied block"; skills/direct/scripts/dup-test-blocks: a balanced one-line call read as open -> dup-test-blocks-vi-mock-test "a one-line vi.mock call then a copied block" |

US-2.AC4 and US-2.AC6 were `no` in the review at da664e3: a break the owner later moved to Out of Scope (F07 and F08, dropped on 2026-12-08) passed every test. Decided (fable): reword one sentence in each AC to the cases its tests read (spec commit 16a9e6a), keep the Out of Scope line, no fix line, no test changed. Both rows were graded again against the new wording with two new breaks each, all caught.

## Full suite

The full suite passed in both lanes, the full one and the clean checkout with no env file.

## Out of Scope

none

`wf scope` listed TODOS.md and 4 test files no part line names: skills/direct/scripts/test/check-red-green-marker-edge-test.sh, check-red-green-review-subject-test.sh, dup-test-blocks-base-trim-test.sh and dup-test-blocks-vi-mock-test.sh. Each test file was added by a `test(<AC>): fix per review` commit for an AC the index lists, as the earlier review found; TODOS.md holds only the owner-approved entry for the dropped F07 and F08.

`## Changes without a test`: all 6 lines happened (skills/final-review/SKILL.md steps 5b, 7 and 8; skills/direct/SKILL.md Breaker and Parts; CLAUDE.md code rule; skills/spec/SKILL.md rule 7; DECISIONS.md entry "Shorter tests (2026-12-08)").

## Structure

`wf size`: none
none

## Security

none

Covered: every file in `git diff --name-only da664e3...HEAD` (16 files: 1 branch-own test, 1 branch-own skill wording line, 14 merged from main or workflow docs). Caller spot-checked: skills/direct/scripts/check-red-green.sh:115 `ruling_for`, which matches only the exact key `"): <path> may change:"` through awk `ENVIRON`, as the report said.

Safe because: neither changed script runs text from the diff or a commit as a shell command; file names and lines reach only `echo`, awk through `ENVIRON`, and a quoted `wf warn-log` argument. Proof: `bash /tmp/fr-shorter.ctD5/proof/proof.sh "$PWD/skills/direct/scripts"` (re-run at HEAD, the delta does not change the fact) -> printed `__tests__/$(touch PWNED).test.ts, __tests__/b.test.ts: 6 copied lines starting "beforeEach(() => {". Fix: ...`, `exit=0`, the log line, `planted files: 0`, `OK   frozen US-1.AC1: e90705e0 added lines to tests/$(touch${IFS}PWNED4).sh after its red commit (fix per review)`, `crg exit=0` and `planted files (red/green): 0; in cwd: 0`.

## Behaviour

- skills/direct/scripts/check-red-green.sh:193: a `test(US-1.AC1): fix per review` commit only adds lines, and one added line starts with `++ ` (for example `++ it.skip('x')`); the `grep -v '^+++ '` that drops diff headers also drops this content line. Kind: false reply. The user gets `OK frozen US-1.AC1: d0c15450 added lines to tests/ac1.sh after its red commit (fix per review)` though a skip marker was added. Money: no. Common: no (measured: 0 of 1229 test files in the app repo hold a line starting `++ `). Probe: `bash /private/tmp/claude-501/s/894753792671/scratchpad/crg.sh` (case `plusplus`) -> that `OK frozen` line; origin/main's script printed `FAIL frozen ... changed`. Decided (owner): Out of Scope with a TODOS.md entry, fix when a real branch first hits it.
- skills/direct/scripts/check-red-green.sh:202: a frozen test file with Windows line endings, and a `fix per review` commit adds a whole-line `return` or `exit 0`; the whole-line match keeps the `\r` and misses the marker. Kind: false reply. The user gets `OK frozen US-1.AC1: ddb6be91 added lines to tests/ac1.sh after its red commit (fix per review)`. Money: no. Common: no (measured: 0 of 1229 test files in the app repo hold a `\r`). Probe: `bash /private/tmp/claude-501/s/894753792671/scratchpad/crg.sh` (case `crlf_return`) -> that `OK frozen` line; origin/main's script printed `FAIL frozen ... changed`. Decided (owner): Out of Scope with a TODOS.md entry, fix when a real branch first hits it.
- skills/direct/scripts/dup-test-blocks:37: a test path that git quotes even with core.quotePath=false (one holding `"`, `\` or a tab) fails the test-file pattern, so the file is skipped. Kind: false reply. The user gets nothing printed and exit 0 for two files that share a 6-line block. Money: no. Common: no (measured: 0 of 4215 tracked paths in the app repo hold a quote, backslash or tab). Probe: `bash /private/tmp/claude-501/s/894753792671/scratchpad/dtb.sh` (case `quote`) -> empty output, `rc=0`. origin/main has no copied-block check. Decided (owner): Out of Scope with a TODOS.md entry, under the owner's standing call of 2026-12-08 on rare inputs to this warning-only check.

### Notes

- skills/direct/scripts/dup-test-blocks:101: two different copied blocks with the same length and first line in the same two files print one line and one log line, because the log key is the same. Kind: bad data left. Common: no (measured: 0 of 0 branches run through the check; normal path: two different blocks that open on the same line and run the same length in the same two files is rare, and the next run flags the one left). Caused by this branch.
- skills/direct/scripts/check-red-green.sh:192: a `test(US-1.AC1): fix per review` commit only adds lines to a frozen test file whose name holds a non-ASCII letter (`tests/café.sh`); git quotes the path, so the adds-only allowance never applies and it prints `FAIL frozen ... changed "tests/caf\303\251.sh"`, exit 1. Kind: false reply. Common: no (measured: 0 of 365 tracked paths in this repo hold a non-ASCII character). Older than this branch.
- skills/direct/scripts/check-red-green.sh:187: a frozen test file whose path holds a space; `for f in $files` splits the path, so the check prints no `frozen` line for that file at all, whatever a later commit does to it. Kind: false reply. Common: no (measured: 0 of 365 tracked paths in this repo hold a space; 0 of the app repo's test paths). Older than this branch.

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
