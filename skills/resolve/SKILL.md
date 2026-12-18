---
name: resolve
description: Work through a reviewer's PR comments: verify claims against the code, fix clear issues, post replies, resolve fixed threads, and stop for user approval before declining any reviewer ask.
argument-hint: "[pr number]"
---

# /resolve

Work through open PR review feedback with minimal chatter. `PR` below is `${CLAUDE_SKILL_DIR}/scripts/pr` (a `gh api`-only GraphQL helper).

## Core invariants

1. **Never decline a reviewer's ask without user approval.** You may answer pure questions ("why is this here?") directly, and fix clear requests directly, but any decision *not* to make a requested change stops for the user before posting.
2. **Verify factual claims first.** Before acting on a claim about code or test behaviour, inspect the code or run the check yourself.
3. **Never weaken tests or expand scope silently.** Follow `${CLAUDE_SKILL_DIR}/../direct/references/decide.md` for escalations.
4. **Reply once per item, resolve only fully-fixed threads.** Never resolve a thread that still has an unanswered or declined item.

## Steps

1. **Setup.** Confirm you are on the PR's feature branch (not `main` or `wf base`) and `git status --short` is clean. Find the PR number with `N=$(PR find $ARGUMENTS)`. If an `afk-loop` is already running for this feature's index, stop and wait for it to finish.
2. **Fetch & classify.** Run `PR fetch $N` to get open review threads, recent review bodies, and follow-up comments. Skip comments already addressed in later replies or that ask for nothing. Group each actionable item:
   - **Small fix** (clear directive, wording, naming, tightened test, straightforward bug): fix directly in a clean commit (`fix(review): <what>`), run the tests covering the touched code, and prepare a concise reply with the commit SHA.
   - **Big / behaviour change** (needs a spec/AC update or multi-file work): update `docs/work/<feature>/spec.md` (and `index.md` if present) and either build it with tests + `/final-review` or hand off to `afk-loop` when an index exists.
   - **Question (no change requested):** prepare a concise factual answer.
   - **Follow-up** (only when the reviewer explicitly says it can wait): append it to `docs/work/<feature>/follow-up.md` and note it in the reply.
   - **Owner task** (manual/browser test, prod action, rebase/merge): leave untouched and list it in your final report.
   - **Needs decline or escalation** (reviewer claim is refuted by code/tests, or ask weakens a test / conflicts with core scope): stop and present the evidence to the user before posting a decline.
3. **Post replies.** Push your commits (`git push origin HEAD`), then post replies using `PR reply` / `PR resolve` / `PR comment` (or batch idempotently with `PR post $N <actions.json>`, which refuses to post any `declined` item unless `"decided_by": "you"`).
4. **Report.** Summarize: fixed items (with SHAs & reply URLs), answered items, any owner tasks, and any proposed declines/escalations waiting for user approval.
