---
name: direct
description: Build an approved spec in this session with no ticket files, proving each AC with the cheapest evidence that would fail if it were false (a test, or a run of the real app), strip the comments it added, then hand to /final-review. `/direct "<one-line task>"` first writes a spec of at most 3 ACs and asks once.
disable-model-invocation: true
argument-hint: "<path to spec.md> [AFK] | \"<one-line task>\" [feature-slug]"
---

# /direct

Spec (or a one-line task, step 1), index, build, comments, `/final-review`. `WF` below is `${CLAUDE_SKILL_DIR}/scripts/wf`. A second word `AFK` (from `afk-loop`): read `${CLAUDE_SKILL_DIR}/references/afk.md`.

## Hard rules

1. **Every AC gets one proof commit, subject `test(US-n.ACm): <what it checks>` or `proof(US-n.ACm): <what ran>`.** `WF red <spec>` and `/final-review` find them by subject.
2. **The cheapest proof that would fail if the AC were false.**
   - **Run proof** when the AC is observable (a screen, a reply or error a client gets, a file, a status code) and the repo has a verify skill (`WF verify-skill` prints a path): after the code, follow that skill for the AC, or run a probe against the real code. Commit it with `git commit --allow-empty` (or with the code), subject `proof(US-n.ACm): <what ran>`, and a body holding a line `$ <command>`, the output that shows the AC holds, and one line `Would fail if: <what the output shows when the AC is false>`.
   - **Test** otherwise: no verify skill, an AC the skill cannot reach (a paid call, a real sign-in, an injected fault), an AC no app run shows (an ordering, a limit, a money rule), or a test that is a few lines using helpers the tests already have. Run it once before the code and see it fail for the missing behaviour. Commit it as `test(US-n.ACm): <what it checks>`. An AC that differs from an existing test only in its data adds a row to that test.
   - Never prove an AC through a stand-in (the rule text in a prompt, a fake model) instead of what its Then states.
3. **Never edit, skip or weaken a test that existed before this session.** The one exception is an existing test that pins a count, set, list or contract an AC changes: change only that, say so in the commit body, and log it with `WF ruling <index> "<part> (direct): <test file path> may change: <what>"`. A test the approved spec's removal lines name is deleted: log it with `WF ruling`.
4. **Least code that makes the AC true.** Nothing the spec does not ask for; Out of Scope lines bind.
5. **Keep command output short.** Pipe test runs through `2>&1 | tail -40` (pytest with `-q`), read by line range or grep.
6. **Full runs wait for their turn.** Every run of the whole `Test command` goes through `${CLAUDE_SKILL_DIR}/scripts/suite <index>`, with `run_in_background` and `timeout: 7200000`: it waits while another full run of this repo is going. When it prints `ERROR suite: waited 60 minutes`, stop and tell the user which run it waited for (the folder and start time on that line); no agent kills another session's run.

## Steps

1. **Gate.** Run the entry check; show any refusal and stop:
   ```
   WF entry "$(cat <<'ARG'
   $ARGUMENTS
   ARG
   )"
   ```
   `spec`: the first word of `$ARGUMENTS` is the spec: `WF gate <spec> --direct`; show any line it prints and stop. `task`: write a small spec, ask once, then go on with step 2. `/spec` is `${CLAUDE_SKILL_DIR}/../spec/SKILL.md`; its hard rules 3, 4 and 5 bind (testable ACs, no file paths or names, `draft` until an explicit yes).
   - **Branch.** Run `${CLAUDE_SKILL_DIR}/scripts/check-refs`; if it prints anything, show it and stop: the `/spec` items cited here have moved. Then run `git branch --show-current` and `git rev-parse --abbrev-ref @{upstream}`. On the base (`WF base`), `main` or another base branch: stop and print `git worktree add ../worktrees/<repo>/<feature> -b feature/<feature> $(WF base)` then `cd ../worktrees/<repo>/<feature> && claude`, and tell the user to run `/direct "<task>"` again there. No upstream: ask which base branch this work merges into, recommending what `WF base` prints.
   - **Fit.** The task is the quoted part of `$ARGUMENTS`; `<feature>` is the word after it if given, else a short kebab-case slug. Open the code the task touches and every caller. If the task needs more than 3 ACs, more than 3 questions to pin down, a new route, table, migration, tool input, or a paid or auth path: stop before writing anything, say `/grill-me`, and name which one it hit.
   - **Write** `docs/work/<feature>/spec.md` from `${CLAUDE_SKILL_DIR}/../spec/assets/spec-template.md`: one story, 1-3 ACs in Given/When/Then, a 1-2 sentence Problem, Decisions holding only the testing seam and any settled choice, Out of Scope naming the nearest thing a builder might add unasked, and a Manual check of 1-3 steps. A choice the one line does not settle and a user can observe (wording, a default, an error, an empty case) is a question in the approval message. Then run the checks as `/spec` step 3 says: `WF check-spec`, each executable `~/.claude/checks/spec-*` with the `spec checks:` line, and its exit 1 / exit 2 handling.
   - **One approval.** One message: the spec's path, its ACs and Out of Scope lines verbatim, then the questions numbered, each with a recommended answer and a one-line reason. A requested change edits the spec and asks again; one that breaks Fit means stop and say `/grill-me`. Nothing is built before a yes.
   - **Approve.** On an explicit yes: set `Status: approved`, re-run the checks, `git add docs/work/<feature>/spec.md && git commit -m "docs(spec): <feature>"`, run `WF gate docs/work/<feature>/spec.md --task` (show any line and stop), then step 2.
