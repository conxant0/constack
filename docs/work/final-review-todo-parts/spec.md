# Final review writes fix lines, not ticket files

Status: approved
Branch: feature/final-review-todo-parts
Base: origin/main
Date: 2026-11-29

## Problem

When /final-review fails, it writes one ticket file per fix and sends the owner to /build, but the owner now builds everything with /direct. The fixes land as table rows with ticket files and no Parts line, so the index mixes two formats, `wf parts` cannot read it, and afk-loop sends any feature with a tickets folder to /build. /resolve writes its big items the same way. This change makes both write fix lines in the index that /direct builds (GitHub issue 14).

## User stories

### US-1 The final review writes fix lines in the index

As the owner, when the final review fails, I want each fix added to the feature's index as a todo line that /direct builds, so that a feature has one index format and one build lane.

- US-1.AC1: Given the final-review instructions, when the review fails, then they tell it to append, per fix, a table row `| F<nn> | <title> | <blockers> | todo |` (numbering continues the index's highest F) and a Parts line `- F<nn>: <AC ids, or none (<removal|test isolation|refactor>)>; files: <paths>; fixes: <review.md section and line>`, then run `wf parts` on the index and apply every `Fix:` it prints before committing; and the instructions name no ticket file and no fix ticket template.
- US-1.AC2: Given the final-review instructions, when a fix re-delivers an AC, then they tell it to reword that AC in place in the spec so its Given holds the exact values that fail (for example "Given a note written `Carried from abc123`"), with no test code; and when a fix may edit a test that already exists, to log the ruling `F<nn> (final-review): <test file> may change: <what>` in the index's Rulings.
- US-1.AC3: Given the final-review instructions, when the review fails, then the hand-off it gives the owner is `/clear`, then `/direct <spec path>`, then `/final-review <spec path>`; and the test-only fix prompt no longer exists and no instruction refers to it.
- US-1.AC4: Given an index whose done part P1 lists US-1.AC2 and whose todo part F01 lists US-1.AC2 again, when `wf parts` runs, then it prints nothing about US-1.AC2, whichever of the two lines comes first; and given the same index with P1 still todo, or with US-1.AC2 on two todo F lines, it exits 1 and prints the line saying US-1.AC2 is listed under both.
- US-1.AC5: Given an index with the line `- F02: none (removal); files: a.sh, b.sh; fixes: review.md Out of Scope line 3, US-1.AC9`, when `wf parts` runs, then it accepts a part with no AC ids, takes only `a.sh` and `b.sh` as F02's files (a todo part listing `review.md` beside it reports no shared-file clash with F02), and does not count US-1.AC9 as delivered by F02; and given `- F03: none (docs); files: c.sh`, it exits 1 with a `Fix:` naming the three kinds removal, test isolation and refactor.
- US-1.AC6: Given a feature whose index has Parts lines, with or without a tickets folder, when `wf scope` runs, then a changed file listed after `files:` on any part line, whatever that part's status, is not printed, a changed file named only in a `fixes:` note or nowhere is printed with a `Fix:`, and files listed in ticket files of an existing tickets folder still count as planned.

### US-2 /direct builds only the fix lines still to do

As the owner, after a failed review, I want `/direct <spec>` to build only the new fix lines and leave the finished work alone, so that a fix round costs only the fixes.

- US-2.AC1: Given the /direct instructions, when the index has a todo row whose id starts with F (a fix round), then they tell it to skip the Open questions step, leave every done part alone, choose solo or orchestrated by counting only the AC ids on todo lines, and in solo mode build each todo line in index order, marking each done with `WF done` before the next.
- US-2.AC2: Given the /direct instructions on a fix round, when a fix line is built, solo or orchestrated, then they tell it to run the red/green check on that line with the feature's Base as the base and, as the start, the commit saved right before it began that line (solo builds one line at a time; orchestrated uses the commit the helper was dispatched from); to fix a `FAIL` about its own commits (at most 2 tries); and to send a `FAIL` about a commit before the start to the decision agent.
- US-2.AC3: Given part P1 done with a red commit that adds test file `t.sh`, and fix line F01 whose commit after the start changes `t.sh`, when the red/green check runs on F01 with the feature's Base and that start, then it prints a `FAIL frozen` line naming `t.sh` with a `Fix:`; and given the index's Rulings holds `- 2026-11-29, F01 (final-review): t.sh may change: <what>`, it prints an `OK frozen` line instead.
- US-2.AC4: Given fix line F01 re-listing US-1.AC2 whose only red commit comes before F01's start, when the red/green check runs on F01 with that start, then it prints a `FAIL` saying US-1.AC2 has no red or guard commit since the start.

### US-3 The unattended loop and the final gate follow the fix lines

As the owner running unattended, I want fix rounds sent to /direct even when an old tickets folder exists, so that the loop never sends work to /build.

- US-3.AC1: Given an index with a `## Parts` section, a tickets folder beside it, and an F row that is todo or doing, when afk-loop picks the build step, then it runs `/direct <spec> AFK`; and given the same index with no F row left to do, it runs `/build <index> AFK` as today.
- US-3.AC2: Given an index with a `## Parts` section and a todo F row, with or without a tickets folder, when `wf gate <spec> --final` runs, then the `## Parts` section decides the lane: it exits 1 and prints that not every part is done with a `Fix:` naming `/direct <spec path>`, and the word `/build` does not appear; and a part merged but still doing is named as today, with or without a tickets folder.

### US-4 /resolve writes big review items as fix lines

As the owner working through PR comments, I want big items added as fix lines like the final review's, so that /direct builds them and the index stays readable by `wf parts`.

- US-4.AC1: Given the /resolve instructions, when a big item has a spec and index, then they tell it to edit or add the AC, append a row and a Parts line `- F<nn>: <AC ids>; files: <paths>; fixes: <comment url> R# (decided by: reviewer|you)`, log `F<nn> (resolve): <test file> may change: <what>` in the index's Rulings when the fix may edit a test that already exists, run `wf parts` before and after (a line that appears only after is its to fix), and hand off with `/clear`, then `/direct <spec path>`, then `/final-review <spec path>`; and they name no ticket file, no fix ticket template and no /build route.

### US-5 The unattended loop can start straight after the spec

As the owner, right after approving a spec, I want to start the unattended loop instead of running /direct by hand, so that the whole build and review can run while I am away.

- US-5.AC1: Given a feature folder holding an approved spec and no index yet, when afk-loop runs with that folder's index path, then its first session is `/direct <spec> AFK`, it reads `Base:` from the spec, and it goes on to its build and review rounds once that session leaves an index; and when that session leaves no index, it stops with a message saying /direct wrote no index.
- US-5.AC2: Given the /spec instructions, when they hand off after approval, then they offer both `/clear`, then `/direct <spec path>`, and the unattended command `cd <worktree> && ~/.claude/skills/build/scripts/afk-loop <index path beside the spec>`.

## Decisions

- Testing seams: `wf parts`, `wf scope` and `wf gate --final` exit codes and printed lines; the red/green check's printed lines; afk-loop's chosen command; each skill's instruction text, checked by tests that read it.
- Fix round: the index has a todo row whose id starts with F. The start of a fix line is not stored in the index; /direct saves it when it begins the line. An interrupted first build has no F row, so it keeps today's resume path.
- A fix with no AC (removal, clean-checkout test isolation, structure refactor) is a line with `none (<kind>)` in place of AC ids; /direct builds it with no red commit and the existing tests stay green.
- Re-fixing an AC: the AC is reworded in place in the spec and listed again on the fix line; no lettered copy is added.
- `wf parts` allows an AC on more than one line only when at most one of those lines is not done, whatever their order.
- Two fix lines touching the same file are ordered by the final review applying `wf parts`' own `Fix:`; there is no separate ordering rule.
- The `fixes:` note goes last on the line; every reader of a part line stops at `; fixes:`.
- The review's `## Fix tickets` heading and the review checker's wording stay as they are; `(fixed in F<nn>)` grades keep working from the index table.
- Escalated questions stop the review before fix lines are written, so a fix round never carries open questions; a question /direct meets mid-build goes to the decision agent as today.
- The test-only fix route is deleted, overriding issue 14's Out of Scope line for it: it reads ticket files that no longer exist, and /direct builds a test-only fix as guard commits.
- The fix ticket template is deleted: after this change nothing reads it.

## Out of Scope

- Deleting /build and /slice, their ticket templates and the ticket-only checks in `wf` (follow-up: GitHub issue 17).
- Deleting existing tickets folders under the work folders.
- Renaming the review's `## Fix tickets` section or the checker's wording.
- Changing /direct's 6-AC limit for building solo.
- Moving the shared scripts out of the build skill's folder.
- Adding a `Fix:` to `wf scope`'s line for an index with no Parts lines (it goes with the ticket-only checks, GitHub issue 17).
- Rewording CLAUDE.md step 5 and README.md's step 5 row, which still say failures go back through /build (follow-up with GitHub issue 17).

## Manual check

1. Run the full suite; every suite passes.
2. In a scratch copy of a finished feature, add a todo `F01` row and the line `- F01: US-1.AC1; files: x.sh; fixes: review.md US-1.AC1` to its index, then run `wf parts` on it: it prints nothing. Run `wf gate <spec> --final`: it names `/direct`, not `/build`.
3. Read the final review's On FAIL step and /resolve's big-items step: each writes fix lines and hands off to `/direct`.
