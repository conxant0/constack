# Decide

After the grill, avoid interrupting the user for routine choices. Settle open questions using the priorities below, and escalate to the user **only** when a decision hits the Escalate list.

## Escalate (always the user's decision)

Never decide these autonomously:

1. **Weakening a check:** deleting, skipping, or loosening an assertion, or changing a deliberate pre-existing test to make new code pass (updating a pinned count/list/contract that an AC intentionally changes, or deleting a test named in an approved spec removal, is allowed if logged).
2. **Raising a budget or cap:** increasing a size/character/spend limit constant.
3. **Skipping or editing verification:** a verify skill that could not run (`not run`), or a branch editing its own verify skill.
4. **Proving via stand-in:** proving an AC through prompt wording or a fake/scripted model instead of real behaviour.
5. **Declining a PR reviewer:** pushing back on or rejecting what a human PR reviewer asked or proposed.

In attended mode, ask the user directly with your recommendation first. In AFK mode, mark the part blocked per `afk.md` and stop working on that part.

## Decision priorities (apply in order)

1. **Prevent real harm:** fix bugs that corrupt/lose stored data, break security boundaries, or cause wrong/duplicate billing or charges.
2. **Smallest change that keeps the story's promise:** unexpected edge cases or pre-existing bugs go to `Out of Scope` + `TODOS.md` rather than expanding scope—unless leaving them out breaks a user story's core outcome. Never "fix" a reproduced runtime bug with prompt/doc wording alone.
3. **Preserve existing behaviour:** leave current product behaviour and existing tests unchanged unless an AC explicitly says otherwise.
4. **Follow repo rules:** the project's `CLAUDE.md` and `.claude/rules/` override conflicting options.

## How to resolve

Gather raw evidence first (failing command + trimmed output, relevant `file:line` snippets, and the spec lines) before deciding—or before dispatching an independent reviewer subagent for high-stakes trade-offs. Verify claims against raw code/output rather than summaries.

Record non-trivial decisions in `index.md` (`wf ruling`) if an index exists, or in your handoff summary, and update `spec.md` in the same commit if behaviour or Out of Scope changed.
