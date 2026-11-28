# Behaviour note checks: build index

Spec: docs/work/behaviour-note-checks/spec.md
Branch: feature/behaviour-note-checks
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | behaviour-note-checks | none | done c06db910 |
| F01 | Carried-note Fix says to drop the marker after a re-run | none | done 1a59fda6 |
| F02 | AC2 test with a Range end behind HEAD | none | done f466046d |

## Open questions

none

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/build/scripts/wf, skills/build/scripts/test/check-review-warnings-test.sh, skills/final-review/references/behaviour.md, skills/final-review/assets/review-template.md

## Rulings
- 2026-11-28, P1 (direct): owner chose the loose count format, any "<n> of <m>" inside the measured brackets passes, so counts written in words (retro-log finding) are accepted
- 2026-11-28, P1 (direct): skills/build/scripts/test/check-review-warnings-test.sh may change: US-1.AC2 message says "reviewed commit" not "Range end", owner approved, because /pr treats "Range end" lines as a stale range
- 2026-11-28, P1 (direct): owner chose to fail a carried note whose cited file does not exist at its sha, since git diff reports a missing file as unchanged
- 2026-11-28, final-review (fable): index Test command line had a note after the command, so review-lanes could not run the suite; decided: remove the note by hand, Out of Scope line plus TODOS.md entry for wf check-plan; why: the smaller change (preference 2)
- 2026-11-28, final-review (fable): wording of the new AC for the carried-note Fix loop (wf:559); decided: US-1.AC4, keep the AC2 Fix sentence word for word and append one sentence telling the reviewer to drop the marker after a re-run; why: existing behaviour stays, the AC2 assertion is not edited (preference 3)
- 2026-11-29, final-review (fable): US-1.AC4 drop sentence quotes the marker in lowercase, so a capital-C note has no exact match; reproduced: exact replace rc=1, removing the marker as written rc=0; decided: Out of Scope line plus TODOS.md entry, no code change; why: the smaller change (preference 2), the check fails closed
