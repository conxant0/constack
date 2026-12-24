# Decisions

Why the rules in this repo are the way they are. Only decisions still in force are here, plus what was tried and dropped. The full log up to 2026-12-23, with every retired stage, is in git: `git show a3b484f:DECISIONS.md`.

## Picking the route (`CLAUDE.md`)
- **The track follows the kind of work; the fresh review follows what the diff touches (2026-12-15).** Why: the old size levels (1 to 3) tied planning and review together. A subtle bug off the risk list skipped the fresh review, while a clear one-field change on the list paid for a grill and a spec. Gives up: a bug fix or scoped change that hits a review trigger takes one more session.
- **Skills, prompts and `CLAUDE.md` are product code, not docs (2026-12-15).** Why: they steer what agents do.
- **Small diffs get fewer steps (2026-12-15).** Docs and single-file bug fixes off the review triggers need no worktree, and a review with no spec is reported in the reply. Gives up: that review leaves no committed record.
- **`/direct` and `/final-review` start only when typed (2026-12-17).** Why: both run after `/clear`, so the session that wrote the code never reviews it. `/babysit` too: the owner chose to be the only one who starts a long unattended run. The model may start `/spec`, `/encode-comments`, `/pr`, `/resolve` and `/retro`, because the flag made it refuse steps `CLAUDE.md` told it to run. Gives up: an agent can open a draft PR or reply to reviewers without the owner typing the command.
- **Reuse before you write (2026-12-23).** Why: an agent hand-wrote about 50 lines of caching in an app that already used React Query for it. It had seen React Query and never compared the two, so the rule asks for a stated reason. Rejected: a `/final-review` check, which fails only on real problems.
- **In chat, a slash command with a file path goes in its own code block (2026-12-23).** Why: T3 Code 0.1.17 shows inline `/final-review docs/work/x/spec.md` as a `spec.md` link and the command is lost. Quoting the path was rejected because the quotes reach the skill. Delete the rule once T3 Code shows the inline form in full (`isSpacedAbsoluteFilePath` in its `packages/shared/src/markdownLinks.ts`).

## Spec
- **Every Decision a user can observe gets an example criterion (2026-10-29).** Why: a spec said what an unsupported filter should do, but no criterion showed it. Nothing checked it, and the app returned 0, which read as "none exist".
- **One fresh subagent reads the spec cold, asks questions and proposes cuts.** Why: on one app spec, a second read after approval found two cuts (2026-12-10). The owner took both, and the feature needed no new write to stored data.
- **The grill prices every new route, table, migration or stored write beside a cheaper version (2026-12-10).** Why: on that same spec, the extra scope came from one answer that sounded like a detail.
- **Specs stay near 15 criteria. None are about tests, and inputs that share a rule share a criterion (2026-12-02).** Why: one feature of 70 criteria took three working days, about 548 million tokens and 4 test lines per product line.
- **A criterion number is never reused or renumbered, and gaps are fine (2026-12-08).** Why: commits name criteria by number. Story numbers have no gaps, because a missing story is more likely a typo. Gives up: a deleted line can leave no record of who dropped it. `- US-n.ACm: removed (<who>, <date>: <why>).` keeps one.
- **Removals and wording changes get no test (2026-12-01).** Why: about 400 of 3,200 test lines here failed only when someone reworded a sentence or typed an old thing back.

## Build
- **Each criterion gets the cheapest real proof: a run of the real app, or a test seen failing first (2026-12-11).** Why: the last 11 app PRs added 5.6 test lines per code line. Gives up: no script proves a test failed before its code, and nothing tries to break each criterion's test, so a weak test can reach the PR.
- **Open questions are settled before any code (2026-11-27).** Why: in 4 replays of past features, 5 of the 6 bugs only the replays had came from a spec point the builder decided alone.
- **Facts first, then the decision (2026-12-12).** Why: the most expensive model took 45% of the spend on four features mostly because it gathered its own evidence, 17 to 54 turns at a time.
- **An unattended run blocks a part instead of taking its own recommendation on anything in the Escalate list (`skills/direct/references/decide.md`).** Why: one such pick would have changed app behaviour and a deliberate test (2026-10-29). Raising a limit is on that list because a limit is a budget, and automatic raises only go up.
- **One session builds, unless the work splits into 2 to 4 parts that share nothing (2026-12-14).** Gives up, when it splits: each worker re-reads the spec and the code, the lead may resolve merges by hand, and app runs come only at the end.
- **Comments are stripped before the full test run, and `/encode-comments` mostly suggests checks instead of writing them (2026-12-10).** Why: fewer tests and tokens. Gives up: suggestions from an unattended run live only in its log.
- **Fix rounds skip the full test run (2026-12-12).** Why: it saves 6 to 10 minutes a round, and `/final-review` runs it next. Gives up: a fix that breaks an unrelated test is caught one step later.
- **`Fix:` text belongs to checks, not to product tests (2026-12-08).** Why: one app PR spent about 192 lines wrapping such messages.

