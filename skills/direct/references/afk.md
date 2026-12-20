# AFK mode

Run headless by `scripts/afk-loop`; no user is present to answer questions, and a fresh session resumes from `index.md`.

- **Always maintain `index.md`** so `afk-loop` can track progress across sessions via `wf frontier`. For a solo AFK build, create `docs/work/<feature>/index.md` from `assets/index-template.md` with a single `P1` row (`| P1 | <title> | none | todo |`) and a matching `- P1: <all AC IDs>; files: <paths>` line under `## Parts`, validate with `wf parts <index>`, commit it, and mark `P1` done via `wf done <index> P1 <sha>` once built so `wf frontier` returns `all done`.
- **Escalations block their part.** When a decision hits `decide.md`'s Escalate list, run `wf set <index> <id> "blocked: <question>; rec: <recommendation>"` and `wf ruling <index> "<id> (afk): <question, file:line evidence, and any partial commits/worktree>"`, skip that part (and parts blocked by it), and continue with unblocked work.
- **Hand-off:** print a concise summary only (no `/clear` instructions).
