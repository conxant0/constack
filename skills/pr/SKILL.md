---
name: pr
description: Write a clear, human-first PR title and body from the spec, review.md, or diff, then push and open a draft PR (or update the branch's existing PR). Use when the user types /pr or the workflow reaches /pr.
argument-hint: "[base branch, defaults to spec Base: or wf base]"
---

# /pr

Open a clean, scannable draft PR right away so the user can review it on GitHub. Scale the body to the change—short and direct for small diffs, structured with a single `<details>` fold for larger features.

## Hard rules

1. **Open without waiting for a preview.** Once checks pass, push and open (or edit) the draft PR directly.
2. **Always a draft. No reviewers, no labels.**
3. **Base branch:** `$ARGUMENTS`, else `Base:` from `spec.md`/`index.md`, else `~/.claude/skills/direct/scripts/wf base` (drop `origin/` for `gh`).
4. **Voice & rules:** Follow the repo's `CLAUDE.md` copy rules and `~/.claude/checks/pr.md` if present. Write in first person ("I"), never claim the user personally approved something an agent/review decided, use no em dashes, and include no `Co-Authored-By` or AI attribution.

## Steps

1. **Preflight.** Confirm the current branch is not `main` or the base and `git status --short` is clean; stop on either. Check `gh pr view --json number,url,body` to see whether to create or edit. Run any pre-push check named in `~/.claude/checks/pr.md`.
2. **Inspect the diff.** Read `spec.md` and `review.md` if present, plus `git log --oneline <base>..HEAD` and `git diff <base>...HEAD --stat` (and the diff itself). Describe what the diff actually does now, not an outdated plan. If changed source exceeds ~800 lines, still open one PR and suggest a split in your final reply.
3. **Draft the title and body.**
   - **Title:** `type(scope): imperative summary` (`feat|fix|docs|test|chore`).
   - **Above the fold (always concise):**
     - `## What this does` — 2–3 plain sentences stating the problem/cost before and what changes now.
     - `## How it works` — brief walkthrough (plain steps or small diagram when it adds clarity; skip on trivial diffs).
     - **No section that asks the reader for anything.** A reviewer reads the PR, not the author. A fact the reviewer must know (a side effect on another feature, a check that was not run, a security or billing trade-off nobody accepted) goes under Details as a plain statement, never as a question: a check that was not run under Verification, a side effect under Other features affected, a trade-off under Security review. A decision that is the author's to make goes in your final reply (step 5), not in the PR.
   - **Details** (directly below on tiny Docs/Bug-fix diffs, or inside one `<details><summary>Details</summary>` fold on larger PRs):
     - **Verification / Evidence:** before vs after (test/command + output, or screenshots for UI changes, attached with `--attach <file>` on `gh pr create`, `gh pr edit` or `gh pr comment` and referenced as `![alt](./file.png)`; never push images to a branch).
     - **Reversibility (Door):** state clearly whether a revert fully undoes this (`Two-way`) or not (`One-way` — always true for migrations, billing/charges, user notifications, or writes to external services).
     - **Security review:**
       - If `docs/work/<feature>/review.md` exists, check it with `~/.claude/skills/direct/scripts/wf check-review` and write `done (/final-review <Date>, <short range>): <findings or "none">` (or flag what changed after Range end).
       - Else use the `done (/final-review ...)` line from a diff-mode `/final-review` PASS in this session, or `not run (docs only)` / `not run (off review triggers)` per `CLAUDE.md`, else `pending`.
     - **Other features affected:** for non-trivial changes touching shared code, check callers outside this PR's own scope and note any side effects or unchanged callers (skip on Docs or isolated single-file fixes).
     - **Manual check / Out of scope:** include from `spec.md` when present.
4. **Polish & verify.** Tighten prose using `humanizer` principles (no AI filler, no em dashes), verify every claim and file/symbol reference against the diff, and apply any extra checks from `~/.claude/checks/pr.md`.
5. **Ship & report.** `git push -u origin HEAD`, then `gh pr create --draft --base <base> --title ... --body-file <tmp>` (or `gh pr edit <n> ...`), plus one `--attach <file>` per screenshot the body references (files kept outside the repo). Report the title, PR URL, any split suggestion, any decision that is the user's to make before merge (with your recommendation and what "no" means), and (only if security review is `pending` or stale) note that `/final-review` is needed.
