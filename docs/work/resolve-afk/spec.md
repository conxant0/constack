# /resolve runs hands-off, and stops only to say no

Status: approved
Branch: feature/resolve-afk
Base: origin/main
Date: 2026-12-08

## Problem

/resolve stops for the owner four times per PR: after the summary, for open questions, for the plan's "go", and before posting replies. The owner wants to run /resolve on many PRs at once in separate terminal tabs and walk away. Each stop leaves a tab idle until someone answers. The only stop worth keeping is the one where /resolve would tell a reviewer no, because that is a public disagreement the owner should read first.

## User stories

### US-1 Replies are posted once, and never a no the owner has not read

As the owner running /resolve with no one watching, I want the posting step to answer each settled comment once and to refuse a no I have not approved, so that a reviewer is notified once per comment and nothing disagrees with a reviewer in public before I read it.

- US-1.AC1: Given a resolve file with four thread items (`fixed <sha>`, `answered`, `declined` decided by `you`, `blocked: no`) and one review with two body items (`fixed <sha>` and `blocked: no`), when the replies are posted, then the fixed thread gets one reply `Fixed in <sha>: <its reply text>` and is resolved, the answered and the declined threads each get one reply holding their reply text and stay open, the blocked thread gets nothing, the review gets one PR comment holding only its fixed item under that item's number in the reviewer's list, each posted row's reply url is written into the resolve file, and it exits 0.
- US-1.AC2: Given a resolve file where every settled item already has a reply url, when the replies are posted again, then nothing is sent; and given a review whose first body item has a reply url and whose second is newly `fixed <sha>`, then one new PR comment is sent holding only the second item.
- US-1.AC3: Given a resolve file with one `fixed <sha>` item and one `declined` item decided by `fable`, when the replies are posted, then nothing is sent for either item, it prints the Fix text for "no not approved" in the Decisions, and it exits 1.
- US-1.AC4: Given a resolve file whose first item row is a `fixed <sha>` thread item with no reply url and whose second item row is one of these: (a) a settled row whose ask cell holds `a \|\| b`, so the row has 15 cells; (b) a settled row that ends after its reply text, so the row has 12 cells; (c) a `fixed <sha>` review-body row (no thread id) whose item # is empty, `2.` or `1a`; when the replies are posted, then nothing is sent, the resolve file is unchanged, it prints the Fix text for "malformed row" in the Decisions for (a) and (b) and the Fix text for "item # not a whole number" for (c), each naming the second row's R#, and it exits 2. Given a resolve file holding such a row and also a `declined` row decided by `fable`, then it prints only the malformed row's Fix text and exits 2.

## Changes without a test

- removal: the "Text the user must read ends its turn" rule, the step-5 summary turn, the step-6 AskUserQuestion, the step-7 go question and the step-10 confirm.
- removal: the `Tracked as F<nn>` reply.
- wording: /resolve's description says it runs hands-off and stops only to say no to a reviewer.
- wording: /resolve asks the owner nothing. A directive is decided by `reviewer`. A question with options and a vague comment go to Fable through `decide.md` and are decided by `fable`, with Fable's reason in the item's row.
- wording: /resolve's classes become directive, behaviour change (follow the reviewer), code-is-wrong claim (rerun the check), and open (Fable decides); `conflict` is folded into behaviour change.
- wording: the item summary and the plan table are written to the resolve file. The chat gets one end report: the result (`DONE` or `BLOCKED`), the count of items fixed, answered and blocked, the posted reply urls, and the one next action.
- wording: for a code-is-wrong claim, /resolve reruns the check that settles it. Code right: the item is `blocked: no` with the command run and what it printed, and no code changes for it. Reviewer right: it is fixed like any other item, and its row marks a final-review miss naming `spec`, `scope` or the /final-review step that should have caught it. Check could not be run: `blocked: escalate`.
- wording: when Fable decides to leave something the reviewer asked for or proposed unchanged, the item is `blocked: no`. A decision `decide.md` says to escalate is `blocked: escalate`. Each row holds Fable's pick and reason.
- wording: a question that proposes no change ("why is this here?") is `answered`, with the answer as its reply text.
- wording: for a behaviour change, /resolve follows the reviewer: it edits or adds the AC and records decided by `reviewer`. A directive that `decide.md`'s Escalate section lists (such as loosening a test) is `blocked: escalate` instead.
- wording: small items are fixed, pushed and their replies posted before any build starts.
- wording: with a spec and index, /resolve writes the fix lines for big items and then runs afk-loop on that index in the background, as /babysit does. On PASS it pushes, marks those items `fixed <sha>` with the last commit of their fix line, and posts replies again. On FAILED or BLOCKED those items become `blocked: build`, nothing more is pushed, and the end report names afk-loop's result.
- wording: with no spec, or a spec with no index, a big item is `blocked: no plan` with the reason in its row.
- wording: a run that blocked any item ends `BLOCKED` and names each blocked R#. Its one next action is the first of these that applies: the next action afk-loop printed; `/unblock <resolve file path>`; write the spec, then `/resolve <pr>`.
- wording: a re-run of /resolve reads the resolve file first. It skips rows that have a reply url, sizes and fixes each `todo` row decided by `you`, and turns a `blocked: build` row whose fix line is now done in the index, with a review file that says PASS, into `fixed <sha>`.
- wording: /unblock given a resolve file takes the owner through each `blocked: no` and `blocked: escalate` row, and each `declined` row not decided by `you` that has no reply url: it checks the facts, then asks. Change nothing: the row becomes `declined`, decided by `you`, with the owner's reason as its reply text. Change something: the row becomes `todo`, decided by `you`. It posts nothing, and its hand-off is `/resolve <pr>`. Given an index, /unblock works as it does today.
- wording: `decide.md`'s Escalate section adds "a decision against what a reviewer asked".
- wording: when `PR post` exits 2, /resolve rewrites the rows its Fix lines name (it wrote them) and runs `PR post` again, at most twice. Still exit 2: the run ends `BLOCKED`, names those R#, and its one next action is that Fix line, not `/unblock`.
- wording: /resolve writes a comment's `|` into a cell as the word `or` or as a paraphrase, never as `|` or `\|`.
- wording: /resolve step 3 gives each review-body item a whole-number item #: the reviewer's own number for a numbered point, its position in the list counted from 1 for a bulleted point.

