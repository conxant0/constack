---
name: unblock
description: Resolve the blocked parts an AFK /direct run left in index.md, one at a time with the user, then print the command that restarts afk-loop. Pasted from afk-loop's blocked alert.
disable-model-invocation: true
argument-hint: "<path to index.md>"
---

# /unblock

An AFK `/direct` run stopped on `blocked:` part rows in the index `$ARGUMENTS`. You turn each one into a ruling the next run can act on: /direct reads the index's Rulings. You never write product code; the next `/direct` run does.

`wf` is `~/.claude/skills/direct/scripts/wf`.

## Steps

1. **Read the blockers.** One Bash call: `git branch --show-current; git status --short; wf frontier <index>; grep -nE '\((afk|fable)\)' <index> | tail -20`. Not on the index's `Branch:` or tree dirty: say so and stop. No `blocked` row: say so, print the restart command (step 6) and stop.
2. **One part at a time**, in table order. For each, find its `(afk)` and `(fable)` ruling lines (they name the evidence, the worktree and any commits already made).
3. **Check the facts before asking.** The AFK lead's question and pick are a draft, not a finding. Open every file:line it cites and the code on both sides, and run the cheap check that would prove it wrong. Label each claim measured or inferred. If the facts contradict the blocker, say so: the question may change.
4. **Ask.** AskUserQuestion, standalone (the user may see only the dialog): what is blocked, what each side does today (measured), and 2-3 options, your recommendation first with "(Recommended)". The AFK pick (Fable's decision) is one option, not the default. Prefer the option that changes no existing product behaviour and no existing test written on purpose, unless the spec says otherwise.
5. **Apply the answer**, then commit it all as one commit:
   - The spec, if the answer changes an AC or Out of Scope (a scope change updates the spec in the same commit).
   - The part's line under `## Parts`, if the answer adds files the part now touches.
   - Partial work: if the `(afk)` line names a worktree with commits, check it still exists (`git worktree list`) and add `earlier commits: <worktree> <range>; cherry-pick or redo` to the ruling.
   - Log the ruling with `wf ruling` in the index's Rulings and set the part back to todo with `wf set`: `wf set <index> <id> todo`, then `wf ruling <index> "<id> (<user>): <ruling, why, what the part now does>; pick: <the AFK pick>; chose: <their answer, or "pick">"`. For each existing test the part may now change, log `wf ruling <index> "<id> (<user>): <test file> may change: <what>"` too, so the review does not read it as a weakened test. Then `git commit -q --amend --no-edit -- <spec> <index>` to fold the doc edits into that ruling commit.
   - `blocked: review`, `blocked: conflict` and `blocked: post-merge suite` get the same treatment: the ruling says what the next helper must do differently.
6. **Finish.** List each part: ruling, commit sha. Then hand off with the afk-loop restart command, for the user to run in a plain terminal (not in this session), with absolute paths and a trailing space after each path:
   `cd <repo root> && ~/.claude/skills/direct/scripts/afk-loop <abs index path> `
   Or, to watch one run instead: `/clear`, then `/direct <spec path> ` (the absolute path of the index's `Spec:`).
