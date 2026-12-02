# A passing review goes stale when a skill or prompt file changes

Status: approved
Branch: feature/review-md-filter
Base: origin/main
Date: 2026-12-03

## Problem

`wf check-review` treats every `.md` file as not product code. A commit that changes only a skill, a prompt or `CLAUDE.md` after a PASS leaves the review current, so /pr and afk-loop accept a review that never read the new instructions. In this repo most product code is `.md` files that agents load. The final review's own rule already says such files are product code; the check does not hold it.

## User stories

### US-1 An instruction file changed after the review makes the review stale

As the owner, I want `wf check-review` to count a `.md` file as product code unless it is plainly a document, so that a PASS cannot cover instructions it never read.

- US-1.AC1: Given a review with a verdict and a later commit that changes only one `.md` file that is not a document (cases: a skill's `SKILL.md`, a reference file inside a skill folder, `CLAUDE.md`, a `.md` file under `.claude/`), when `wf check-review` runs on the review, then it exits non-zero and prints the "changed since the Range end" line naming that file, with its `Fix:` saying to re-run /final-review.
- US-1.AC2: Given a review with a verdict and a later commit that changes only documents (cases: a file under `docs/`, `README.md`, `TODOS.md`, `DECISIONS.md`, `CHANGELOG.md`), when `wf check-review` runs on the review, then it prints no "changed since the Range end" line.

## Changes without a test

- wording: the final review's test-only delta rule names the same documents as the check: a `.md` file is product code unless it is under `docs/` or is named `README.md`, `TODOS.md`, `DECISIONS.md` or `CHANGELOG.md`.
- removal: the first sentence pair of the TODOS entry "wf check-review (wf:382) and `wf size`" is reworded to keep only what is still open (the `wf size` filter and the check that a `Carried from` line is true).

## Decisions

- Documents are a short fixed list (because "if unsure, it is product code" is the final review's rule): any path under `docs/`, and files named `README.md`, `TODOS.md`, `DECISIONS.md` or `CHANGELOG.md` in any folder. Every other `.md` file is product code. (owner has not confirmed this list; the pull request asks.)
- Boundaries: test files stay not product code, as today.
- Testing seams: `wf check-review` run on a review file in a scratch repo; its exit code and printed lines.
- The index uses the full suite command the earlier indexes in this repo use.
- Least code: change the one filter in `wf check-review`. No new subcommand, no setting.

## Out of Scope

- The `wf size` filter.
- A check that a `Carried from ...: no product code changed` line is true.
- A per-repo list of documents.
- Any change to when the final review runs a delta or a full review.
- Making an instruction file win over the document and test exemptions: a `.md` under `.claude/docs/`, a `README.md` inside a skill folder, or a `SKILL.md` or reference file in a skill folder named `docs`, `test`, `tests` or `fixtures` stays not product code, as at Base.

## Manual check

1. On a branch with a PASS review, commit a one-word change to a skill's `SKILL.md` and run `wf check-review` on the review: it prints the "changed since the Range end" line.
2. Commit a one-word change to `README.md` instead: it prints nothing.
