@RTK.md
@HERDR.md

## Workflow

Every change starts at the lowest level it fits. Pick the level yourself from the request and the files it will touch, without asking me, and open the first reply with the level and the reason in one line ("Level 2: changes one check's output, off the risk list"); I overrule it in one word. Unsure between two levels: take the lower one and name what would move it up. Every level runs step 1.

- **Level 1, wording:** the change edits only the wording of a skill, prompt or doc, and no script, hook or test. Edit, run the lint checks, `/pr`.
- **Level 2, small:** the change alters what code does and stays off the risk list. Edit, write one test per changed behaviour and see it fail before the change, run the tests that reach the change, then `/encode-comments <base>` and `/pr`. No spec and no final review, so the PR says "Security review: not run (level 2)".
- **Level 3, full:** the change touches the risk list. Steps 2 to 4.

Risk list: a new route, table, migration or tool input; a paid or auth path; a write to stored user data; more than 3 changed behaviours. A change that grows onto the risk list mid-work moves to level 3 then: say so and start at step 2.

1. Worktree first: `git worktree add ../<feature> -b feature/<feature> <base>` (`<base>` is what `~/.claude/skills/direct/scripts/wf base` prints), then `cd ../<feature> && claude` on every start and resume. Every stage runs there.
2. Plan (level 3): decide whether to grill. My request leaves open a choice that changes what gets built (what a user sees, what is stored, what it costs): start /grill-me yourself. It leaves none: say "No grill: <why>" in one line. Either way, I then type /spec in the same session. The spec (`docs/work/<feature>/spec.md`) holds numbered user stories with `US-n.ACm` acceptance criteria and an Out of Scope list: it is the definition of done. Any later scope change updates the spec in the same commit.
3. `/clear`, then `/direct <spec>` builds it with no ticket files, at any size: the index holds the Open questions (each answered by a Fable subagent, `~/.claude/skills/direct/references/decide.md`, before any code) and the parts. At most 6 ACs it builds in that one session; more, it orchestrates: helpers build the parts at the same time in their own worktrees, it merges with merge commits and writes no AC code, then one quality review over the whole change. After the grill I am out of the loop: /direct and /final-review send every question to the Fable subagent, and only a choice that weakens a test stops the run for me.
4. `/clear`, then `/encode-comments <Base>` (strips added comments; each rule a comment states becomes a test or lint rule), then `/clear`, then `/final-review <spec>`: AC coverage, full suite, Out of Scope, and a security pass against the spec's `Base:`. Failures become fix lines that `/direct <spec>` builds; when every fix is a test change, the final review builds them itself and reviews again. Then `/pr` opens the draft PR without a preview (`/babysit` runs it on PASS), and I test manually against the spec's Manual check and review the PR on GitHub. The final review's security pass is the PR's security review: never list `/security-review` as pending, owed or "not run" on a branch that passed /final-review, and never offer to run it again. Write it as "Security review: done in the final review".

## Code rules

- No implicit state machines: when two or more booleans or nullable fields combine to mean a mode (`isLoading`, `error`, `data`), replace them with one explicit status (enum or discriminated union) changed in one named place.
- Enforce with a check: a rule we want held is a test or a lint rule that fails when it breaks. A test must fail for something a user or caller would notice (what the code returns, prints, saves or refuses). Write no test for a removed thing staying removed, for the wording of a prompt, skill or doc, or for a constant equal to its own value. A code comment or an agent prompt line holding a rule is a gap to close with a check. Every check prints a `Fix:` saying how to repair what it flags, and the run that hits it routes the failure to the agent that owns it (at most 2 tries) before it reaches me. A check's own test asserts the `Fix:` text. The `Fix:` text belongs to checks and lint rules: an assertion in a product test carries no `Fix:` message, because the test's name says what broke.

## Writing for me

- I cannot ask what you meant. In specs, reviews, PRs and replies: one name for each thing, explain or drop any internal term or raw tool line, and say first what I should do.
- In any file that gets committed (specs, reviews, docs, code, commit messages, PR descriptions), write a repo-relative path or `$HOME`, never a home folder path. The global pre-commit hook refuses one.
