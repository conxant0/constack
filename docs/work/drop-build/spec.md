# Delete /build and /slice

Status: approved
Branch: feature/drop-build
Base: origin/main
Date: 2026-11-30

## Problem

/direct now builds every spec and /final-review writes fix lines that /direct builds, but /build, /slice and their ticket checks are still installed and still named in the docs, /unblock and afk-loop. The owner reads about two lanes, afk-loop still carries a route to a lane nobody uses, and /unblock tells the owner to run /build. This change deletes the ticket lane and points everything that named it at /direct (GitHub issue 17).

## User stories

### US-1 The ticket lane is gone

As the owner, I want /build, /slice and everything only they use deleted, so that there is one build lane to read about and maintain.

- US-1.AC1: Given the repo after this change, when the installed skills are listed, then neither `build` nor `slice` is a skill (no skill file for either), and /slice's ticket and index templates and its references are gone.
- US-1.AC2: Given the repo after this change, when its files are listed, then the implementer prompt, the per-ticket reviewer prompt, the serial-mode reference and the model-required hook, with their tests, are gone, and the shared scripts and references other skills point at (`wf`, the decision prompt, the quality-reviewer prompt, the AFK reference, the red/green check and the rest) still exist where they were.
- US-1.AC3: Given `wf` after this change, when it is run with `check-plan`, `waves`, `chains` or `lane`, then it exits 2 with its usage line; and its header lists none of the four.
- US-1.AC4: Given `wf` after this change, when `wf gate` is run with `--build` or `--slice`, then it exits 2 with a usage line that names neither mode.
- US-1.AC4b: Given a repo with an ignored `.venv` folder that `.worktreeinclude` does not list, when `wf gate <spec> --direct` runs on an approved spec that passes `check-spec`, then it exits 1 and prints a line naming `.venv` and `.worktreeinclude` with a `Fix:`; and once `.worktreeinclude` lists `.venv`, it prints nothing about it.
- US-1.AC5: Given an index whose part lines list `a.sh` after `files:`, and a branch that changed `a.sh` and `b.sh`, when `wf scope` runs on that index, then it prints `b.sh` with a `Fix:` and does not print `a.sh`; and the same holds when a tickets folder beside the index holds a ticket file listing `b.sh` (scope never reads ticket files).
- US-1.AC6: Given an index with a `## Parts` section, a tickets folder beside it, and a part still todo, when `wf gate <spec> --final` runs, then it exits 1, names `/direct <spec path>`, and the word `/build` does not appear; and given the same index with every part done, it prints nothing about parts, tickets folder or not.
- US-1.AC7: Given the helper-git lint after this change, when it runs, then it scans the /direct helper prompt and /direct's guard step only, and its test passes with no implementer prompt present.
- US-1.AC8: Given an index whose part lines list `a.sh` after `files:`, and a branch that changed `a.sh` and the `.worktreeinclude` at the repo root, when `wf scope` runs on that index, then it prints nothing and exits 0; and given the branch also changed `b.sh` and `sub/.worktreeinclude`, then it exits 1 and prints one line for `b.sh` and one for `sub/.worktreeinclude`, each with a `Fix:`, and no line for the root `.worktreeinclude`.

### US-2 The unattended loop runs only /direct

As the owner running unattended, I want afk-loop to run `/direct <spec> AFK` for every build round, so that it never starts a lane that no longer exists.

- US-2.AC1: Given an index with a tickets folder beside it and no F row, or with no tickets folder, when afk-loop picks the build step, then it runs `/direct <spec> AFK` both times; and its script and usage text never name `/build`.

### US-3 /unblock resumes a blocked /direct run

As the owner, when an AFK /direct run stops on blocked parts, I want /unblock to settle each one with me and write the ruling where /direct reads it, so that the next run can act on it.

- US-3.AC1: Given the /unblock instructions, when they describe what stopped, then they name an AFK `/direct` run and `blocked:` part rows in the index, and they never name `/build` or a ticket file.
- US-3.AC2: Given the /unblock instructions, when a blocked part is settled, then they tell it to log the ruling with `wf ruling` in the index's Rulings and set the part back to todo with `wf set`, and to hand off with the afk-loop restart command or, to watch one run, `/clear`, then `/direct <spec path>`.
- US-3.AC3: Given the /direct instructions and its helper prompt, when a part or fix line that has lines under its id in the index's Rulings is built (solo, on a resume, or by a helper), then they tell the lead to read every Rulings line whose id is that part's before building it and to follow them when it builds the part itself or put them in that helper's prompt; the helper prompt has a place for those lines and says they bind the helper; and a line among them saying an existing test may change is the part's permission to change that one test as the line says, and nothing more.
- US-3.AC4: Given a build index committed in the worktree under check, whose Rulings gained a line saying a test file may change in a commit made after that test's red commit, when the red/green check runs with that index and a later commit changed that test file, then it prints the `OK   frozen` line naming that ruling and no `FAIL frozen` line for that file, because it reads the index as it stood when the check started, not as it stood at the red commit.

### US-4 /direct's hand-off lists what was decided without the owner

As the owner, I want /direct's last message to list every Fable ruling and every escalation, so that I can reverse a decision before the final review and the PR.

