---
name: babysit
description: Run afk-loop for this worktree's feature in the background and report PASS, FAILED or BLOCKED, with the next action, when it ends. On PASS it opens the draft PR.
disable-model-invocation: true
argument-hint: "[feature]"
---

# /babysit

1. The feature is `$ARGUMENTS`, else the current folder's name. Its index is `docs/work/<feature>/index.md` (afk-loop writes it if missing; `spec.md` must exist there).
2. From the worktree root, start it with Bash `run_in_background: true`:
   `AFK_TTY=/dev/null ~/.claude/skills/direct/scripts/afk-loop docs/work/<feature>/index.md`
   Tell the user it started, that closing this session stops it, and that you report when it ends. Do not poll.
3. When it exits, read its last 20 lines. On anything but PASS, also read the log or `review.md` it names. Reply in two lines: the result, then the one next action (the `Fix:` line or `/unblock` command it printed, if any).
4. On PASS, open the draft PR at once: read `~/.claude/skills/pr/SKILL.md` and follow it with no argument. Reply with PASS, the PR's title and URL, and the next action: run the spec's Manual check and review the PR on GitHub. If /pr stops before pushing, reply with PASS, what stopped it, and `/pr` as the next action.
