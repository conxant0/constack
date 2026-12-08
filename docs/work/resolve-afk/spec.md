# /resolve runs hands-off, and stops only to say no

Status: approved
Branch: feature/resolve-afk
Base: origin/main
Date: 2026-12-08

## Problem

/resolve stops for the owner four times per PR: after the summary, for open questions, for the plan's "go", and before posting replies. The owner wants to run /resolve on many PRs at once in separate terminal tabs and walk away. Each stop leaves a tab idle until someone answers. The only stop worth keeping is the one where /resolve would tell a reviewer no, because that is a public disagreement the owner should read first.

## User stories

### US-1 /resolve finishes without asking the owner anything

As the owner, I want /resolve to run from start to end without a question, so that a tab running it needs no one watching.

- US-1.AC1: Given a PR whose reviewer left a directive, a question with options, and a vague comment, when /resolve runs, then it ends without asking the owner anything, the directive is decided by `reviewer`, and the question and the vague comment are decided by `fable`, each with the reason Fable gave written beside it in the feature's resolve file.
- US-1.AC2: Given any PR, when /resolve runs, then the item summary and the plan table are written to the feature's resolve file, and the chat gets one end report: the result (`DONE` or `BLOCKED`), the count of items fixed, blocked and handed to the build, the posted reply urls, and the one next action.

### US-2 A no to the reviewer stops for the owner

As the owner, I want every decision against what a reviewer asked to wait for me, so that nothing disagrees with a reviewer in public before I read it.

- US-2.AC1: Given a comment that says the code is wrong (it breaks an AC, has a bug, or a test does not prove what it claims), when /resolve reruns the check that settles it and the check shows the code is right, then the item is `blocked: no` in the resolve file with the command run and what it printed, no code changes for it, and no reply is posted on its thread.
- US-2.AC2: Given the same comment, when the rerun check shows the reviewer is right, then /resolve fixes it like any other item, and the resolve file marks it as a final-review miss naming `spec`, `scope` or the /final-review step that should have caught it.
- US-2.AC3: Given a question or vague comment where Fable decides to change nothing, or a decision `decide.md` says to escalate, when /resolve runs, then a change-nothing decision makes the item `blocked: no` and an escalation makes it `blocked: escalate`, each with Fable's pick and reason, and nothing is posted for it.
- US-2.AC4: Given a comment asking for behaviour no AC states, or behaviour that contradicts an AC's wording, when /resolve runs, then it follows the reviewer: it edits or adds the AC, records `decided by: reviewer`, and the item is not blocked.
- US-2.AC5: Given a run that blocked at least one item, when it ends, then the end report says `BLOCKED`, names each blocked R#, and gives `/unblock <resolve file path>` as the next action; the items that were not blocked are still fixed, pushed and replied to in the same run.

### US-3 Big fixes are built in the same run

As the owner, I want big review items built and final-reviewed by the same /resolve run, so that I do not have to start /direct and /final-review by hand.

- US-3.AC1: Given a PR with a spec and index and at least one big item, when /resolve has written the fix lines, then it runs afk-loop on that index in the same run; on PASS it pushes and marks those items `fixed <sha>` with the last commit of their fix line, and replies to them; on FAILED or BLOCKED, those items become `blocked: build`, get no reply, and the end report names afk-loop's result and its next action.
- US-3.AC2: Given a PR with no spec, or a spec with no index, when an item is big, then the item is `blocked: no plan` with the reason in the resolve file, and the small items are still fixed and replied to.

### US-4 One reply per item, after the work

As a reviewer, I want each of my comments answered once, after the fix exists, so that I am not notified twice for one comment.

