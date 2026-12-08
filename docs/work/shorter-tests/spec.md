# Shorter tests: no new file per review fix, no copied setup, no message on every assertion

Status: approved
Branch: feature/shorter-tests
Base: origin/main
Date: 2026-12-08

## Problem

The owner's last 11 app pull requests (#501 to #517) added 2,083 lines of code and 11,619 lines of tests, about 5.6 test lines for each code line. The number of tests is not the cause: #510 has 49 test runs for 10 acceptance criteria, and reading them found 11 that repeat another. The length is. In #510's 7 screen test files, 851 of 1,618 lines are setup (imports, fake servers, sign-in, clock, constants) and not tests. Three workflow rules write those lines: a test added after a review must go in a new file, which copies the setup again; parts built at the same time each write their own fake server; and every assertion carries its own repair message, wrapped over four lines.

## User stories

### US-1 A test added after a review goes into the test file the part already has

As the owner, I want a test written after a reviewer broke the code to be added to the existing test file, so that it reuses that file's setup instead of copying it into a new file.

- US-1.AC1: Given a branch where commit `test(US-1.AC1): red` adds a test file and a later commit touches that same file with no ruling for it, when the red and green check runs, then the outcome depends on the later commit as follows. Subject `test(US-1.AC1): fix per review` and the commit only adds lines to the file (no line removed or changed): no `FAIL frozen` line for that commit, and the check exits 0. Subject `test(US-1.AC1): fix per review` and the commit removes or changes one line of the file: the `FAIL frozen` line it prints today, exit 1. Subject `test(US-1.AC1): fix per review` and an added line holds one of `.skip(`, `.only(`, `.todo(`, `pytest.mark.skip` or `xfail`: one line `FAIL frozen US-1.AC1: <sha> "<subject>" adds <marker> to <file> after its red commit. Fix: a fix per review commit may only add tests or table rows; take the marker out.`, exit 1. Any other subject that is not a red or guard commit, adding lines only: the `FAIL frozen` line it prints today, exit 1.

### US-2 The final review flags setup copied between test files

As the owner, I want the final review to flag a block of lines the branch copies into two or more test files, so that the copy becomes a fix line instead of staying in the pull request.

- US-2.AC1: Given a branch whose diff against its base adds the same 6 lines in a row, none of them blank, the first being `beforeEach(() => {`, to two test files `a.test.ts` and `b.test.ts` in a `__tests__` folder, when the copied-block check runs on that branch, then it prints exactly one line: both paths from the repo root, sorted in byte order (LC_ALL=C) and joined by `, `, then `: 6 copied lines starting "beforeEach(() => {". Fix: move the block into one shared test file and call it from each.`, and it exits 0 whether or not it flagged anything. Two lines are the same when they match after spaces and tabs at both ends are dropped; a line holding only spaces and tabs is blank. A run longer than 6 lines prints one line with its full length; a block in three files prints one line listing all three; when two of the files share a longer run around it, that longer run prints its own line too, with its own full length and first line (lines 1-6 in a, b and c and lines 1-8 in a and b print `a, b: 8 copied lines ...` and `a, b, c: 6 copied lines ...`); lines are sorted by file list, then by first line.
- US-2.AC2: Given a diff where the added lines hold any one of the following, when the check runs, then it prints nothing: the same 5 lines in a row in two test files; the same 6 lines in two test files with a blank line after the third; the same 6 lines in two test files with an import line after the third; the same 6 lines in one test file and one file that is not a test; the same 6 lines in one Python test file and one TypeScript test file; the same 6 lines in a test file the branch adds and a test file that already had them before the branch; the same 8-line import list (`import {`, six lines each a name and a comma, `} from '@/helpers'`) in two test files; the same 6 lines twice inside one test file.
- US-2.AC3: Given the check flags a block during a final review, when the review records its warnings, then the feature's check-warnings log holds one line `dup-test-blocks final-review <files>: <first line>` per flagged block, still one line after a second run. Given the check runs with no `--log`, then it prints the line and writes no log; given a `--log` folder that does not exist, a base that is not a commit, or a base that shares no history with HEAD, then it prints one `ERROR dup-test-blocks: <what>. Fix: <how>` line, exits 2 and writes nothing; given a branch with no changes, then it prints nothing and exits 0.

## Changes without a test

- wording: the final review's instructions run the copied-block check at the structure step (also on a delta run), and tell the grader that a `dup-test-blocks` line is `real` when the copies do the same job and `false alarm` when moving them would make the tests harder to read; a `real` line's fix line logs a ruling that the named test files may change.

