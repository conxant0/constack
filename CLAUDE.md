@RTK.md
@HERDR.md

## Workflow

1. Worktree first: `git worktree add ../<feature> -b feature/<feature> <base>` (`<base>` is what `~/.claude/skills/direct/scripts/wf base` prints), then `cd ../<feature> && claude` on every start and resume. Every stage runs there.
2. Plan: /grill-me, then /spec in the same session. A small task (at most 3 ACs, no new route, table, migration, tool input, paid or auth path) skips the grill: `/direct "<one-line task>"` writes the spec, asks me once, builds it as /direct does in the same session, and I skip to step 4. The spec (`docs/work/<feature>/spec.md`) holds numbered user stories with `US-n.ACm` acceptance criteria and an Out of Scope list: it is the definition of done. Any later scope change updates the spec in the same commit.
3. `/clear`, then `/direct <spec>` builds it with no ticket files, at any size: the index holds the Open questions (each answered by a Fable subagent, `~/.claude/skills/direct/references/decide.md`, before any code) and the parts. At most 6 ACs it builds in that one session; more, it orchestrates: helpers build the parts at the same time in their own worktrees, it merges with merge commits and writes no AC code, then one quality review over the whole change. After the grill I am out of the loop: /direct and /final-review send every question to the Fable subagent, and only a choice that weakens a test stops the run for me.
4. `/clear`, then `/encode-comments <Base>` (strips added comments; each rule a comment states becomes a test or lint rule), then `/clear`, then `/final-review <spec>`: AC coverage, full suite, Out of Scope, and a security pass against the spec's `Base:`. Failures become fix lines that `/direct <spec>` builds. Then `/pr` opens the draft PR without a preview (`/babysit` runs it on PASS), and I test manually against the spec's Manual check and review the PR on GitHub. The final review's security pass is the PR's security review: never list `/security-review` as pending, owed or "not run" on a branch that passed /final-review, and never offer to run it again. Write it as "Security review: done in the final review".

## Code rules

- No implicit state machines: when two or more booleans or nullable fields combine to mean a mode (`isLoading`, `error`, `data`), replace them with one explicit status (enum or discriminated union) changed in one named place.
- Enforce with a check: a rule we want held is a test or a lint rule that fails when it breaks. A test must fail for something a user or caller would notice (what the code returns, prints, saves or refuses). Write no test for a removed thing staying removed, for the wording of a prompt, skill or doc, or for a constant equal to its own value. A code comment or an agent prompt line holding a rule is a gap to close with a check. Every check prints a `Fix:` saying how to repair what it flags, and the run that hits it routes the failure to the agent that owns it (at most 2 tries) before it reaches me. A check's own test asserts the `Fix:` text. The `Fix:` text belongs to checks and lint rules: an assertion in a product test carries no `Fix:` message, because the test's name says what broke.

## Writing for me

- I cannot ask what you meant. In specs, reviews, PRs and replies: one name for each thing, explain or drop any internal term or raw tool line, and say first what I should do.
- In any file that gets committed (specs, reviews, docs, code, commit messages, PR descriptions), write a repo-relative path or `$HOME`, never a home folder path. The global pre-commit hook refuses one.
