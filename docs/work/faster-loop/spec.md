# Faster build loop: smaller specs and smaller re-reviews

Status: approved
Branch: feature/faster-loop
Base: origin/main
Date: 2026-12-02

## Problem

One feature (70 acceptance criteria) took three working days and about 548 million tokens. It passed the final review three times, and each pass was followed by a full re-review of the whole branch because a small change came in afterwards. Those full re-reviews judged every criterion again and cost about 20 hours on the clock. The spec also carried criteria about tests and CI, and one criterion per input case, which gave 4 test lines for each product line.

## User stories

### US-1 A spec that is too big is refused while it is a draft

As the owner, I want the spec check to refuse a draft with more than 15 criteria, so that a feature is split before the build and every review of it stays small.

- US-1.AC1: Given a draft spec with 16 criteria, when the spec check runs, then it exits 1 and prints one line that names the count 16 and the limit 15 and holds a `Fix:` saying to split the spec into smaller specs, each built as its own pull request.
- US-1.AC2: Given a draft spec with 15 criteria, when the spec check runs, then it exits 0 and prints nothing.
- US-1.AC3: Given an approved spec with 16 criteria, when the spec check runs, then it exits 0 and prints nothing.

## Changes without a test

- wording: the final review's delta-or-full rule says a run is a delta run whenever the previous review's end commit is an ancestor of HEAD, whether that review's verdict was PASS or FAIL. After a PASS the delta covers the work since that PASS. The word `FULL` still forces a full run, and the suites, the red-commit check and the Out of Scope check still cover the whole branch.
- wording: the final review says that in a delta run whose changed files hold no product code (tests, docs and work files only; a `.md` file an agent or the app loads as instructions, such as a skill, a prompt or reference file, `CLAUDE.md` or anything under `.claude/`, is product code, and a file in doubt is product code), it dispatches neither the security finder nor the behaviour finder, and copies the previous Security and Behaviour sections with a note that they are carried from the previous end commit.
- wording: the spec skill says to write no criterion whose Then is about a test, a CI job or a test helper. A criterion states what a user or caller would notice.
- wording: the spec skill says that cases which differ only by their input are one criterion that names every case, and that the build tests it with one table holding a row for each named case.
- wording: the decisions file records the three review and spec changes above with the measured reason, and what each one gives up.

## Decisions

- Counting: a criterion is a line that starts with a story and criterion id. A lettered criterion counts as one. A criterion marked removed does not count.
- Boundaries: the limit applies only while the spec's status is draft. A fix line or a scope change may add criteria to an approved spec, and that must not block the build or the review.
- No waiver: a draft over the limit is split. There is no line that lets it through.
- Testing seams: the spec check's exit code and printed output, run on a spec file the test writes, as its existing tests do.
- What the delta after a PASS gives up: a second look at criteria nobody changed. On the measured feature that second look found about 10 tests too weak to catch a break, in the 2 December run none of them a product bug.
- The unattended loop keeps forcing a full run after the base branch is merged in. That is unchanged.

## Out of Scope

- A break-it check on each new test during the build (it adds cost to every build step, not measured yet).
- Cheaper models for build helpers (lowers the bill, not the token count).
- Fewer bookkeeping commits (about 2% of tokens).
- A smaller start-up context (it comes from the project file, plugins and connectors, not from this repo).
- A script that reports tokens and hours for a feature.
- A test-only delta that follows a review whose Security proof says `unproven`: it carries the finding and fails again until the review is run with `FULL` (0 of 202 reviews say `unproven`).
- `wf check-review` keeps a review current after a commit that changes only `.md` files, skill and prompt files included (the same at Base); one `wf` filter shared with the test-only delta rule is a TODOS.md entry.
- Steps in the spec skill for splitting a refused draft into separate specs, each on its own branch with its own pull request: today the skill shows the owner the refusal and asks (no real spec run has hit it; the 130 of 207 specs over 15 criteria were all approved before the limit); a TODOS.md entry.

## Manual check

1. Write a draft spec with 16 criteria and run the spec check: it names 16 and 15 and tells you to split.
2. On a feature whose last review passed, add one test-only commit and run the final review: the review file's mode line says delta, and neither finder is dispatched.
