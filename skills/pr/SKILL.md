---
name: pr
description: Write a human-first PR title and body from the spec, review.md or the diff, then push and open a draft PR right away (or rewrite the body of the branch's open PR). The user reviews it on GitHub. Use when the user types /pr.
disable-model-invocation: true
argument-hint: "[base branch, defaults to the spec's Base: or wf base]"
---

# /pr

A reviewer reads only the title and up to three short sections: what this does, how it works, and, only when there is a real question, what I need from them. Everything else sits in one Details fold.

## Hard rules

1. **Open it without asking.** Once step 4 passes, push and open the draft. Do not show the body and wait for "go": the user reviews the PR on GitHub and asks for edits afterwards, which you make with `gh pr edit`.
2. **Always a draft. No reviewers, no labels.**
3. **Base:** the argument, else `Base:` from `docs/work/<feature>/spec.md` or `index.md`, else `~/.claude/skills/direct/scripts/wf base`. Drop the `origin/` prefix for `gh`.
4. **Repo copy rules bind the title and body:** read the repo's `CLAUDE.md` (brand voice) and, if it exists, `~/.claude/checks/pr.md` (private rules; they add to these). No em dashes. Write in first person as the user, whose PR it is: "I" and "my PC", never "the author". Never write that I accepted, checked or decided something unless the user did; say "the review accepted" or "not fixed". No `Co-Authored-By` line or Claude attribution.

## Steps

1. **Check, and stop on any failure.** `git branch --show-current` is not `main` or the base. `git status --short` is empty. Run `gh pr view --json number,url,body` to see whether the branch already has an open PR (that switches step 5 to an edit). Run any pre-push check `~/.claude/checks/pr.md` names.
2. **Gather.** Use `docs/work/<feature>/spec.md` and `review.md` if present: user stories, Manual check, Out of Scope, measured results. Also read `git log --oneline <base>..HEAD` and `git diff <base>...HEAD --stat`, then the diff itself. The body describes the diff as it is now, not the plan.
   **Size.** From `git diff --numstat <base>...HEAD`, sum added and deleted lines into docs (`docs/**` or `*.md`), tests (a path containing `test`) and source (the rest). Name any single file over 1000 changed lines (usually a generated snapshot). If source is over 800 lines, still open one PR, and in the report propose a split along ticket or user-story lines.
   **Short-PR mode** (Docs track, or an off-trigger Bug fix with no spec and under 50 changed source lines): skip `Other features affected`, `Open PRs`, the pseudocode block, the inline `Code diff` block, and `check-affected`. Draft a tight briefing under 40 lines with only `## What this does`, `## Verification` (before/after or command + output), and one line each for `**Door:**` and `**Security review:**` (`not run (docs only)` or `not run (off review triggers)`). Still run step 4's humanizer pass, em-dash grep, and `~/.claude/checks/pr.md` before step 5.

   **Other features affected.** The reviewer wants to know which other features this PR changes or could break, not which functions it touches. Find them in three passes:
   1. *Names.* List every name the diff changes, renames or removes: function, class, field or column, route, tool name or input, reply shape, env var, job. Run `git grep -nw <name>` for each, outside the diff. A 0 counts only when the same search on `<base>` finds the definition.
   2. *Group by feature.* Put each hit under the feature it belongs to, named the way a user would say it: the spec's or `GLOSSARY.md`'s term, the screen, MCP tool, job, export or prompt name, else the module ("CSV export", "Step 4 research agent", "MCP `get_people`"). Drop the features the spec's user stories build; What this does and the Before and After lines cover those. A test is not a feature: it is proof for the feature it covers.
   3. *Check each feature.* Run its tests, compare a snapshot, or read the call site and say why its behaviour holds. Write what changes for it: `nothing`, `intended: <change>`, `side effect: <change>` (one the PR did not set out to make; also name it under What I need from you), or `unknown: <why it could not be checked>`.
   Done when every grep hit sits under a feature row whose Proof names the check and the changed code it uses (with a path). With no feature outside the spec, write one `No other features` row whose Proof is the grep and its 0.
   **Open PRs.** For each open PR into the base other than this branch's own (`gh pr list --base <base> --state open --json number,headRefName`), fetch its head and run `git merge-tree --write-tree --name-only --no-messages origin/<head> HEAD`. Exit 1 is a conflict, and the lines after the tree id are its files. Write the result on one `**Open PRs:**` line: `#a, #b into <base>: no conflicts`, `#n conflicts: <files>` for each conflicting PR, or `none open into <base>` with the empty `gh pr list`.
3. **Draft** in this shape. Only the title and the sections above the fold show; everything else goes in the one `<details><summary>Details</summary>` fold (omit any part of the fold that would be empty, except Other features affected: with none, it holds the `No other features` row). A staging-only banner from `~/.claude/checks/pr.md` (a line starting `> `) may sit above `## What this does`.

   ````
   Title: type(scope): imperative summary
     type = feat | fix | docs | plan | test | chore. One sentence that stands alone.

   ## What this does
   2-3 plain sentences: what it cost before, and what this PR changes.

   ## How it works
   <one caption line>
   ```text
   1. <plain-English step>
   2. ...
   ```

   ## What I need from you
   Leave this section out by default. Add it only when the PR should not merge until the user answers: 1-2 questions, each with what happens, my recommendation and why, and what a "no" means for this PR. Never ask the user to accept a trade-off or confirm a choice already made: put those in Details. Two things are always asked here: a side effect on another feature, named by its feature, and a new security or billing gap, unless the user personally accepted it (an agent's or a review's acceptance does not count). A gap that is no worse than the base goes in Details. Never a test step, never filler.

   <details><summary>Details</summary>

   **Before:** failing test as pseudocode, console output, or a measured cost ("0 of 20 had an email").
   **After:** the same test passing, the new output, or the same measure now.

   **Size:** source +a -b · tests +c -d · docs +e -f. Merge with squash.
   **Open first:** the file to read first.

   **Door:** Two-way: a revert fully undoes this.
     or  One-way: a revert won't undo it, because <the migration already ran / emails were sent / money was charged>.

   **Other features affected:** features outside this PR's own that use the changed code, what changes for each, and how we know.

   | Feature | What changes for it | Proof |
   |---|---|---|
   | CSV export | nothing | reads `lead.score` (`export.py:40`); `pytest tests/test_export.py`: 12 passed |
   | Step 3 quote | side effect: one more credit quoted per dropped verdict | `test_quote.py::test_dropped` snapshot diff |
   | Slack digest | unknown: no test, needs a Slack token | read `digest.py:88`: same field name |

   Up to 6 rows here; the rest go in a nested `<details><summary>Other features affected: N more</summary>` right below, same columns. Escape a pipe inside a cell as `\|`.

   **Open PRs:** #a, #b into <base>: no conflicts (`git merge-tree --write-tree` each).

   **Touches:** auth, billing, data writes, migrations or rate limits, or "none". Security review: read `## Security` and the `Range:` line in `docs/work/<feature>/review.md`. Run `~/.claude/skills/direct/scripts/wf check-review docs/work/<feature>/review.md`. With no line containing `Range end`, write `done (/final-review <Date>, <short range>): <its findings, or "none">`. With one, write `done at <range end short sha>; not covered: <what that line says>` and say so in the report. With no review.md: use the `done (/final-review ...)` line printed by a diff-mode `/final-review` PASS in this session, else `not run (docs only)` on the Docs track, `not run (off review triggers)` when the branch has no spec and touches no review trigger (`CLAUDE.md`, Workflow), else `pending`.

   <details><summary>Changes</summary> (a table when there are 3+ tools, endpoints or files of note) </details>
   <details><summary>Tests</summary> (command run, result, known baseline failures) </details>
   <details><summary>Manual check</summary> (from the spec) </details>
   <details><summary>Out of scope</summary> (from the spec) </details>
   <details><summary>Code diff (docs excluded)</summary> (see "Code diff" below) </details>

   </details>
   ````

   The reviewer reads only the title and the sections above the fold, so those say what the PR does and what is asked, and nothing else. Name the cost before, never "Fix bug". Skip preambles.

   **How it works.** 1-2 friendly pseudocode blocks, each with one caption line above it and at most 12 lines inside its fences. Numbered steps in plain English. Use a function, file or field name only when the reader needs it, and say in a few words what it is. Write the message a user sees, never an exit code. No Mermaid. For a fix, a step can say what used to happen and what happens now.

   **Evidence.** A before and an after, never just "tests are green". Screenshots are strongest for a visual change; otherwise the exact test that failed and now passes, as pseudocode, or console output. Label numbers measured or inferred, with dates.

   **Code diff.** The real diff minus docs, so a reviewer can read the code without spec and plan noise: `git diff <base>...HEAD -- . ':(exclude)docs/**' ':(exclude)*.md'`. Put its `--stat` first, then the diff in a ````` ````diff ````` block (four backticks, so backticks inside the diff can't close it). GitHub caps a body at 65,536 characters: if the diff would push past about 60,000, keep only the `--stat` and write "Diff too large to inline, see Files changed."

   **Door.** Spell out what a revert does or does not undo, every time, so a reader who has never heard "one-way door" still gets it. These are always one-way, whatever the diff looks like: migrations, charges, anything that emails or notifies a user, anything sent to an external service, and anything the repo's `CLAUDE.md` or `~/.claude/checks/pr.md` calls one-way. A feature flag stays two-way only until the first write lands in the new format.
4. **Verify the draft.** Apply the humanizer skill's rules to the title and the sections above the fold, without changing what they say. Grep the title and body for em dashes (`grep -nP '\x{2014}'`), and apply every check in `~/.claude/checks/pr.md` if it exists. Re-read the body against the diff and delete every claim the diff does not support; check each pseudocode block names only functions, files and components that exist in the diff. Other features affected rows name code outside the diff: check each path exists and re-run each search whose count you wrote. Check the door against the one-way list. Write the body to its scratchpad file and run `~/.claude/skills/pr/scripts/check-affected <file>`: apply each `Fix:` and re-run, at most 2 tries; if it still fails, stop without pushing and show the user what fails. The greps cover the prose, not the Code diff block, but flag any em dash on an added (`+`) line.
5. **Ship.** Run `git push -u origin HEAD`, then either `gh pr create --draft --base <base> --title ... --body-file <tmp>`, or `gh pr edit <n> --title ... --body-file <tmp>` when a PR already exists. Write the body file in the scratchpad.
6. **Report.** Give the title and the PR URL, and the split proposal from step 2 if there is one. Only if the body says `pending` or `not covered`, add: "Next: open a session in this worktree and run `/final-review` (or `/final-review <spec>` when the branch has a spec)."
