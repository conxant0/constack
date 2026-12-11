# AFK mode

Run headless by `scripts/afk-loop`; no one is there to answer, and a fresh session resumes from the index.

- **Questions go to Fable** (`decide.md`), as in a run with the user present. AskUserQuestion is blocked.
- **An escalation blocks its part.** Write `wf set <index> <id> "blocked: ask-user: <question>; pick: <Fable's decision>"` and `wf ruling <index> "<id> (afk): <question>, the file:line evidence, and the worktree and commit range of any work already done"` (the user resolves it with `/unblock`, which reads this line), drop that part (and every part blocked by it), and keep going with the others.
- **Rulings are tagged** `(fable)` for Fable's decisions and `(afk)` for yours: afk-loop's PASS alert counts both.
- **Context budget.** When the context is heavy, finish the AC in progress and hand off: the next session resumes from `wf red`.
- **The hand-off** prints the summary only, no `/clear` instructions.
