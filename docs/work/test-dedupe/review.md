# Stop test helpers being copied between test files: final review

Verdict: PASS
Spec: docs/work/test-dedupe/spec.md
Range: origin/main...2499ac2611ac795e8ef9f4c16e448765c332aa82
Mode: delta since 006716471dec5bbead9b2115b4f1846ad573db3b
Date: 2026-12-01

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 0b88ca0 | yes | re-judged (test file changed in the delta): its assertions are unchanged; exact line, byte order of names and paths, three files, two names, moved file, re-indented line, TS prefixes, exit 0 |
| US-1.AC2 | a9e350b, 74e0db8 (guard) | yes | re-judged (test file changed in the delta): its assertions are unchanged; every case the AC lists, plus `const rows = (...).map(...)` |
| US-1.AC3 | 820e093 | yes | re-judged (test file changed in the delta): its assertions are unchanged; log after two runs is one line; SKILL.md steps 5b, 7 and 8 text; quality-reviewer line gone |
| US-1.AC4 | 4887605 (guard) | yes | re-judged (test file changed in the delta): its assertions are unchanged; no --log, missing --log dir, bad base, orphan base, wrong arguments, no changes |
| US-1.AC5 | 3a92ec6 | yes | exact line for the wrapped `pair` helper against its one-line copy, and no output for the wrapped non-arrow `const total = (` control |
| US-2.AC1 | d0fea8e | yes | both sentences checked inside /direct's per-AC test step; carried from 0067164 |
| US-2.AC2 | b4c8bc7 | yes | the exception sentence checked inside hard rule 3; carried from 0067164 |

LANE wording: PASS start=1796124143 end=1796124143

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796124143 end=1796124223
LANE clean: PASS start=1796124143 end=1796124223 unset=VENDOR_TOKEN,PUBLIC_BASE_URL

## Out of Scope

none. `wf scope` listed `skills/direct/scripts/test/test-reuse-test.sh`: it is the test for US-2.AC1 and US-2.AC2 (commits d0fea8e, b4c8bc7), missing from P1's `files:`; no Out of Scope line covers it. The F01 diff builds nothing an Out of Scope line excludes.

## Structure

`wf size`: none
`state-machine`: printed nothing.
`dup-test-helpers` (the branch's own step 5b): printed nothing.
none

## Security

Coverage: all 5 files changed in 0067164...HEAD (finder's `git diff --stat` matches). Caller spot-checked: `skills/final-review/SKILL.md:36` runs `dup-test-helpers "$BASE" --log docs/work/<feature>`. The change touches only the awk parser; the pending name comes from `name()` (identifier characters only) and leaves through the same quoted `wf warn-log` call. Finder: NO FINDINGS.

none

Safe because: file paths and names read from the diff are only printed or passed as one quoted argument to `wf warn-log`, and the script writes nothing but `<log>/check-warnings.log`. Proof (previous review's command re-run at HEAD; the fix does not change path handling): `bash /tmp/claude-1000/-home-lumbab-Developer-test-dedupe/69f5f522-216a-4123-8fdc-7ebd5e0c9332/scratchpad/sec-proof.sh` -> line printed with the paths literally, `exit=0`, `new files: ./feat/check-warnings.log`, `PWNED` and `PWNED2` do not exist, log holds `dup-test-helpers final-review tests/$(id>PWNED)/test_a.py, tests/;id>PWNED2;/test_b.py: reply`.

## Behaviour

none

### Notes

- `skills/build/scripts/dup-test-helpers:32`: a wrapped non-arrow `const msg = (` whose string holds an unclosed `(` leaves the parser waiting to the end of the hunk, so a one-line helper copied later in that hunk is missed (probe `bash /tmp/claude-1000/-home-lumbab-Developer-test-dedupe/47fc9185-756f-4f65-84eb-18e3f5ebd3c1/scratchpad/behaviour/p2-swallow.sh` -> `exit=0`, no line; 0067164 printed the `pair` line). Common: no (measured: 0 of 456 unique JS/TS test files). neither
- `skills/build/scripts/dup-test-helpers:29`: renaming or exporting an existing wrapped helper adds only its first line, the next hunk clears the wait, and the copy is missed (probe `bash /tmp/claude-1000/-home-lumbab-Developer-test-dedupe/47fc9185-756f-4f65-84eb-18e3f5ebd3c1/scratchpad/behaviour/p3-hunks.sh` -> `exit=0`, no line). Common: no (measured: 4 of 456 unique JS/TS test files hold a wrapped const helper at all). older
- `skills/build/scripts/dup-test-helpers:65`: a wrapped return type with `=>` on a later line than the closing paren, or a `)` inside a string default value, is not seen as an arrow (probe `bash /tmp/claude-1000/-home-lumbab-Developer-test-dedupe/47fc9185-756f-4f65-84eb-18e3f5ebd3c1/scratchpad/behaviour/p1-shapes.sh`, cases retwrap and strparen -> `exit=0`, no line). Common: no (measured: 0 of 4 wrapped const helpers in 456 unique JS/TS test files). older
- `skills/build/scripts/dup-test-helpers:23-26`: a test file whose path holds a space is skipped (git appends a tab to its `+++` line, so the `.py` match fails), and a copy there is missed (probe `bash /tmp/claude-1000/-home-lumbab-Developer-test-dedupe/69f5f522-216a-4123-8fdc-7ebd5e0c9332/scratchpad/behaviour/p1-spaces.sh` re-run at HEAD -> `exit=0`, no line). Common: no (measured: 0 of 3569 test paths in ~/Developer). older
- `skills/build/scripts/dup-test-helpers:48`: a column-0 call such as `functionUnderTest()` is read as `function UnderTest` and flagged (probe `bash /tmp/claude-1000/-home-lumbab-Developer-test-dedupe/69f5f522-216a-4123-8fdc-7ebd5e0c9332/scratchpad/behaviour/p5-col0-call.sh` re-run at HEAD -> `src/a.test.ts, src/b.test.ts: UnderTest. Fix: ...`). Common: no (measured: 0 of 456 unique JS/TS test files). older

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## OPEN

none