2. **Index.** First `WF set` any row left `doing` back to `todo`.
   - **Fix round:** an `index.md` beside the spec with a todo row whose id starts with F (fix lines from `/final-review` or `/resolve`). Skip the Open questions and leave done parts alone. Build each todo line in index order: `WF set <index> <id> doing`, steps 3 and 4 for its ACs (a `none (<kind>)` line gets no proof commit, and the existing tests stay green), run the tests the line's commits reach, then `WF done <index> <id> $(git rev-parse HEAD)`. Then steps 5 to 7 (skip the full `suite` run in step 5: targeted tests already ran per fix line, and `/final-review` runs the full suite before PASS).
   - **Resume:** an `index.md` beside the spec otherwise. Run `WF red <spec>`: the ACs it prints are the ones left. Continue from the first, in the first part not `done`: `WF set <index> <part> doing`, steps 3 and 4 for its ACs still left, then `WF done <index> <part> $(git rev-parse HEAD)`, and so on for each later part. Then steps 5 to 7.
   - **New:** write the index from `${CLAUDE_SKILL_DIR}/assets/index-template.md`: `Spec`, `Branch` and `Base` from the spec, the test command from the project's CLAUDE.md. One part per 13 ACs in spec order, each blocked by the one before. Lines under the spec's `## Changes without a test` go on one part marked `none (removal)` and one marked `none (wording)`, before any AC part that changes a test they trim. Under `## Open questions`, every choice the spec leaves open or contradicts, or `none` (a spec from a one-line task writes `none`). Send them all in one call to the decision agent (`${CLAUDE_SKILL_DIR}/references/decide.md`, Dispatch; only its Escalate list reaches the user) and write each DECISION on its line as `Answer: <decision> (fable)`; an answer that changes behaviour updates the spec's ACs or Out of Scope in the same commit. Done when `WF questions <index>` and `WF parts <index>` print nothing. Commit `docs(direct): <feature> index`. Build the parts in order, each `WF set <index> <part> doing`, steps 3 and 4, then `WF done <index> <part> $(git rev-parse HEAD)`. Then steps 5 to 7.
3. **Read first.** Read every line in the index's Rulings for the part or fix line. Open the code each AC touches and grep every caller of anything you will change.
4. **Per AC, in spec order.** Write the code and its proof as Hard rule 2 says; at most 3 tries, then stop and tell the user what you tried. A `none (removal)` or `none (wording)` part is one commit `chore(removal): <what>` or `docs(wording): <what>`, with no proof commit.
5. **Suite.** Run `${CLAUDE_SKILL_DIR}/scripts/state-machine <Base>` from the repo root: fix each line it prints that is a real implicit state machine (one explicit status), and leave a false alarm. On a first build or resume (not a fix round), run the index's `Test command` once through `${CLAUDE_SKILL_DIR}/scripts/suite <index>` (Hard rule 6). A failure that also fails at `Base` is not yours: name it. Then `WF red <spec>` prints nothing.
6. **Comments.** Follow `${CLAUDE_SKILL_DIR}/../encode-comments/SKILL.md` steps 1 and 2 in diff mode against `Base`. If they wrote a check or changed anything but comment lines, run the tests they reach.
7. **Hand off.** List, one line each, every line in the index's Rulings whose id is followed by `(fable)`, then every escalation still waiting on the owner with Fable's pick and its risk; write `Fable rulings: none` or `Escalations: none` for an empty list. Then tell the user: `/clear`, then `/final-review <spec path>`. AFK: the same lists in the summary, and a summary only.
