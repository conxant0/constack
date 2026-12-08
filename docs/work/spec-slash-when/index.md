# The spec checker flags a criterion whose When is a slash command running: build index

Spec: docs/work/spec-slash-when/spec.md
Branch: feature/spec-slash-when
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | spec-slash-when | none | done f87c1aba |
| F01 | A slash command inside the Given is not read as the When | none | done aabd3a50 |
| F02 | A path in the When is not read as a slash command | F01 | done 116ded07 |
| F03 | The wording and removal lines read the When as before this change | none | done 9c29e467 |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2; files: skills/direct/scripts/wf, skills/direct/scripts/test/slash-when-test.sh
- F01: US-1.AC3; files: skills/direct/scripts/wf, skills/direct/scripts/test/slash-when-test.sh; fixes: review.md Behaviour line 1 (wf:146)
- F02: US-1.AC4; files: skills/direct/scripts/wf, skills/direct/scripts/test/slash-when-test.sh; fixes: review.md Behaviour line 2 (wf:153)
- F03: US-1.AC5; files: skills/direct/scripts/wf, skills/direct/scripts/test/slash-when-test.sh; fixes: review.md Behaviour line 3 (wf:146)

## Rulings
- 2026-12-08, final-review (fable): Behaviour wf:146, a slash command quoted or described in the Given is read as the When; decided: new US-1.AC3 covering a quoted and an unquoted Given, and US-1.AC1's quoted Whens put in backticks so the spec passes the branch checker; why: the smaller change that still keeps the story's promise (preference 2)
- 2026-12-08, final-review (fable): Behaviour wf:153, a path in the When (~/bin, --dir=/tmp, runs /usr/bin/env) is flagged; decided: new US-1.AC4 for those three, plus an Out of Scope line and TODOS.md entry for a lone /name such as /login or /health; why: those three break the spec's own definition of a slash command, the lone /name fits it (preference 2)
- 2026-12-08, F01 (final-review): skills/direct/scripts/test/slash-when-test.sh may change: add the US-1.AC3 case
- 2026-12-08, F02 (final-review): skills/direct/scripts/test/slash-when-test.sh may change: add the US-1.AC4 case
- 2026-12-08, final-review (fable): Behaviour wf:156, a When holding a slash command that is not its actor is flagged; decided: Out of Scope line plus TODOS.md entry, backticks clear it; why: an edge case found in review that 0 of 9 specs hit, and a start-only match would miss real slash-command Whens (preference 2)
- 2026-12-08, final-review (fable): Behaviour wf:146, a slash command in the Given is read as the When when the real When does not start with ', when'; decided: Out of Scope line plus TODOS.md entry, backticks clear it; why: US-1.AC3 still holds and 0 of 9 specs hit it (preference 2)
- 2026-12-08, final-review (fable): Behaviour wf:146, the new When reading changed the existing wording and removal lines; decided: new US-1.AC5, those lines read the When and Then from the first 'when' again; why: existing behaviour stays (preference 3)
- 2026-12-08, F03 (final-review): skills/direct/scripts/test/slash-when-test.sh may change: add the US-1.AC5 case
