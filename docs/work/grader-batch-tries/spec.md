# Grader runs its break tries in one call

Status: approved
Branch: feature/grader-batch-tries
Base: origin/main
Date: 2026-12-08

## Problem

In /final-review, each grading agent proves an AC's test is honest by breaking the production code at least twice and seeing a test fail. Today it does every try as three separate commands: edit, run the tests, restore. One grader on the ai-agent-durable-limit review took 94 turns and 52 shell calls this way, and graders were 37% of that review's token cost (measured from the session log). Each extra turn re-reads the whole conversation, so the turn count, not the work, drives the cost.

## User stories

### US-1 Run several saved breaks in one call

As a grading agent, I want to save each break as a patch and run them all with one command, so that two tries cost one test call instead of six commands.

- US-1.AC1: Given a test command and two patches that each change production code, when `try-breaks "<test command>" <patch> <patch>` runs, then it applies each patch alone to the unchanged code, runs the test command from the repo root, puts the code back, and prints to standard output one line per patch in the order given, naming the patch as it was typed: `caught <patch>: <line>` when the command exited non-zero and its output holds a line with the word FAIL or FAILED followed by a colon or space, other than the two kinds of line US-1.AC7 names (`<line>` is the first such line), `missed <patch>` when it exited 0, even when its output holds a FAIL line (for example a command that prints `FAIL: x` and exits 0 is `missed`).
- US-1.AC2: Given a patch after which the test command exits non-zero with no FAIL or FAILED line in its output (for example a patch that breaks an import, so no test runs), when try-breaks runs it, then it prints `crashed <patch>: <the last output line>` for that patch, not `caught`; when the command printed nothing, the line is `crashed <patch>: (no output)`.
- US-1.AC3: Given patches where at least one is missed or crashed, in any order (for example a missed patch followed by a caught patch), when try-breaks finishes, then it exits 1; when every patch is caught it exits 0.
- US-1.AC4: Given any run of try-breaks, including one where the test command crashes with a patch applied, one interrupted with Ctrl-C, and a repo with an uncommitted change in a file no patch touches, when it ends, then `git status --short` prints the same as before it started.
- US-1.AC5: Given any of these, when try-breaks runs, then it prints `FAIL <patch or command>: <problem>. Fix: <how to repair it>`, prints no `caught` or `missed` line, applies no patch, and exits 2. The cases (including a touched file whose uncommitted change also stops the patch applying, which gets the uncommitted-changes line): a patch file that does not exist; an empty patch; a patch that does not apply to the unchanged code; a file a patch touches that has staged or unstaged changes; the test command exiting non-zero with no patch applied. Every patch is checked before the first patch is applied, and each patch with a problem gets one FAIL line, in the order the patches were given, for the first of these that holds: the file does not exist, it is empty, a file it touches has staged or unstaged changes, it does not apply. The test command is run with no patch only when no patch has a problem, so a run prints either patch FAIL lines or one command FAIL line.
- US-1.AC6: Given no test command, a test command that is empty or only whitespace, or a test command and no patches, when try-breaks runs, then it prints `usage: try-breaks "<test command>" <patch>...` with a `Fix:` and exits 2.
- US-1.AC7: Given a patch after which the test command exits non-zero and every FAIL or FAILED line in its output is one of these two kinds (for example output whose only FAIL or FAILED line is `FAILED (failures=1)` or `FAILED (unexpected successes=1)`), when try-breaks runs it, then it prints `crashed <patch>: <the last output line>` for that patch, not `caught`, and exits 1. The two kinds, which never count as a FAIL or FAILED line in US-1.AC1 and US-1.AC2: a line where the word FAIL is followed by a file path and then the same path in square brackets (vitest prints ` FAIL  <file> [ <file> ]` when a test file could not be loaded), and a line that starts with `FAILED (` (unittest's closing summary, such as `FAILED (errors=1)` or `FAILED (errors=1, skipped=1)`). When the output also holds a FAIL or FAILED line of another kind (such as unittest's `FAIL: test_limit` above `FAILED (failures=1)`), the patch is `caught` and `<line>` is the first line of another kind.
- US-1.AC8: Given a test command that changes a file a patch touches (for example a format step that rewrites source files), either on its run with no patch or only on a run with a patch applied, including a run where it changes a file that a patch other than the applied one touches (for example a command that rewrites `b.txt` while the patch editing `a.txt` is applied), and including when another patch given in the same call adds a new file (for example one patch that adds `new.py`, one patch that edits `a.py`, and a test command that rewrites `a.py`), when try-breaks runs, then it stops at that run, prints `FAIL <command>: the test command changed <file>. Fix: use a test command that only runs the tests and rewrites no source file, then re-run.` (`<file>` lists each changed file a patch touches, joined with a comma and a space), prints no `caught`, `missed` or `crashed` line for the patch applied during that run or for any later patch, exits 2 whatever lines earlier patches got, and `git status --short` prints the same as before it started. When the run with no patch also exits non-zero, the one command FAIL line is this one.
- US-1.AC9: Given a patch file holding text that git cannot read as a diff (for example a diff cut off part-way, or plain prose), when try-breaks runs, then that patch's FAIL line under US-1.AC5 is `FAIL <patch>: the patch is not a valid diff. Fix: save the break again with git diff --output=<patch> -- <the files you changed>, and do not edit the patch file by hand.`, not `the patch is empty`; in US-1.AC5's order this case comes after "it is empty" and before the uncommitted-changes case, and `the patch is empty` stays the line for a patch file with no bytes or only whitespace. Given a test command and a patch, when try-breaks runs from a folder that is not inside a git repo, then the only line it prints to standard output is `FAIL try-breaks: not in a git repo. Fix: cd into the repo the patches were made in, then re-run.` and it exits 2; the usage check of US-1.AC6 still comes first.