## Final review
- **It fails only on real problems; the rest are PR notes (2026-12-11).** Why: 8 review rounds on six app features changed no product line and took 636 minutes.
- **It hunts for bugs no criterion lists, and each must be reproduced (2026-11-19).** Why: four PR heads that had passed the review were sent back by the reviewer for states no criterion named. `/code-review` is not needed afterwards (2026-11-29). Gives up: cleanups, low-confidence findings and bugs no script reproduces.
- **A second review covers only what changed since the last one, after a PASS or a FAIL (2026-12-02).** A change to tests or docs alone skips the security and bug passes. `FULL` forces a whole review, and `afk-loop` does so after merging the base branch. Why: repeat reviews of unchanged code cost about 20 hours on one feature. Gives up: a second look at old code. On that feature it found about 10 weak tests, and in the 2 December run none was a product bug.
- **The clean checkout with no `.env` is tested first, and the normal checkout only if that fails (2026-12-12).** Why: the two never disagreed in 11 pairs, and skipping one saves about 21% of test time. Gives up: a test that fails only when an env var is set.
- **Every full test run through the suite scripts leaves a line in `suite-runs.tsv`, in the shared git folder (2026-12-09).** Why: two ways of counting repeated runs gave 120 and 17. Since 2026-12-21, `review-lanes --reuse` reads it to skip a run that already passed on the same code.
- **The security and bug passes read source files only (2026-12-12).** Why: the bug pass read 46 million tokens over 10 runs, and its largest outputs were tests, the changelog and work folders.
- **`wf verify-skill` finds the skill that runs the real app (2026-11-28, 2026-12-12).** It looks for the repo's `verify`, then its one `verify-*`, then `git config constack.verify`. The config lets a private overlay hold the skill. A skill that is set up but missing fails the review, because it was once skipped silently. Gives up: once a repo has a `verify-*` skill, a missing overlay no longer fails the review on its own.
- **The security prompt is adapted from `anthropics/claude-code-security-review` at commit c19afa74097b (MIT).**

## PR and unattended runs
- **`/pr` opens the draft with no preview (2026-12-08).** Why: the owner reviews on GitHub, so the preview was a wait with no review in it. Gives up: a look at the title and body before the team can see them.
- **`afk-loop` sets its own model and loads no global MCP servers (2026-12-12).** Why: 4 of 31 sessions had picked up a more expensive global model, and idle servers filled the context. Gives up: unattended sessions cannot call global MCP tools.
- **`afk-loop` turns off the ask-the-user tool (2026-11-21).** Why: nobody is there to answer.

## This repo
- **Finished `docs/work/` folders are deleted (2026-12-23).** Why: they were two thirds of the repo, and no skill reads a finished one. Gives up: an old review takes a `git log` to find.
- **Tests that share a setup share a file (2026-12-23).** 27 test scripts for `/direct` became 6, on one helper (`lib-fixture.sh`), and `test/lint-skill-paths.sh` took over checking that the files a skill names exist. Dropped with no replacement: the run without `flock`, the 246-character limit on `/final-review`'s description, the check that `/retro`'s first step names its script, and `test/run-all.sh`'s demand for pytest.
- **Scripts and tests run on macOS and Linux (2026-11-28).** Why: 4 of 27 test scripts failed on Linux. Every cause sat in the tests, mostly the macOS form of `sed -i`, which `test/lint-portable.sh` now refuses. A `SKIP` line counts as a failure, so a missing tool cannot look like a pass.
- **`install.sh` removes dead links that point into this checkout, and no others (2026-11-28).** Why: a deleted skill would otherwise leave a dead command.

## Tried and dropped
- **One file per ticket (`/slice`, then `/build`), dropped 2026-12-01.** It wrote 1,913 lines of planning where 56 did the job, and the tests were about as strong (4 replays).
- **Breaking the code once per criterion to test its test, dropped 2026-12-11.** In a replay of 12 past tickets (2026-11-09) it caught 0 of 4 tests that could never fail. A second reviewer, asked only about test quality, caught 3 of 4 for about the same cost. That reviewer was dropped on 2026-12-11 too, when `/direct` went back to building in one session.
- **Grading each criterion's test again in the final review, dropped 2026-12-10.** It repeated work the build had just done.
- **Scripts that flag copied test code, dropped 2026-12-11** to make the build lighter.
- **Tests that pin the wording of a prompt or skill, dropped 2026-12-01.** Every rewording cost an edit, and they caught nothing a user would notice.

## Still to measure
- Next 2 app features after 2026-12-11: test lines per code line (target under 3.5), cost per criterion against $1.64, and review rounds that change no product line.
- Next 5 app features after 2026-12-11: bugs found after the final review passed (manual check, PR review, CI, or a `fix(<feature>)` commit within 14 days of the merge), against the 4 features before it.
- Next 2 parallel builds after 2026-12-14: time and cost per criterion against solo builds.
- The final review's bug hunt: findings fixed against noise over 3 features (set 2026-11-19, no result recorded).
- Late January 2027: if "Reuse before you write" has changed nothing, delete it. If hand-written copies keep appearing, have `/final-review` list them under PR notes.
