# Shorter tests: build index

Spec: docs/work/shorter-tests/spec.md
Branch: feature/shorter-tests
Base: origin/main
Test command: test/run-all.sh python3

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | shorter-tests | none | done c774b649 |
| P2 | wording | P1 | done cc56a080 |
| F01 | other subjects ending fix per review | none | done f0f1a565 |
| F02 | more skip markers in fix per review | F01 | done 14a85586 |
| F03 | old blocks reindented or renamed | none | done b2f6094e |
| F04 | test paths holding a space | F03 | done acf2affd |
| F05 | vi.mock calls not counted | F01, F02, F03, F04 | done 65d5a7ae |
| F06 | fix per review subject with a prefix | none | todo |
| F07 | old block in a changed file | none | todo |
| F08 | blank line inside a vi.mock call | F07 | todo |
| F09 | ruling naming several files | F06 | todo |
| F10 | test files renamed with edits | F08 | todo |
| F11 | vi.mock call ends at an unchanged line | F10 | todo |

## Open questions

- Q1: The spec's Decisions say import lines "never count toward a run". Does an import line between copied lines end the run (as a blank line does), or is it skipped so the lines on both sides join into one run? Answer: it ends the run, as a blank line does (fable)
- Q2: US-2.AC1 says a run longer than 6 lines prints one line with its full length. When the same lines are shared by different sets of files (lines 1-6 in a, b and c; lines 1-8 in a and b only), what does the check print? Answer: one line per run and all files holding that whole run, the run as long as it can be in all of them: `a, b: 8 ...` and `a, b, c: 6 ...` (fable)
- Q3: US-2.AC1 says lines match "after spaces at both ends are dropped". Are tabs dropped too? Answer: yes, spaces and tabs; a line of only spaces and tabs is blank (fable)

## Parts

- P1: US-1.AC1, US-2.AC1, US-2.AC2, US-2.AC3; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/check-red-green-fix-per-review-test.sh, skills/direct/scripts/test/dup-test-blocks-test.sh
- P2: none (wording); files: skills/final-review/SKILL.md, skills/direct/SKILL.md, CLAUDE.md, skills/spec/SKILL.md, DECISIONS.md
- F01: US-1.AC1; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-fix-per-review-test.sh; fixes: review.md Acceptance criteria US-1.AC1
- F02: US-1.AC2; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-fix-per-review-test.sh; fixes: review.md Behaviour line 1
- F03: US-2.AC4; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-test.sh; fixes: review.md Behaviour lines 2 and 3
- F04: US-2.AC5; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-test.sh; fixes: review.md Behaviour line 4
- F05: US-2.AC6; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-test.sh; fixes: review.md Out of Scope line 1
- F06: US-1.AC1; files: skills/direct/scripts/test/check-red-green-fix-per-review-test.sh; fixes: review.md Acceptance criteria US-1.AC1
- F07: US-2.AC4; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-test.sh; fixes: review.md Acceptance criteria US-2.AC4
- F08: US-2.AC6; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-vi-mock-test.sh; fixes: review.md Acceptance criteria US-2.AC6
- F09: US-2.AC7; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/test/check-red-green-fix-per-review-test.sh; fixes: review.md Behaviour line 1
- F10: US-2.AC8; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-test.sh; fixes: review.md Behaviour line 2
- F11: US-2.AC9; files: skills/direct/scripts/dup-test-blocks, skills/direct/scripts/test/dup-test-blocks-vi-mock-test.sh; fixes: review.md Behaviour line 3

