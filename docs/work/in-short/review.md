# A short plain summary at the top of the final review: final review

Verdict: PASS
Spec: docs/work/in-short/spec.md
Range: origin/main...bc3ccaed0fdad73de564ae0a3e893e24a61a6dbc
Mode: full
Date: 2026-12-04

## In short

- Verdict: pass. Both criteria are tested, both test runs pass, and the security and behaviour checks found nothing to fix.
- Next: do the spec's three-step manual check, then open the pull request against origin/main.
- Worth a look: four rare edge cases in the new check, listed under Behaviour notes; none needs a fix now.

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 2e46c0b | yes | Tries: skills/direct/scripts/wf: word limit `nw > 25` read as `nw > 26` -> in-short-limits-test [26 words] and in-short-plain-lines-test [plain line, 26 words] failed; skills/direct/scripts/wf: In short rule matches only `/^- /` lines, so plain lines are not counted -> in-short-limits-test [plain line after three bullets] and in-short-plain-lines-test failed. Also caught: bullet limit read as 4, bare AC match dropped, count reported on the first bullet. |
| US-1.AC2 | e5aca15 | yes | Guard patch (flag a review with no In short section) -> in-short-optional-test failed; base wf passes the same test, so the criterion held before its part. Tries: skills/direct/scripts/wf: count check `nis > 3` made `nis >= 0` -> in-short-optional-test failed; skills/direct/scripts/wf: limits also run before the first section -> in-short-optional-test failed. |

## Full suite

The full suite passed both in this worktree and in a fresh checkout with no env file (run with PYTEST_PYTHON set to the constack venv's python3, per the index's ruling).

## Out of Scope

none. `wf scope` listed no unplanned file. The check does not test where In short sits, sets no minimum, flags only criterion IDs and backticks, and does not compare the bullets with the verdict.

Changes without a test: all four happened. The template has the In short section after the Date line; the note endings are "older than this branch" and "caused by this branch" in the template and the behaviour guide; the Full suite sentence is in SKILL.md step 2 and the template; CLAUDE.md ends with "## Writing for me" and its line, word for word.

## Structure

`wf size`: none
- skills/direct/scripts/test/in-short-plain-lines-test.sh:1: its temp repo setup and review helper copy skills/direct/scripts/test/in-short-limits-test.sh:1-25 line for line, apart from the test name; the smaller structure is four more check calls in the limits test and no plain-lines file. declined. Decided (fable): decline, no change; a refactor no criterion needs is declined, and each of the 9 test files in that folder builds its own review.

## Security

none

Coverage: the finder covered all 12 files in `git diff --name-only origin/main...HEAD` (wf check_review, SKILL.md, review-template.md, behaviour.md, CLAUDE.md, the three tests, the spec, index and breaker records). Spot-checked caller: skills/direct/scripts/afk-loop:106 runs `wf check-review` on a PASS review and passes the first printed line to notify; confirmed.

Safe because: check-review only reads the In short lines inside awk and prints counts, fixed text and an ID matched by a fixed pattern through a fixed printf format; no bullet text reaches a shell, eval or a file write. Proof: `bash /tmp/fr-grade.7gLd/sec/proof.sh` (an In short bullet holding `$(touch p1)`, a backticked `touch p2`, `%n%s%d` and `; touch p3`) -> exit=1, two lines naming US-1.AC2 and the backtick, then "SAFE: no bullet text ran, tree unchanged".

## Behaviour

none

### Notes

- skills/direct/scripts/wf:328: a "### " line inside In short is skipped by the older sub-heading rule, so it is neither counted as a bullet nor checked for words, criterion IDs or backticks; check-review passes it. Common: no (measured: 0 of 0 reviews with an In short section; normal path: the template asks for "- " bullets, and 0 of 26 reviews have a "### " line outside Behaviour and Verify). caused by this branch
- skills/direct/scripts/wf:327: a review with no In short section that quotes a "## In short" line inside a code block gets In short limit failures pointing into the code block. Common: no (measured: 0 of 0 reviews quoting an In short heading in a code block; normal path: a review quotes a sample review only when testing this check, and 0 of 26 reviews have any "## " line inside a code block). caused by this branch
- skills/direct/scripts/wf:333: an indented "  - " bullet or a "-" followed by a tab counts its dash as a word, so 25 words are reported as 26. Common: no (measured: 0 of 0 reviews with an In short section; normal path: the template asks for top-level "- " bullets, and 0 of 26 reviews have such a line anywhere). caused by this branch
- skills/direct/scripts/wf:327: a heading written "##  In short" with two spaces, or with a trailing tab, is not read as In short, so no limit runs on it. Common: no (measured: 0 of 0 reviews with an In short section; normal path: the template heading is "## In short", and 0 of 26 reviews have such a heading). caused by this branch

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix lines

none

## OPEN

none
