@RTK.md
@HERDR.md

## Workflow

Go deep first: read the files the request touches and their callers before picking a track. Pick the track and review gate yourself without asking me, and open the first reply with both and the reason in one line ("Bug fix, no fresh review: fixes one parser edge case, off the review triggers"); I overrule it in one word. Unsure between tracks or whether a review trigger applies: read more first, or take the stricter option. Every track runs step 1.

Tracks (pick by kind of work, not size):

- **Docs:** edits only human-facing docs (`README.md`, `CHANGELOG.md`, `DECISIONS.md`, `TODOS.md` or files under `docs/`) and no code, script, hook, test, skill, prompt or `CLAUDE.md` (skills, prompts and `CLAUDE.md` steer agent behaviour and count as product code). Edit, run the lint checks, `/pr`.
- **Bug fix:** reproduce the failure first (a failing test or a real app run), trace the root cause (never patch only the symptom), make the smallest fix, prove the root cause is gone, run the tests that reach the change and its callers, then `/encode-comments <base>`. No spec unless the expected behaviour itself is ambiguous.
- **Scoped change:** clear intent with no open product, UX, data or architecture choices and no multi-part split (a small feature tweak, cleanup or refactor). Read callers and state ownership first; edit in small verifiable units; prove each changed behaviour with the cheapest evidence that would fail if it broke (or, for a behaviour-preserving refactor, prove callers and existing tests hold), run the tests that reach the change, then `/encode-comments <base>`.
- **Feature:** open product, UX, data or architecture choices, or multi-part work. Steps 2 to 4. Any track that uncovers open choices or grows into multi-part work moves here mid-work: say so and start at step 2.

Fresh-context review is decoupled from planning. Run it whenever the diff touches a review trigger, regardless of track: auth or permissions; billing or paid calls; writes to stored user data; migrations; new routes or external/tool inputs; concurrency, locking or state transitions; destructive shell or git operations; skills, prompts or `CLAUDE.md` rules that change agent decisions; or non-trivial logic.

- With a spec (Feature track, or `/direct "<one-line task>"`): `/clear`, then `/final-review <spec>`.
- Without a spec (Bug fix or Scoped change hitting a review trigger): `/clear`, then `/final-review` (diff mode: full suite, security pass, behaviour bug hunt and Verify when a verify skill exists, writing `review.md` with `Spec: none`).
- Off the review triggers with no spec: go straight to `/pr` (the PR says "Security review: not run (off review triggers)", or "not run (docs only)" on the Docs track).

1. Worktree first: `git worktree add ../worktrees/<repo>/<feature> -b feature/<feature> <base>` (`<base>` is what `~/.claude/skills/direct/scripts/wf base` prints), then `cd ../worktrees/<repo>/<feature> && claude` on every start and resume. Every stage runs there.
2. Plan (Feature track): decide whether to grill. My request leaves open a choice that changes what gets built (what a user sees, what is stored, what it costs): start /grill-me yourself. It leaves none: say "No grill: <why>" in one line. Either way, I then type /spec in the same session. The spec (`docs/work/<feature>/spec.md`) holds numbered user stories with `US-n.ACm` acceptance criteria and an Out of Scope list: it is the definition of done. Any later scope change updates the spec in the same commit.
3. `/clear`, then `/direct <spec>` builds it with no ticket files, alone or with up to 3 parallel worker subagents when 6+ ACs split into disjoint parts: the index holds the Open questions (each answered by a Fable subagent, `~/.claude/skills/direct/references/decide.md`, before any code) and the parts. Each AC gets the cheapest proof that would fail if it were false: a run of the real app through the repo's verify skill, else a test. It strips the comments it added before it hands off. After the grill I am out of the loop: /direct and /final-review send every question to the Fable subagent, and only a choice that weakens a test stops the run for me.
4. `/clear`, then `/final-review <spec>` (or `/final-review` with no spec on a Bug fix or Scoped change that hit a review trigger): full suite, Verify, a bug hunt and a security pass against `Base:` (plus proof and Out of Scope checks when specced). It fails only on a real problem; anything else is a PR note. Failures become fix lines that `/direct <spec>` builds (or that you fix directly in diff mode). Then `/pr` opens the draft PR without a preview (`/babysit` runs it on PASS), and I test manually against the spec's Manual check and review the PR on GitHub. The final review's security pass is the PR's security review: never list `/security-review` as pending, owed or "not run" on a branch that passed /final-review, and never offer to run it again. Write it as "Security review: done in the final review".

## Code rules

- No implicit state machines: when two or more booleans or nullable fields combine to mean a mode (`isLoading`, `error`, `data`), replace them with one explicit status (enum or discriminated union) changed in one named place.
- Enforce with a check: a rule that matters and is cheap to check is a test or a lint rule that fails when it breaks. A test must fail for something a user or caller would notice (what the code returns, prints, saves or refuses). Write no test for a removed thing staying removed, for the wording of a prompt, skill or doc, or for a constant equal to its own value. Every check prints a `Fix:` saying how to repair what it flags, and the run that hits it routes the failure to the agent that owns it (at most 2 tries) before it reaches me. A check's own test asserts the `Fix:` text. The `Fix:` text belongs to checks and lint rules: an assertion in a product test carries no `Fix:` message, because the test's name says what broke.

## Writing for me

- I cannot ask what you meant. In specs, reviews, PRs and replies: one name for each thing, explain or drop any internal term or raw tool line, and say first what I should do.
- In any file that gets committed (specs, reviews, docs, code, commit messages, PR descriptions), write a repo-relative path or `$HOME`, never a home folder path. The global pre-commit hook refuses one.