## Rulings
- 2026-12-08, Q1 (fable): import line between copied lines; reproduced: spec read, both readings pass AC2; decided: an import line ends the run like a blank line, AC2 gains that case; why: smaller change
- 2026-12-08, Q2 (fable): runs shared by different file sets; reproduced: python probe, 6-line-window merge prints 7 for an 8-line shared run; decided: longest run per file set, AC1 gains the example; why: keeps AC1's full-length wording true
- 2026-12-08, Q3 (fable): tabs at line ends; reproduced: dup-test-helpers reads a tab as a space; decided: spaces and tabs are dropped, a whitespace-only line is blank; why: existing behaviour stays
- 2026-12-08, final-review (fable): fix per review commit switching a test off with an unlisted marker; decided: new AC US-1.AC2, a closed list of more markers plus a reused def test_ name; why: the smaller change, the AC is required
- 2026-12-08, final-review (fable): old block reindented or file renamed flagged as copied; decided: new AC US-2.AC4, a run a file held at the base does not count for it, an unchanged rename counts as the old file; why: the smaller change that keeps US-2's promise
- 2026-12-08, final-review (fable): test paths holding a space never read; decided: new AC US-2.AC5; why: existing behaviour stays, US-2.AC1 and its tests unchanged
- 2026-12-08, final-review (fable): copied vi.mock calls flagged though Out of Scope; decided: new AC US-2.AC6, vi.mock calls skipped by text and end a run; why: the story's promise holds, the printed Fix cannot be built for vi.mock
- 2026-12-08, F01 (final-review): skills/direct/scripts/test/check-red-green-fix-per-review-test.sh may change: add a case for subject feat(US-1.AC1): fix per review
- 2026-12-08, F02 (final-review): skills/direct/scripts/test/check-red-green-fix-per-review-test.sh may change: add cases for US-1.AC2's markers
- 2026-12-08, F03 (final-review): skills/direct/scripts/test/dup-test-blocks-test.sh may change: add cases for its AC
- 2026-12-08, F04 (final-review): skills/direct/scripts/test/dup-test-blocks-test.sh may change: add cases for its AC
- 2026-12-08, F05 (final-review): skills/direct/scripts/test/dup-test-blocks-test.sh may change: add cases for its AC
- 2026-12-08, US-2.AC6 (fable): copied vi.mock calls flagged though Out of Scope; decided: new AC US-2.AC6 as its own last part F05; spec commit 6f4c4b3
- 2026-12-08, spec-gate (fable): gate refused spec lines 28 and 30 (US-2.AC4, US-2.AC6) for file paths; reproduced: wf gate printed rule 4 on both lines; decided: reword both in US-2.AC1's style, same values, cases and printed output; why: the smaller change
- 2026-12-08, F01 (afk): resumed with guard 586e1b5 already built; start for the fix-line check is ca2497d (the F01 doing commit), not HEAD
- 2026-12-08, US-1.AC1 (fable): repeat, chose: tighten; step: Manual check step 2; why: dropping the subject pattern's ^ is a slip a builder can make by accident and the check's printed line and exit code show it
- 2026-12-08, final-review (fable): ruling naming two files with a comma covers neither; reproduced: p1b probe, two FAIL frozen lines, exit 1; decided: new AC US-2.AC7, the ruling lookup reads a comma-joined list; why: existing behaviour stays
- 2026-12-08, final-review (fable): test files renamed with edits flagged as copies; reproduced: p6 probe, R080 renames printed as 6 copied lines; decided: new AC US-2.AC8, git's default rename detection; why: existing behaviour stays
- 2026-12-08, final-review (fable): vi.mock call left open across an unchanged line swallows a copied block; reproduced: p4 probe printed nothing; decided: new AC US-2.AC9, an open call ends at the first line the branch did not add; why: existing behaviour stays
- 2026-12-08, F06 (final-review): skills/direct/scripts/test/check-red-green-fix-per-review-test.sh may change: add the subject chore: test(US-1.AC1): fix per review to the refused subjects
- 2026-12-08, F07 (final-review): skills/direct/scripts/test/dup-test-blocks-test.sh may change: add the US-2.AC4 case where a.test.ts also gains one other line
- 2026-12-08, F08 (final-review): skills/direct/scripts/test/dup-test-blocks-vi-mock-test.sh may change: add the US-2.AC6 case with a blank line inside the vi.mock call
- 2026-12-08, F09 (final-review): skills/direct/scripts/test/check-red-green-fix-per-review-test.sh may change: add cases for US-2.AC7
- 2026-12-08, F10 (final-review): skills/direct/scripts/test/dup-test-blocks-test.sh may change: add cases for US-2.AC8
- 2026-12-08, F11 (final-review): skills/direct/scripts/test/dup-test-blocks-vi-mock-test.sh may change: add cases for US-2.AC9

