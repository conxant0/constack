---
name: encode-comments
description: Delete the comments a branch added, and suggest a check only where one is clearly worth it. /direct runs its steps 1 and 2 on its own diff; run it by hand on given paths for a one-off cleanup, or on a diff built without /direct.
disable-model-invocation: true
argument-hint: "<base ref, e.g. origin/main | paths...> [AFK]"
---

# /encode-comments

Code should say what it does without prose. Delete comments; write a check only when it is cheap and catches something real.

**Scope** comes from `$ARGUMENTS`, minus a final `AFK`:
- **Diff mode:** one word that is a git ref (default: what `~/.claude/skills/direct/scripts/wf base` prints). Scope is the comments the diff against it adds, working tree included.
- **Path mode:** files or directories in the worktree. Scope is every comment in them.

A final `AFK` means `scripts/afk-loop` runs this headless: ask nothing, leave the tree committed, and make the report the whole reply.

## Steps

1. **Delete.** Remove every comment in scope except: a license header, a shebang, a lint or type suppression whose rule is style-only or wrong here, a doc comment on a public API, and a note on a quirk of something outside our code (a vendor, platform or protocol) with a link when there is one. A comment that explains our own surprising code goes too; name the symbol as a follow-up to rename or reshape. Commit `chore(comments): strip comments`.
2. **Rules.** A deleted comment that states a rule a caller would notice breaking (a guarantee, an ordering, a limit) gets one of two outcomes:
   - **Check:** only when the test or lint rule is a few lines in a file the test command already runs, and it fails when the rule breaks. Commit `test(comment): <rule>`.
   - **Suggestion:** otherwise, one line in the report: `file:line: <rule> -> <the check you would write>`.
   Never write a check for a removal or for wording. Most comments need neither.
3. **Suite.** If step 2 wrote a check, or step 1 changed anything but comment lines, run the project's test command once (through `~/.claude/skills/direct/scripts/suite <index>` in the background when a `docs/work/*/index.md` names this branch on its `Branch:` line). Otherwise skip it and say so.
4. **Report:** deletions, kept comments with the reason, checks written, suggestions, follow-ups. End with the next step: with a spec, `/clear`, then `/final-review <spec path>`; with no spec and a review trigger (`CLAUDE.md`, Workflow), `/clear`, then `/final-review`; otherwise `/pr`. Path mode: push and open a PR to the base, then run `/final-review` if the diff hits a review trigger.
