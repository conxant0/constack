---
name: encode-comments
description: Delete prose comments a branch added (or in given paths), keeping only essential exceptions, and suggest or write a small check when a deleted comment stated a real invariant.
argument-hint: "[<base ref, e.g. origin/main | paths...>]"
---

# /encode-comments

Code should explain itself without prose comments. Delete narrating comments; write a check only when a deleted comment states a real rule and the check is cheap.

**Scope** comes from `$ARGUMENTS`:
- **Diff mode (default):** a git ref (defaults to `~/.claude/skills/direct/scripts/wf base`). Scope is comments added in the diff against it, working tree included.
- **Path mode:** files or directories in the worktree. Scope is all comments in them.

## Steps

1. **Delete.** Remove every comment in scope except: license headers, shebangs, necessary lint/type suppressions, public API doc comments, and notes on external quirks (vendor/platform/protocol) with a link when available. Comments explaining surprising internal code go too—note the symbol as a follow-up to rename or simplify. Commit `chore(comments): strip comments`.
2. **Rules.** If a deleted comment stated an invariant a caller would notice breaking (a guarantee, ordering, or limit):
   - Write a small test or lint check when it takes a few lines in an existing test file and fails when the rule breaks. Commit `test(comment): <rule>`.
   - Otherwise note it in the report as `file:line: <rule> -> <suggested check>`.
   Skip checks for removals or prompt/doc wording. Most comments need neither.
3. **Suite.** If step 2 wrote a check or step 1 touched non-comment code, run the project's test command once (via `~/.claude/skills/direct/scripts/suite --cmd "<test command>"` or `suite <index>`). Otherwise skip and say so.
4. **Report:** deletions, kept comments with reasons, checks written, suggestions, and follow-ups, plus the next step (`/final-review` if specced or hitting a review trigger, else `/pr`).