## Changes without a test

- wording: the grader brief's "Try to break it" step tells the grader to make each try in one shell call that edits the code, saves it with `git diff --output=<scratch dir>/<AC id>-<n>.diff -- <files>` and restores the files, then to run all of an AC's tries with one try-breaks call, and to replace any `crashed` try with a new one; a `missed` line's patch is the one it copies to `<PATCH_DIR>/<AC id>.diff` for a `no` row.
- wording: the grader brief's Grade step builds a `yes` row's `Tries:` Note from the try-breaks `caught` lines.

## Decisions

- Data: patches are ordinary `git diff` files; the test command is one string run with `bash -c` from the repo root, like check-mutation runs a Note's command.
- Boundaries: the test command runs once with no patch before any patch is applied, so a command that already fails is reported (AC5) instead of every patch looking caught.
- Boundaries: a run of the full suite still goes through the suite script, as the grader brief says today; try-breaks is for the AC's narrowed test command.
- Testing seams: the try-breaks command's printed lines, its exit code, and `git status --short` in a throwaway fixture repo, as the existing script tests do.
- Placement: it lives beside check-mutation in /direct's scripts, so the breaker step can use it later (because the grader brief already points at /direct's scripts).
- A crash is not a catch: a non-zero exit counts as caught only when a test reported a failure, because a break that stops the tests from running proves nothing about the AC's test. The grader treats a `crashed` patch as a try that does not count and makes another. No time limit on the test command.
- Shared patch handling: applying a patch, checking it applies, refusing a touched file with uncommitted changes, and putting the code back (also on Ctrl-C) are one piece of code that try-breaks and the existing mutation check both use, so the two cannot drift apart; the mutation check's printed lines and exit codes stay as they are.
- A patch that only changes a comment runs like any other and is normally `missed`; try-breaks does not judge what a patch changes (see Out of Scope).

## Out of Scope

- Changing the /direct breaker step to use try-breaks (later, once graders show the saving).
- Changing how many tries a `yes` needs, or the grader's model (could change findings; needs evidence first).
- Detecting wording-only patches inside try-breaks (check-mutation already does this for `no` rows).
- Slimmer agent types and the lead not reading the subagent briefs (separate changes).
- A patch that touches a path holding a space (for example `my dir/c.py`): try-breaks does not notice uncommitted changes in that file, so it prints `missed` or `the patch does not apply` instead of the uncommitted-changes line of US-1.AC5. check-mutation on origin/main behaves the same; see TODOS.md.

## Manual check

1. On the next /final-review with more than one part, open a grader's session log: it should make one try-breaks call per AC, and its turn count should be well under the 94-turn grader above.
2. In a scratch repo, run try-breaks with one patch that breaks a tested function and one that changes only a comment: expect one `caught` line, one `missed` line, exit 1, and a clean `git status`. Add a patch that deletes the function's import: expect a `crashed` line.
