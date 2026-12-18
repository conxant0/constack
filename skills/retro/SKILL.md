---
name: retro
description: Conduct a retrospective on a coding session or finished feature to improve the agent environment, rules, and workflow.
---

The user has asked for a **retrospective**. Suggest concrete improvements to the coding agent's **environment** (rules, hooks, linters, skills, navigation, tooling) to improve future runs.

## Steps

1. **Gather evidence.** Run `${CLAUDE_SKILL_DIR}/scripts/retro-log <worktree path>` (or `--log-dir <path>` for non-Claude harnesses) to inspect repeated tool errors and repeated user messages. Also check recent PR review comments or `review.md` if reviewing a finished feature: any real bug that reached a human reviewer is a candidate for improving `/spec`, `/final-review`, or automated checks.
2. **Read primary sources.** Inspect the relevant session logs, diffs, and project steering files (`CLAUDE.md`, `.claude/rules/`, skills). If `writing-for-agents` is installed and you propose doc/skill edits, follow its conciseness and pruning principles.
3. **Identify high-leverage improvements** across:
   - **Automated checks (prefer over prose):** If the agent made a mechanical mistake (syntax, banned API, import shape, missing registration), prefer a deterministic linter, pre-commit hook, or CI check over adding another prose rule. Check existing lint/test scripts first so unwired checks get fixed rather than reinvented.
   - **Navigation & info access:** Add concise navigation pointers where the agent spent many turns searching, or expose missing read-only logs/outputs.
   - **Rules & review gates (`CLAUDE.md`, `.claude/rules/`, `/final-review`):** Reserve prose rules for genuine judgment calls that no linter can enforce, and prune stale or no-op instructions that no longer change agent behaviour.
   - **Tool economy:** Flag expensive or noisy tool calls and custom scripts that waste context or turns.
4. **Present candidates** ordered by severity/impact, with concrete evidence from the session and the smallest proposed change for each.