- wording: /direct's Breaker section says a test for a break no test caught is added to the part's existing test file, as a new test or a table row, in the `fix per review` commit; a new test file is written only when the part has no test file for that side (server or screen).
- wording: /direct's Parts step says that when two or more parts will test the same screen or the same route, the test setup they share (fake server, sign-in, clock) is its own earlier part, and the later parts import it.
- wording: the owner's code rule "Enforce with a check" says the `Fix:` text belongs to checks and lint rules; an assertion in a product test carries no `Fix:` message, because the test's name says what broke.
- wording: /spec hard rule 7 adds that an AC names a case only when the code could treat it differently from a case already named; error kinds that take the same path are one case (for example "any failure but 404").
- wording: DECISIONS.md gets an entry dated 2026-12-08 with the measurements below and the reason for each change.

## Decisions

- Testing seams: the red and green check's printed lines and exit code on a throwaway git repo with a red commit and a later commit (US-1.AC1), built like its existing frozen tests.
- Copied-block check: a new build script shaped like the duplicate-helper check, reusing its error texts, its test-file pattern and its language groups. It reads only lines added in the diff against the base and writes each flagged block through the warning log.
- Import lines never count toward a run and end it, as a blank line does: a line starting `import `, `from ` or `} from `, and a line holding only a name and a comma. Every test file needs its own imports.
- Why a check and not only a rule: see "Wording alone did not hold" below. Measured on #510 the 6-line rule finds 184 lines, about a third of them import lists this check skips.
- Adds only: a commit "only adds lines" to a file when git counts zero removed lines for that file in that commit. A changed line counts as one removed and one added, so it fails.
- Skip markers: an added line that could switch a test off fails even in an adds-only commit, because that is the one way adding lines can weaken a frozen test.
- Rulings: a file with a ruling line passes as it does today, skip marker or not; the new allowance is checked only when there is no ruling.
- Per file: the verdict is given for each frozen file a commit touches, so one commit can pass for one file and fail for another. A `fix per review` commit that adds a new test file passes, as today.
- Subject: exactly `test(US-n.ACm): fix per review`, the same AC id pattern as a red commit. The id need not match the red commit that added the file.
- Marker match: the marker text anywhere in an added line, a comment or a string included. One `FAIL frozen` line for each file, naming the first marker found in the order the AC lists them.
- Renamed or deleted frozen file: fails as today.
- Measured on #510 (2,011 added test lines, Fable, 2026-12-08): 309 lines came from the 4 `fix per review` commits; 98 assertions carry a `Fix:` message, costing about 192 lines of wrapping; 184 lines sit in blocks of 6 or more lines copied between test files; the per-file helper functions and fake servers are 351 lines.
- Parts: #510's rename tests and delete tests were built as two parts at the same time, and each wrote its own fake server (its index, parts P1 and P2).
- Wording alone did not hold: the rule "import a helper the tests already have" was live from 2026-12-01, and #510, built from 2026-12-04, still has 851 setup lines in 7 files.
- Where the `Fix:` messages come from: no skill and no app rule asks for one on an assertion; the owner's code rule is the only line that names `Fix:` (inferred).
- Expected saving: 25% to 40% of added test lines (a guess from the numbers above, not measured). The owner asked for half, which these numbers do not support, and chose 3.5 test lines for each code line (about 37% fewer) as the target. The Manual check measures the real figure on the next app pull request.
- Open pull requests keep their tests: /direct forbids changing a test after its red commit, and this spec does not lift that.

## Out of Scope

- Copied `vi.mock` calls: the test-dedupe spec left them out (vitest needs one in every file) and that still holds.
- Deleting the 11 repeated test runs in #510, or any test in an open pull request: deleting a test stays the owner's call.
- A limit on test lines per code line: a small code change with many cases would fail it for no fault.
- Cutting server tests: in #510 they are 33 lines each and prove the server refuses the wrong person.
- The 4,111 lines of specs and reviews the same pull requests added.

## Manual check

1. Build the next app feature with /direct after this merges. Count added test lines and added code lines in its pull request: the test lines are under 3.5 for each code line (5.6 before). The number blocks nothing: a miss means another round of changes.
2. In that pull request, every `fix per review` test sits in a test file an earlier commit of the same part added, and no new test assertion carries a `Fix:` message.
3. In that feature's breaker results, every row is `yes`: the shorter tests still catch each tried break.
