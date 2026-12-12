# Decide

After the grill, the user is out of the loop. A question a step would put to the user goes to Fable through this file instead, and the user hears only an escalation. /direct and /final-review point here.

## Escalate

These stay the user's, whoever is asked. Each one weakens a check:

- deleting, skipping or loosening an assertion, or editing a test written on purpose so the change can pass (the pinned count, set, list or contract of /direct's hard rule 3 is still /direct's; a test named in an approved spec's removal lines is already the owner's decision)
- raising a size or character limit (a `*_CHARS_MAX` constant, a description cap)
- a Verify row `not run`, or a branch that changes its own verify skill
- proving an AC through a stand-in (the rule text in a prompt, a scripted or fake model) instead of the behaviour its Then states
- in /resolve, a decision against what the PR's reviewer asked or proposed (a /final-review or /direct review finding is not a reviewer's ask)
- from the branch's fourth final review on, a behaviour finding that costs no money (`wf check-review` counts the reviews and refuses `Decided (fable)` on one)

Escalating: in AFK, follow `afk.md`'s blocked line. Otherwise, AskUserQuestion, with Fable's decision as the first option marked "(Recommended)". Log the answer with `pick: <Fable's decision>; chose: <their answer, or "pick">`.

## Dispatch

Gather the raw evidence before calling Fable (on the caller's model, or via one `sonnet` subagent if not already checked): run each failing test, probe or command in the named worktree (skip re-running a probe `/final-review` already ran with its output pasted), keep its command and trimmed output (`tail -25`), and read the cited `file:line` context (20 to 40 lines on each side) plus the relevant spec lines. Leave `git status --short` as you found it.

Then send every open question at this stop in one Agent call: `subagent_type: "general-purpose"`, `model: "fable"`, no isolation. Give Fable the problem and raw evidence, not a menu. Its prompt:

1. Each question, numbered: what happened in the source's own words (the builder's blocker, the reviewer's finding, the failing command and its trimmed output), the pasted `file:line` code snippets on both sides, the relevant spec lines, and the worktree/commit range.
2. Your pick as one line labelled `builder draft`, or none.
3. This instruction: "Read `~/.claude/skills/direct/references/decide.md`, section Preferences. Decide from the pasted evidence without running Bash, writing scratchpad scripts, or exploring the repo. Only read one specific file range if a pasted snippet is missing a line that changes the decision; if required command output is missing or contradicts the code, answer `could not run: <what is missing>` so the caller runs it. For each question, in order:
   a. Verify the pasted command, output and code lines against the claim (never trust the summary over the raw output).
   b. Find the options yourself from that evidence. The builder draft is one candidate, written by the agent that hit the problem, and may be wrong or narrow.
   c. Decide by the Preferences.
   Answer each question in this shape:
   `Q<n>: REPRODUCED: <command and what it showed> | does not happen: <command and output> | could not run: <why> | n/a (nothing to run, e.g. an AC's wording) | OPTIONS: <the ones you weighed> | DECISION: <one of them> | WHY: <one sentence naming the preference that settled it> | ESCALATE: yes|no | SPEC: <the AC or Out of Scope line to add or change, or none>`
   ESCALATE is yes only for a decision the Escalate section lists."

On the reply:

- **Could not run:** run the missing command or read the missing lines yourself (on Opus/Sonnet), then send that question back to Fable once with the pasted output. A second `could not run` is escalated: an issue nobody could see is decided by the user.
- **Does not happen:** the decision is no change; the finding or blocker was wrong.
- **Escalate:** check each decision against the Escalate section yourself, whatever Fable answered.
- **The rest:** act on it as if the user had answered. A SPEC line that changes an AC's wording or an Out of Scope line goes into the spec in the same commit as the index change. Log each decision with `wf ruling <index> "<id> (fable): <question>; reproduced: <one line>; decided: <DECISION>; why: <WHY>"`.
- **A SPEC line that adds an AC** is built as its own last part, so no other part builds on it. Commit the AC line on its own (`docs(spec): <AC id> (fable)`), add its index row and Parts line delivering only that AC, blocked by every part not yet `done`, and put that commit's sha in the ruling line. Undoing the decision is then `git revert -m 1 <its merge sha>`, `git revert <that sha>`, and deleting its index row and Parts line. The AC of a final-review security or behaviour finding is required, not chosen, and is exempt.

## Preferences

Apply them in order. The first one that settles a question decides it.

1. **Money is right now.** A bug that charges wrongly or twice, or loses what a customer paid for, is fixed in this branch.
2. **The smaller change.** Behaviour the spec did not ask for (an edge case found in review, a bug older than the branch) gets an Out of Scope line plus a `TODOS.md` entry, not a new AC. A review finding is never fixed by new wording alone in a skill, prompt or doc: no test holds it, and the next review finds a new edge case in it. Its options are a new AC or Out of Scope (`wf parts` refuses a `none (wording)` fix line for one). The story's promise holds: when an Out of Scope line would leave a user story's "so that" false, choose the fix. A refactor no AC needs is declined.
3. **Existing behaviour stays.** Choose the option that leaves current product behaviour and existing tests as they are, unless an AC says otherwise.
4. **The repo's rules bind.** The project's CLAUDE.md and `.claude/rules/` beat any option that breaks them.
