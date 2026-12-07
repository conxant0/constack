# A PR body whose visible part is short and plain

Status: approved
Branch: feature/pr-readable
Base: origin/main
Date: 2026-12-07

## Problem

A reviewer opening a PR from /pr sees Summary, Review ask, Size, Evidence, Merge danger, a feature table and an open-PR line before anything is folded. That is too much to read before knowing what the PR does and what is being asked of them.

## User stories

### US-1 Only four things show before the fold

As a reviewer opening a PR that /pr wrote, I want to see only the title, what it does, how it works and what the author needs from me, with everything else in one Details fold, so that I can answer the ask without reading the whole body.

- US-1.AC1: Given a PR body with the three visible sections and one Details fold holding a valid feature table and Open PRs line, when the PR body check runs on it, then it prints nothing and exits 0, also when its first line is `> Staging-only: needs the staging database.`; given the same sections with no Details fold, then it prints the body's path and the Fix text for "no Details fold" in the Decisions and exits 1; and given the same body with one more thing outside the fold, with one case each for a `## Evidence` heading, a `**Size:**` line, a table row, a second `<details>` fold, a plain line before `## What this does`, and a line after the Details fold closes, then for each it prints the body's path, that line's number and the Fix text for "outside the fold" in the Decisions, and exits 1.
- US-1.AC2: Given a visible part whose fenced block has 13 lines between its fences, when the PR body check runs on it, then it prints the body's path, the opening fence's line number and the Fix text for "block too long" in the Decisions, and exits 1; a block of exactly 12 lines adds nothing to what it prints, and a fenced block of 40 lines inside the Details fold adds nothing either.
- US-1.AC3: Given a Details fold whose feature table has a row whose change is "maybe", when the PR body check runs, then it prints that row's line number and the existing "is not one of" Fix and exits 1; and given a row with "side effect: one more credit" for "Step 3 quote" whose name is not under `## What I need from you`, then it prints the Fix text for "side effect not asked" in the Decisions and exits 1, and passes once a line under `## What I need from you` names Step 3 quote.

## Changes without a test

- wording: /pr's draft shape becomes: Title; `## What this does` (2-3 plain sentences); `## How it works` (1-2 friendly pseudocode blocks of numbered plain-English steps, at most 12 lines each, one caption line above each, code names only when needed and explained, the messages a user sees instead of exit codes); `## What I need from you` (1-3 questions, each naming any side effect it asks about); then one `<details><summary>Details</summary>` fold holding before/after evidence, size, the file to open first, what a revert undoes, the other-features table and its overflow fold, the Open PRs line, the security line, tests, manual check, out of scope and the code diff.
- wording: /pr's step 4 applies the humanizer skill's rules to the visible part (the three sections and the title) before running the PR body check.
- wording: the parts of /pr that name the Summary, Review ask or Merge danger sections, or the call-tree, component-tree, file-tree and shaped-diff visuals, are rewritten for the new shape.

## Decisions

- Testing seams: the PR body check command run on a body file, reading what it prints and its exit code.
- Visible part: every line before the line `<details><summary>Details</summary>`, plus every line after that fold's matching `</details>` (nested `<details>` inside it are counted, so they do not end it). The fold is the first `<details><summary>Details</summary>` line in the body.
- Allowed in the visible part: blank lines, the headings `## What this does`, `## How it works` and `## What I need from you`, and any line under one of those headings, except: another heading, a line starting with `**<label>:**`, a line starting with `|`, and a `<details>` line. Lines before the first allowed heading are outside the fold too, except lines starting with `> ` (a banner such as a staging-only note). Lines inside a fenced block are never flagged as outside the fold.
- Fenced block: from a line starting with three backticks or three tildes to the next line starting with the same marker; its size is the lines between the two fences.
- Existing check cases: every case the PR body check's tests hold today is kept; its sample body moves into the new shape, and only its expected line numbers and the Fix texts this spec changes are updated.
- The feature table and Open PRs checks read only the Details fold; a table or Open PRs line in the visible part is reported as outside the fold, not counted.
- Fix text, after "<body path>:<line>: ":
  - outside the fold: "\"<the line>\" shows outside the Details fold. Fix: move it into the <details><summary>Details</summary> fold; only What this does, How it works and What I need from you stay visible."
  - block too long: "pseudocode block has <n> lines, limit 12. Fix: cut it to 12 numbered plain-English steps or fewer."
  - side effect not asked (no line number, after "<body path>: "): "side effect on \"<feature>\" is not in What I need from you. Fix: name <feature> and its side effect in a question under ## What I need from you."
  - no Details fold (no line number, after "<body path>: "): "no <details><summary>Details</summary> fold. Fix: put everything except What this does, How it works and What I need from you in one <details><summary>Details</summary> fold."
- The existing Fix texts that say "under Merge danger" say "inside the Details fold" instead.

## Out of Scope

- Counting sentences in What this does, questions in What I need from you, pseudocode blocks, or caption lines: only the 12-line limit and what sits outside the fold are checked.
- Checking that the humanizer rules were applied.
- Checking the title.

## Manual check

1. Write a sample body by hand: the three visible sections, a 5-line pseudocode block under How it works, then one Details fold holding a one-row feature table and an Open PRs line. Run this worktree's PR body check on it and see it print nothing.
2. Move the Open PRs line above the fold and run it again: see that line's number with the "outside the Details fold" Fix, and exit 1.
3. Open this worktree's /pr skill and see the new draft shape and the humanizer step.
