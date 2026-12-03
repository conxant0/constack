# review-lanes refuses a Test command line with extra text: final review

Verdict: PASS
Spec: docs/work/test-command-line/spec.md
Range: origin/main...f007810496438bab9b76f77b72a0e3d4947b5f65
Mode: full
Date: 2026-12-03

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 677f748 | yes | Tries: skills/direct/scripts/review-lanes: text after the last backtick instead of the second (`${after##*...}`) -> review-lanes-trailing-backtick-test; skills/direct/scripts/review-lanes: `exit 2` dropped after the message -> review-lanes-trailing-text-test and review-lanes-trailing-backtick-test; skills/direct/scripts/review-lanes: check skipped when the note holds a backtick -> review-lanes-trailing-backtick-test |

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}`: pass

LANE full: PASS start=1796233610 end=1796233653
LANE clean: PASS start=1796233610 end=1796233653 unset=2

## Out of Scope

none

`wf scope`: no lines. Changes without a test: the TODOS entry is removed (TODOS.md, commit bc1cb62).

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 8 files of `git diff --name-only origin/main...HEAD` (1 source file, 2 test files, 5 docs). Spot-check: skills/direct/scripts/review-lanes:74 runs `bash -c "$cmd"` as the report says, and skills/final-review/SKILL.md:28 calls review-lanes as the report says.

Safe because: a Test command line with text after the closing backtick exits before any of that line reaches `bash -c`. Proof: `/tmp/tmp.FDDP0HWJR5/proof.sh skills/direct/scripts/review-lanes` (index line ``Test command: `true` ; touch <tmp>/pwned``) -> `exit=2 lines=1 note_ran=no`; the same script on origin/main's review-lanes -> `exit=0 lines=2 note_ran=yes`.

## Behaviour

none

### Notes

- skills/direct/scripts/review-lanes:14, a command wrapped in double backticks with nothing after it is refused with the "text after the closing backtick" line (origin/main ran it), Common: no (measured: 0 of 22 docs/work/*/index.md Test command lines start with two backticks), neither
- skills/direct/scripts/review-lanes:14, a command holding backticks inside its backticks is refused with the same line (origin/main stripped them and ran a different command), Common: no (measured: 0 of 22 docs/work/*/index.md Test command lines hold a third backtick), neither
- skills/direct/scripts/review-lanes:14, a line ending in a carriage return passes the check and both lanes fail with `bash: run.sh: No such file or directory`, Common: no (measured: 0 of 22 docs/work/*/index.md Test command lines end in a carriage return), older

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
