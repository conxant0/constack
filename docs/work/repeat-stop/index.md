# A criterion that fails the final review again gets a decision, not another fix line: build index

Spec: docs/work/repeat-stop/spec.md
Branch: feature/repeat-stop
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | repeat-stop | none | done 01c7bd39 |
| P2 | final review and decision rules use the repeat check | P1 | done 756ff7fc |

## Open questions

- Q1: US-1.AC2 says a review with no `no` row exits 0 "whatever the index holds", but US-1.AC6 says an index with no Parts section exits 2: which wins for that pair? Answer: input checks run first: an unreadable index or review, or an index with no Parts section, exits 2 whatever the review grades; US-1.AC2's last case means a valid index with a Parts section, and its sentence and Manual check step 2 say so (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4, US-1.AC5, US-1.AC6; files: skills/direct/scripts/repeat-check, skills/direct/scripts/test/repeat-check-test.sh, skills/direct/scripts/test/repeat-check-breaker-test.sh
- P2: none (wording); files: skills/final-review/SKILL.md, skills/direct/references/decide.md

## Rulings
- 2026-12-04, Q1 (fable): US-1.AC2's last case (exit 0 whatever the index holds) against US-1.AC6 (no Parts section exits 2); reproduced: spec lines 19 and 23 contradict, 21 of 24 indexes have a Parts section; decided: input checks first, AC2's sentence and Manual check step 2 now name an index with a Parts section; why: preference 2, swapped arguments must exit 2 with the Fix, not 0 in silence
