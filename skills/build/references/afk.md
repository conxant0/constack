# AFK mode

Run headless by `scripts/afk-loop`; no one is there to answer, and a fresh session resumes from the index.

- **Questions go to Fable** (`decide.md`), as in a run with the user present. AskUserQuestion is blocked.
- **An escalation blocks its part.** Write `wf set <index> <id> "blocked: ask-user: <question>; pick: <Fable's decision>"` and `wf ruling <index> "<id> (afk): <question>, the file:line evidence, and the worktree and commit range of any work already done"` (the user resolves it with `/unblock`, which reads this line), drop that part (and every part blocked by it), and keep going with the others.
- **Rulings are tagged** `(fable)` for Fable's decisions and `(afk)` for yours: afk-loop's PASS alert counts both.
- **A `blocked: conflict` or `blocked: post-merge suite` part** goes to Fable (`decide.md`) once: log its decision with `wf ruling <index> "<id> (fable): <what the next helper does differently>"`, then `wf set <index> <id> todo`. A second block on the same part stays blocked for the user.
- **Context budget.** After 3 merges this session, dispatch nothing new; finish and merge the parts already in flight, then hand off.
- **The hand-off** prints the summary only, no `/clear` instructions.
