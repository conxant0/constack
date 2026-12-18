# AFK mode

Run headless by `scripts/afk-loop`; no user is present to answer questions, and a fresh session resumes from `index.md`.

- **Always maintain `index.md`** so `afk-loop` can track progress across sessions via `wf frontier`.
- **Escalations block their part.** When a decision hits `decide.md`'s Escalate list, run `wf set <index> <id> "blocked: <question>; rec: <recommendation>"` and `wf ruling <index> "<id> (afk): <question, file:line evidence, and any partial commits/worktree>"`, skip that part (and parts blocked by it), and continue with unblocked work.
- **Hand-off:** print a concise summary only (no `/clear` instructions).
