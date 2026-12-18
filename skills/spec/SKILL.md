---
name: spec
description: Turn the grill conversation in this session into docs/work/<feature>/spec.md, the definition of done. Run right after the grill, in the same session.
argument-hint: "[feature-slug]"
---

# /spec

Synthesize the grill conversation into `docs/work/<feature>/spec.md`. Every later stage reads it in a fresh session.

## Core rules

1. **Synthesize, never invent.** Write from the conversation; mark any unsettled detail `OPEN: <question>` where it belongs. Do not start a second interview—collect all remaining questions into one round in step 5.
2. **Observable, testable ACs.** Every acceptance criterion (`US-n.ACm` in Given/When/Then) states what a user or caller observes, with measurable thresholds rather than vague words ("fast", "clean") or copies of current internals. Group input variants that share one rule into a single AC naming the distinct cases (including near look-alikes for "only X" rules). Never write ACs about tests, CI, or test helpers.
3. **Changes without a test.** Pure removals or doc/prompt wording tweaks that change no runtime behaviour go under `## Changes without a test` instead of ACs. Any rule that makes an agent choose between different user-visible outcomes stays an AC or goes to Out of Scope.
4. **No file paths or code symbols.** Keep the spec focused on behaviour and contracts so it does not go stale as code moves.
5. **Keep specs small.** Aim for at most ~15 ACs; if a feature grows past that, propose splitting it into separate specs/PRs by story.
6. **Approval gate.** `Status:` stays `draft` until the user explicitly approves with no `OPEN:` items left.

## Steps

1. **Check the branch.** Confirm the current branch is not `main` or the repo base (`~/.claude/skills/direct/scripts/wf base`). If it is, stop and tell the user to create a feature worktree first (`git worktree add ../worktrees/<repo>/<feature> -b feature/<feature> <base>`).
2. **Write** `docs/work/<feature>/spec.md` using `assets/spec-template.md` (`<feature>` from `$ARGUMENTS` or a kebab-case slug). Number stories `US-1`, `US-2`... and ACs `US-1.AC1`, `US-1.AC2`... (if an AC is later retired after commits exist, skip its number rather than renumbering). Ensure every observable Decision has at least one AC example, and every deferred item sits under Out of Scope.
3. **Validate.** Run `${CLAUDE_SKILL_DIR}/../direct/scripts/wf check-spec docs/work/<feature>/spec.md` and any executable `~/.claude/checks/spec-*` checks (printing which ran, or `spec checks: none`), fixing anything flagged.
4. **Fresh-eyes review.** Dispatch one independent subagent with `references/spec-review.md` (passing only the spec path, not the conversation) to catch ambiguities, missing contrast cases, and unnecessary scope or storage writes.
5. **One question round.** Present any `OPEN:` items, review questions, and proposed scope cuts together in one numbered message with a recommended answer for each. Never apply cuts unasked.
6. **Update & approve.** Apply the user's answers to stories, ACs, Decisions, and Out of Scope, then ask for approval. On explicit approval with no `OPEN:` left, set `Status: approved`, re-run `wf check-spec` and any `spec-*` checks, and commit `docs(spec): <feature>`.
7. **Hand off.** Tell the user the next step: `/clear`, then `/direct docs/work/<feature>/spec.md` (or `/babysit <feature>` / `afk-loop` to run unattended).