- US-4.AC1: Given a resolve file with items marked `fixed <sha>`, `blocked`, and `declined` (a no the owner approved in /unblock), when the replies are posted, then each `fixed` thread item gets one reply `Fixed in <sha>: <one line>` and its thread is resolved, each `declined` thread item gets one reply with the owner's reason and its thread stays open, each `blocked` item gets nothing, and the body items of one review get one PR comment, numbered like the reviewer's list, holding its `fixed` and `declined` items and leaving out `blocked` ones.
- US-4.AC2: Given a resolve file where an item already has a posted reply url, when the replies are posted again, then that item is not posted a second time.
- US-4.AC3: Given a resolve file with one `fixed` item and one `blocked: no` item, when the replies are posted, then the fixed item gets its reply and the blocked item gets nothing; and given a `declined` item whose decided by is not `you`, posting exits 1 with a `Fix:` saying to run `/unblock` on the resolve file, and posts nothing for any item.
- US-4.AC4: Given a review whose body items already got a PR comment, when a later run settles more of that review's body items, then posting adds one more PR comment holding only the newly settled items.

### US-5 /unblock settles a blocked review item

As the owner, I want /unblock to take me through the items /resolve blocked, so that I approve or overturn each no in one place.

- US-5.AC1: Given a resolve file with a `blocked: no` or `blocked: escalate` item, when the owner runs /unblock on it and approves the no, then the item becomes `declined` with the owner's reason and decided by `you`; when the owner overturns it, the item becomes `todo` decided by `you`; given a `blocked: no plan` item, the owner either declines it (as above) or writes the spec first; given a `blocked: build` item, /unblock points to the index's own blocked parts; and in every case /unblock posts nothing and its hand-off is `/resolve <pr>`.
- US-5.AC2: Given a resolve file with a `declined` item with no reply url and a `todo` item decided by `you`, when /resolve runs again, then the declined item gets one reply with the owner's reason and its thread stays open, and the todo item is sized again and fixed like any other item, keeping decided by `you`.

## Changes without a test

- removal: the "Text the user must read ends its turn" rule, the step-5 summary turn, the step-6 AskUserQuestion, the step-7 go question and the step-10 confirm.
- removal: the `Tracked as F<nn>` reply.
- wording: /resolve's description says it runs hands-off and stops only to say no to a reviewer.
- wording: /resolve's classes become directive, behaviour change (follow the reviewer), code-is-wrong claim (rerun the check), and open (Fable decides); `conflict` is folded into behaviour change.
- wording: `decide.md`'s Escalate section adds "a decision against what a reviewer asked".

## Decisions

- Data: one resolve file per feature, beside the spec (or, with no spec, in the work folder named after the branch). It holds the summary, the plan table, and one row per item: R#, ask, class, size, decision, decided by (`reviewer`, `fable`, `you`), outcome (`todo`, `fixed <sha>`, `fix line F<nn>`, `blocked: <kind>`, `declined`; the kinds are `no`, `escalate`, `no plan`, `build`), and the reply url once posted.
- Boundaries: a re-run of /resolve reads the resolve file first and does not redo or re-post a row that is already `fixed` with a reply url or `declined` with a reply url.
- Boundaries: the branch and clean-tree check of today's step 1 stays; it stops the run with a `Fix:`.
- Telling the kinds apart: behaviour change when the comment asks for something no AC states or contradicts an AC's wording; code-is-wrong when it says the code breaks an AC, has a bug, or a test does not prove its claim; Fable classifies a comment that fits neither.
- Size: big when the item changes behaviour or needs a new or changed AC; otherwise small (today's rule).
- Push: once, before replies are posted, never to the base or `main`.
- Testing seams: the PR helper's post command, run against a fake `gh` that records the calls it gets: its exit code, printed lines and the replies, resolves and comments it sends. The rest of the run is checked by the Manual check.

## Out of Scope

- `resolve-all`, the script that finds PRs needing resolution and opens a terminal tab for each (later).
- A phone ping or tab title when /resolve ends.
- Watching the PR for the reviewer's next round after replying (/steward does that).
- Changing what /final-review checks.

## Manual check

1. On a PR with one directive, one question and one "this test doesn't prove X" comment where the test does prove X, run `/resolve`. It asks nothing, fixes the directive, decides the question, blocks the third with the command it ran, posts one reply for the first two, and ends `BLOCKED` with an `/unblock` command.
2. Run that `/unblock`, approve the no, then run `/resolve` again. The third thread gets one reply with your reason, and the first two get no second reply.
3. Run the full suite; every suite passes.
