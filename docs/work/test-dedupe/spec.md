# Stop test helpers being copied between test files

Status: approved
Branch: feature/test-dedupe
Base: origin/main
Date: 2026-12-01

## Problem

Branches built with /direct copy the same test helpers into several test files. On the ai-agent-pr1 branch, 8 Python helpers (FakeModel, FakeTools, reply, text, use, org, search_result, `_credits_for`) sat in two files each, two test files imported fixtures from another test module with `noqa: F401`, and one router mock was pasted into 7 frontend test files. The quality review saw the copies but only logged them, the AFK budget stopped the fix, and the final review never looked again. The build rules also never say to reuse a helper or add a case to an existing test, so five near-identical tests were written, one per AC.

## User stories

### US-1 The final review flags a test helper defined in two test files

As the owner, I want the final review to flag a test helper the branch defines in two or more test files, so that copies become a fix line instead of a note nobody acts on.

- US-1.AC1: Given a branch whose diff against its base adds `def reply(text):` at the top level of two Python test files `test_a` and `test_b` in a tests folder, when the duplicate-helper check runs on that branch, then it prints exactly one line: both paths from the repo root, sorted in byte order (LC_ALL=C) and joined by `, `, then `: reply. Fix: move reply into one shared test file (conftest.py for pytest fixtures, a shared helpers module for the rest) and import it from there.`, and it exits 0 whether or not it flagged anything. It prints one line per copied name and language group, listing every file that defines it, lines sorted by name in byte order, then by file list; a definition counts when its own line is added by the branch, in a new or a changed file, a moved or re-indented one included; two names shared by the same two files print two lines.
- US-1.AC2: Given a diff where the added lines hold any one of the following, when the check runs, then it prints nothing: `def reply` in one Python test file and `function reply` in one TypeScript test file; `def reply` added in one test file when another test file already had it before the branch; two `def test_sends(...)` or `class TestSends` in two files; `def reply` in two files that are not tests; `def reply` indented inside a class or function; `const api = vi.mocked(sendMessage)` in two TypeScript test files.
- US-1.AC3: Given the check flags a name during a final review, when the review records its warnings, then the feature's check-warnings log holds one line `dup-test-helpers final-review <files>: <name>` per flagged name, still one line after a second run; and the final review's instructions run the check at the structure step (also on a delta run), and tell the grader that a `dup-test-helpers` line is `real` when the copies do the same job, `false alarm` when the same name does different things, and that a `real` line's fix line logs a ruling that the named test files may change; and the quality reviewer's list of what to log no longer holds "duplicated test helpers" (this check owns it).
- US-1.AC4: Given the check runs with no `--log`, when it flags a name, then it prints the line and writes no log; given a `--log` folder that does not exist, a base that is not a commit, or a base that shares no history with HEAD, then it prints one `ERROR dup-test-helpers: <what>. Fix: <how>` line, exits 2 and writes nothing; given a branch with no changes, then it prints nothing and exits 0.
- US-1.AC5: Given a branch whose diff adds every line of two new TypeScript test files in a __tests__ folder, where a.test.ts holds at column 0 the four lines "const pair = (", "  left: string,", "  right: string,", "): Pair => ({ left, right })" and b.test.ts holds the one line "const pair = (left: string, right: string): Pair => ({ left, right })", when the check runs, then it prints exactly one line in US-1.AC1's format, listing both files and the name pair; given instead that both files hold at column 0 the four lines "const total = (", "  1 +", "  2", ")", then it prints nothing.

### US-2 The build rules say to reuse test code

As the owner, I want /direct's rules to say to reuse existing test helpers and tests, so that a builder adds a case instead of a copy.

- US-2.AC1: Given /direct's instructions, when a builder reads the per-AC test step, then it says to import a helper or fixture the tests already have instead of writing a copy, and that an AC whose test differs from an existing test only in its data adds a case to that test (a parametrized row or table entry) in its own red or guard commit.
- US-2.AC2: Given /direct's rule against editing a test after its red commit, when a builder reads it, then it allows one more exception: a later red or guard commit in the same part may move a helper from that part's test file into a shared test file, or turn that part's test into a table test, as long as no assertion is removed or loosened.

## Decisions

- Testing seams: the check's printed lines and exit code on a throwaway git repo with a base commit and a branch commit (US-1.AC1, AC2 and AC4), built like the state-machine check's test; the warning log after the check runs twice (US-1.AC3); the text of /direct's, the final review's and the quality reviewer's instructions (US-1.AC3, US-2).
- Command: a new build script `dup-test-helpers <BASE> [--log <feature-dir>]`, shaped like `state-machine` and reusing its error texts: it reads only lines added in `git diff <BASE>...HEAD` and writes each flagged name through `wf warn-log`.
- Test files: the build scripts' existing test-file pattern (a tests, tests_unit, __tests__ or fixtures folder, `test_*.py`, `*_test.py`, `conftest.py`, `*.test.*` and `*.spec.*` JS/TS files). A shared helpers file in a tests folder is a test file; once copies move there only one definition is left, so the Fix does not trip the check again.
- Language: Python (`.py`) and JavaScript/TypeScript (`.js`, `.jsx`, `.ts`, `.tsx`, with `.mjs`/`.cjs`/`.mts`/`.cts`) are compared only within their own group. Other languages are not checked.
- What counts as a helper: Python, a line starting at column 0 with `def`, `async def` or `class`, except names starting with `test_` or `Test`. TypeScript, a column-0 `function <name>` or `const <name> = ` followed by an arrow function or `function`, each with an optional `export ` and an optional `async ` (`export async function x`, `export const x = async () =>`); `export default` does not count; any other `const` is not a helper (it caught `api = vi.mocked(...)` in 4 files, all noise).
- Measured on ai-agent-pr1 at its last commit (Fable, 2026-12-01): the Python rule finds the 8 helpers above and no false alarm, 42 removable lines.
- Where it runs: only in the final review, not after each part. Fixing a test after its commit needs a ruling, and the final review's fix lines already write those.
- Grading: a `real` line fails the verdict and becomes a fix line in step 8 without the decision agent, like every other `real` warning. It does not go through the structure route, whose decision agent declines a refactor no AC needs (it declined a copied production helper on ai-agent-pr1).
- Log line: file list and name only, no line number and no `Fix:` text, because the log is matched exactly.
- Test examples use made-up names only.

## Out of Scope

- A copy of a helper that lives in a test file the branch did not change: common fixture names (`db`, `conn`, `store`) sit in 8 to 14 files in the app repo, so that would be noise.
- Spotting near-identical tests by their shape: a probe did not catch the five ai-agent-pr1 twins (their imports differ); US-2.AC1's rule is the only guard.
- Letting one red or guard commit name several AC ids: check-red-green already passes a commit that adds only a table row (measured by Fable).
- Deleting a test that proves the same AC at a second layer: deleting a test stays the user's call.
- Sending the quality review's free-text notes into the warning log.
- Copied `vi.mock` calls: vitest needs one in every file even with a shared factory, so it saves about 3 lines a file, the pasted router mock is an old habit in about 50 files, and matching it needs bracket tracking.
- Imports from another test module (the `noqa: F401` ones): they reuse a helper instead of copying it, so they add no lines.
- Cleaning up the copies already on ai-agent-pr1.

## Manual check

1. In the ai-agent-pr1 worktree at commit cdfc61805, run the new check against `origin/staging`: it prints a line for each of ask, org and reply (the 8 Python helpers were moved into one shared file on that branch after this spec was measured).
2. Read /direct's per-AC test step and its test-edit rule: both reuse sentences are there.
