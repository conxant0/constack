# A short plain summary at the top of the final review

Status: approved
Branch: feature/in-short
Base: origin/main
Date: 2026-12-04

## Problem

The owner reads the final review alone and cannot ask what a line meant. Today the review opens with the criteria table, raw suite output and codes such as older and neither, so the verdict and the next step take work to find.

## User stories

### US-1 A short summary that stays short

As the owner reading a final review, I want a few plain lines at the top saying the verdict, my next step and anything worth a look, so that I know what to do without decoding the rest.

- US-1.AC1: Given a review whose In short section breaks one limit, with one case each for four bullets, a plain line added after three bullets, a bullet of 26 words, a bullet naming US-1.AC2, a bullet naming a bare AC2, and a bullet holding a backtick, when check-review runs on it, then it prints the review's path, the number of the line that breaks the limit and the Fix text the Decisions give for that limit, and exits 1; a section of three bullets of exactly 25 words each, with no criterion ID and no backtick, adds no line to what it prints.
- US-1.AC2: Given a review with no In short section that check-review passes today, when check-review runs on it, then it still prints nothing and exits 0.

## Changes without a test

- wording: the review template has an In short section right after its header lines, asking for at most 3 bullets of at most 25 words each: the verdict in plain words, what the owner does next, and anything worth a look, with no criterion IDs and no backticks.
- wording: a behaviour note ends in "caused by this branch" or "older than this branch" where it used to end in the codes neither and older, in the review template and in the guide that sorts behaviour bugs. Each keeps its meaning: "older than this branch" only when the base can produce the note's input and gives the same reply to it.
- wording: the Full suite section, in the final review's steps and in the review template, says in one plain sentence whether the suite passed, and copies the raw LANE lines only for a lane that fails.
- wording: the final review's step 7 tells the agent to write the In short section from the Verdict line as it stands after the mutation check, and to rewrite it whenever step 8 changes the Verdict line.
- wording: the project's CLAUDE.md gains, word for word, the heading "## Writing for me" and under it the line "- I cannot ask what you meant. In specs, reviews, PRs and replies: one name for each thing, explain or drop any internal term or raw tool line, and say first what I should do."

## Decisions

- Testing seams: the check-review command run on a review file in a throwaway git repo, reading what it prints and its exit code.
- Words: a word is a run of non-space characters; the "- " that starts a bullet is not a word.
- Lines: every non-blank line in the In short section counts as a bullet, whether or not it starts with "- ", so plain text cannot skip the limits.
- Criterion IDs: US-<n>.AC<m>, with or without a letter after it (AC7b), and a bare AC<m> standing as its own word.
- Line numbers: too many bullets is reported on the fourth one; every other limit on the line that breaks it.
- Fix text, after "<review path>:<line>: ":
  - too many bullets: "In short has <n> bullets, limit 3. Fix: keep the verdict, the owner's next step and one thing worth a look, and delete the rest."
  - too many words: "In short bullet has <n> words, limit 25. Fix: cut this bullet to 25 words or fewer."
  - a criterion ID: "In short bullet names <id>. Fix: say in plain words what that criterion covers, without its ID."
  - a backtick: "In short bullet has a backtick. Fix: write the command or name as plain text, without backticks."
- Placement: the new CLAUDE.md section goes at the end of the file (because nothing in the task places it elsewhere).

## Out of Scope

- Where the In short section sits: the check reads it wherever it is and does not check that it comes right after the header lines.
- A minimum: an In short section with no bullets passes.
- Other internal terms: fix line IDs (F01), a story ID on its own (US-1) and other codes are not flagged; only criterion IDs and backticks.
- Checking that the In short bullets agree with the verdict or the rest of the review.

## Manual check

1. Write a sample review beside the spec: Verdict PASS, a Range that ends at the branch's current commit, a row for each criterion, Fix lines and OPEN both none, and an In short section after the Date line with four short bullets. Run this worktree's wf check-review on it and see a line naming the fourth bullet's line number with a Fix, and exit 1. An old review copied from another feature fails for other reasons: its Range no longer matches the branch.
2. Cut it to three plain bullets of 25 words or fewer, with no criterion ID and no backtick; run it again and see it pass.
3. Open the review template and see the In short section after the Date line, the plain Full suite sentence and the new note endings.