- US-4.AC1: Given the /direct instructions, when it hands off, then they tell it to list, one line each, every line in the index's Rulings whose id is followed by `(fable)` (for example `Q2 (fable): ...` or `final-review (fable): ...`), then every escalation still waiting on the owner with Fable's pick and its risk, writing `Fable rulings: none` or `Escalations: none` for an empty list; AFK: the same lists in the summary.

### US-5 The final review says fix lines

As the owner, I want the review's fix section and its checker to say "Fix lines", so that the review uses the same word as the index and /direct.

- US-5.AC1: Given the review template, when the final review writes `review.md`, then its fix section is headed `## Fix lines` and its placeholder says fix line, not ticket; and the Check warnings placeholder says `(fixed in F<nn>)`, not a ticket id.
- US-5.AC2: Given a `review.md` with `Verdict: PASS` and a `## Fix lines` section holding `F01 a: fixes US-1.AC2`, when `wf check-review` runs, then it exits 1 with a line saying Fix lines is not none and a `Fix:`; and given `Verdict: FAIL` with `## Fix lines` and `## OPEN` both `none`, it exits 1 with a line saying Fix lines and OPEN are both none; and given `Verdict: PASS` with an old `## Fix tickets` section holding `F01 a: fixes US-1.AC2` and no `## Fix lines` section, it prints nothing about fix lines (the old heading is ignored).

### US-6 The docs and shared references describe one lane

As the owner, I want every surviving doc, skill and reference to describe /direct as the only build lane, so that nothing sends me or an agent to /build or /slice.

- US-6.AC1: Given the workflow steps in CLAUDE.md, when they are read, then there is no fallback step naming `/slice` or `/build`, the steps are numbered 1 to 4 with no gap, step 3 no longer says "the fallback below", and the final-review step says failures become fix lines that `/direct <spec>` builds.
- US-6.AC2: Given the README, when it is read, then its workflow table has no `/slice` or `/build` row, its final-review row says fix lines then `/direct`, and its afk-loop sentence says the loop runs /direct and that /unblock asks one blocked part at a time and writes the ruling into the index.
- US-6.AC3: Given every file outside the work folders and the decisions log, when it is searched for `/build` or `/slice` not followed by `/` or a letter (so the build skill's folder path and words like `/builder` do not count) and for `skills/slice`, then nothing is found (plain words like build or slice do not count); and the open-work list has no entry waiting on GitHub issue 17.
- US-6.AC4: Given the AFK reference and the decision prompt, when they are read, then they say part where they said ticket, and /direct no longer tells the reader to read "ticket" as "part".
- US-6.AC5: Given an index with no "Test command:" line, when review-lanes runs on it, then it exits 2 and its Fix: names /direct's index template by its path inside the direct skill, and the line does not hold the word `slice`.

## Decisions

- Testing seams: `wf` exit codes and printed lines; afk-loop's chosen command; each skill's, reference's and doc's text, checked by tests that read it or by searching the repo.
- What goes: /build, /slice (with its templates and references), the implementer and per-ticket reviewer prompts, the serial-mode reference, the model-required hook, the `wf` commands `check-plan`, `waves`, `chains`, `lane`, `wf gate --build` and `--slice`, and every read of ticket files in `wf`, each with its tests. A tickets folder changes nothing in `wf` or afk-loop.
- `wf gate --direct` takes over `--build`'s `.worktreeinclude` check, because /direct helpers build in worktrees; `--build`'s settings allow-rule check goes.
- `wf check-review` reads only `## Fix lines`; an old `## Fix tickets` heading is ignored (every review.md with it is on a merged feature).
- What stays: every script and reference in the build skill's folder that a surviving skill points at, in the same place; the internal function that parses the index table keeps its name.
- The per-ticket review, serial mode and /slice's pre-build test checks have no /direct copy: /final-review's AC grading and scope check catch the same problems after the build (because a second review lane is the cost /direct removes).
- No hook forces a model on /direct's subagent calls: a call with no model runs on the session's model (because a miss costs little).
- The frontend-only suite command /build ran goes with it; an index's `Test command` is the full suite.
- No test guards against /build or /slice mentions coming back (owner's choice).
- The decisions log is history and keeps its mentions.
- Checks that only prove something is gone (a deleted file, a removed `wf` command or `gate` mode, a word no longer in a doc) were the red/green proof for US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4 and the "never names" halves of US-3.AC1, US-5.AC1, US-6.AC1, US-6.AC2 and US-6.AC4; they were removed once green, because a deleted thing does not come back by accident. The doc checks that stay name only what another tool or reader depends on (`wf ruling`, `wf set`, `<RULINGS>`, `(fable)`, `## Fix lines`), not prose.

## Out of Scope

- Deleting existing tickets folders under the work folders.
- Moving the shared scripts out of the build skill's folder.
- A test that fails when a surviving file mentions /build or /slice.
- A model-required hook on /direct.
- Rewording the red/green check's Fix texts that still say ticket, ticket reviewer or implementer (its ticket-file mode stays).
- install.sh pruning skill links that another tool (skillshare) made: those reach this repo through that tool's own folder, and `skillshare sync` prunes them.

## Manual check

1. Run the full suite; every suite passes.
2. Run whatever installed the skills (the installer, or `skillshare sync` when skillshare manages `~/.claude/skills`), then list the installed skills: no `build` or `slice` skill, and no dangling `slice` link.
3. Search the repo, except the work folders and the decisions log, for `/build` or `/slice` not followed by `/` or a letter, and for `skills/slice`: nothing is found.
