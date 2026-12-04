# Four fixes for a slow build day: build index

Spec: docs/work/build-speed-fixes/spec.md
Branch: feature/build-speed-fixes
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | lanes and quality reviewer wording | none | done e707239a |
| P2 | narrowed frontend runs and lane output | P1 | done a4bf972a |

## Open questions

none

## Parts

- P1: none (wording); files: skills/final-review/SKILL.md, skills/direct/references/quality-reviewer.md
- P2: US-1.AC1, US-1.AC2, US-1.AC3, US-2.AC1, US-2.AC2; files: skills/direct/scripts/check-red-green.sh, skills/direct/scripts/review-lanes, skills/direct/scripts/test/lib-frontend-fixture.sh, skills/direct/scripts/test/check-red-green-frontend-red-test.sh, skills/direct/scripts/test/check-red-green-frontend-guard-test.sh, skills/direct/scripts/test/check-red-green-frontend-fallback-test.sh, skills/direct/scripts/test/review-lanes-tail-test.sh, skills/direct/scripts/test/review-lanes-frontend-fail-test.sh

## Rulings
- 2026-12-04, P2 (afk): resumed after an interrupted breaker run; its uncommitted mutation of review-lanes and its partial result folder were discarded, and a fresh breaker runs from start 0ba3e28
- 2026-12-04, P2 (afk): the interrupted first breaker run had left two surviving patches: US-1.AC1 (.tsx/.jsx no longer frontend tests), which the fresh breaker found again and 4e1c14c now catches, and US-1.AC3 (frontend file pattern without its end anchor), which the fresh breaker did not retry; de65d421 adds a snapshot-file test that fails on it

