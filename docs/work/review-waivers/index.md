# The behaviour sort stops waiving bugs on empty evidence: build index

Spec: docs/work/review-waivers/spec.md
Branch: feature/review-waivers
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | review-waivers | none | done 9a0de034 |
| F01 | check-review sentence names only what it checks | none | done 19c96a1f |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/final-review/references/behaviour.md, skills/build/scripts/test/behaviour-pass-test.sh
- F01: US-1.AC4; files: skills/final-review/references/behaviour.md, skills/build/scripts/test/behaviour-pass-test.sh; fixes: review.md ## Behaviour, line 1 (behaviour.md:25 check-review sentence)

## Rulings
- 2026-12-01, P1 (direct): skills/build/scripts/test/behaviour-pass-test.sh may change: the pinned Sort Note line, to the new older rule (US-1.AC2)
- 2026-12-01, P1 (owner): skills/build/scripts/test/behaviour-pass-test.sh may change: the pinned Sort Finding line, to add the clause for an input the base cannot produce (US-1.AC3)
- 2026-12-01, P1 (afk): resumed an interrupted solo build; test(US-1.AC1): red (aeabee3) is kept, the build continues at US-1.AC1 green
- 2026-12-02, final-review (fable): behaviour finding behaviour.md:25, 'wf check-review fails any line that breaks this' overclaims the new counting rule; reproduced: overclaim.sh exits 0 on 'Common: no (measured: 0 of 47 reviews have Tries yet)'; decided: new US-1.AC4, reword the sentence to what check-review checks plus wording assertions, no checker change; why: the smaller change (pref 2), existing tests untouched (pref 3)