## Decisions

- Data: one resolve file per PR, kept outside the repository in the owner's Claude folder, so it is never committed or pushed and never makes the working tree dirty. It holds the summary, the plan table, and one table row per item: R#, comment url, thread id (empty for a review-body item), review url, item # (a whole number: the item's number in the reviewer's list, or for a bulleted point its position in that list counted from 1; empty for a thread item), ask, class, size, decision, decided by (`reviewer`, `fable`, `you`), outcome, reply text, reply url. No cell holds a `|`.
- Row identity: a thread item is keyed by its first comment's url; a review-body item by its review url plus its number in the reviewer's list. R# is for reading only: a new item takes the file's highest R# plus one, and no R# is reused.
- Outcomes: `todo`, `fixed <sha>`, `fix line F<nn>`, `answered`, `declined`, `blocked: <kind>`; the kinds are `no`, `escalate`, `no plan`, `build`.
- What counts as a no: the reviewer asked for or proposed a change and the decision is not to make it. An answer to a question that proposes no change is not a no.
- Posting: a row is posted when its outcome is `fixed <sha>`, `answered` or `declined` and it has no reply url. Every other row gets nothing. Only `fixed` threads are resolved.
- Fix text for "no not approved": "<resolve file path>: R<n> is declined but decided by <who>, not you. Fix: run /unblock <resolve file path>, approve or overturn it, then run /resolve again."
- Row check: before anything is sent and before the "no not approved" stop, post checks each row of the item table: its cell count equals the header's, and a row with no thread id has an item # made of digits only. One bad row refuses the whole post: nothing is sent, the file is unchanged, one Fix line per bad row, exit 2.
- Fix text for "malformed row": "<resolve file path>: R<n> has <k> cells, the header has <h>. Fix: rewrite that row with one cell per header column and no | inside a cell, then run pr post again."
- Fix text for "item # not a whole number": "<resolve file path>: R<n> has item # '<value>', not a whole number. Fix: set it to the item's number in the reviewer's list (for a bulleted point, its position counted from 1), then run pr post again."
- Telling the kinds apart: behaviour change when the comment asks for something no AC states or contradicts an AC's wording; code-is-wrong when it says the code breaks an AC, has a bug, or a test does not prove its claim; Fable classifies a comment that fits neither.
- Size: big when the item changes behaviour or needs a new or changed AC; otherwise small (today's rule).
- Push: before each posting of replies, never to the base or `main`.
- Boundaries: the branch and clean-tree check of today's step 1 stays; it stops the run with a `Fix:`.
- Testing seams: the PR helper's post command, run on a resolve file against a fake `gh` that records the calls it gets: its exit code, printed lines, the replies, resolves and comments it sends, and the reply urls it writes back. What /resolve and /unblock decide is checked by the Manual check.

## Out of Scope

- `resolve-all`, the script that finds PRs needing resolution and opens a terminal tab for each (later).
- A phone ping or tab title when /resolve ends.
- Watching the PR for the reviewer's next round after replying (/steward does that).
- Changing what /final-review checks.
- Tests for what /resolve and /unblock decide (the class, the size, who decided, what blocks): the Manual check covers them.

## Manual check

1. On a PR with one directive, one "why is this here?" question, one question with options, and one "this test doesn't prove X" comment where the test does prove X, run `/resolve`. It asks nothing, fixes the directive, answers the why question, decides the options question, blocks the fourth with the command it ran, posts one reply for each of the first three, and ends `BLOCKED` with an `/unblock` command.
2. Run `git status --short` and `git log origin/<branch> --stat -3` on that branch: the tree is clean and no pushed commit holds the resolve file.
3. In the resolve file, change the fourth row's outcome from `blocked: no` to `declined` and leave its decided by as `fable`, then run `/resolve` again: it posts nothing for that row and ends `BLOCKED` with an `/unblock` command. Run that `/unblock`: it asks about the fourth row. Choose to change nothing, then run `/resolve` again. The fourth thread gets one reply with your reason and stays open, and the first three get no second reply.
4. On a PR with a spec, an index and a reviewer comment asking for a behaviour change, run `/resolve`. It edits the AC, writes a fix line, runs the build without asking, and on PASS posts one `Fixed in <sha>` reply on that thread.
5. Run the full suite; every suite passes.
