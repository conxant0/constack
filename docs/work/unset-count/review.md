# Clean lane prints how many variables it removed: final review

Verdict: PASS
Spec: docs/work/unset-count/spec.md
Range: 40cd139de99cc29ff51e6744678360c83ccf7e1f...b01890d6c385f18b5743adf3f19e62f0af763bad
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 2862907 | yes | Env file sets NEEDED and OTHER, private list names OTHER and EXTRA; asserts `unset=3` (fails at 4 without the de-duplication, at 2 without the private list) and that no `LANE` header names any of the three. |
| US-1.AC2 | 18e0898 (guard) | yes | At Base the empty case printed `unset=` with nothing after it; 0b5a906 (US-1.AC1 green, same part P1) made it `unset=0`. The guard's Mutation patch (`wc -l`, counts an empty list as 1) is a production change the AC forbids and the test fails on it. |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

Run with the branch's own `skills/direct/scripts/review-lanes` (the installed copy is the Base version, which prints names):

LANE full: PASS start=1796183690 end=1796183735
LANE clean: PASS start=1796183690 end=1796183735 unset=2

## Out of Scope

none

`## Changes without a test`: the wording line happened (skills/final-review/SKILL.md:29 now says the clean lane's `unset=` count says how many variables were removed and the header never names them).

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 5 changed files (skills/direct/scripts/review-lanes, its test, skills/final-review/SKILL.md, the spec and the index). Caller spot-checked: skills/final-review/SKILL.md:27 runs `review-lanes <index> <BASE>`, as the report says.

Safe because: no `LANE` header line prints a variable name; the clean header carries only the count of removed names after `unset=`. Proof: `bash scratchpad/sec/proof.sh skills/direct/scripts/review-lanes` (throwaway repo: `.env` sets SECRET_ALPHA and SECRET_BETA, `.env.local` sets SECRET_GAMMA, the private list names SECRET_BETA and SECRET_DELTA) -> `LANE clean: PASS ... unset=4`, no header contains `SECRET_`, `PROOF OK`.

## Behaviour

none

Coverage: the finder listed all 5 changed files and the states it considered in each.

### Notes

- skills/direct/scripts/review-lanes:92: the private clean-suite list has a CRLF line, a trailing space or a `# comment` line; the header counts every raw line (`unset=4`) while `env -u` removed only 1 (probe `scratchpad/behaviour/probe.sh listjunk`: branch `unset=4` with `OTHER=o` still set; Base shows the bad entries by name). Common: no (measured: 0 of 1 private lists on this machine have such lines). neither
- skills/final-review/SKILL.md:29: the clean lane fails where the full lane passed and `unset=0` (a test needs an ignored file not in `.worktreeinclude`); the new wording points the reviewer at removed variables when none were removed (probe `scratchpad/behaviour/probe.sh noenvfail`: `LANE clean: FAIL ... unset=0`, `FAILED tests/cfg.sh`). Common: no (measured: 0 of 16 review.md files with a clean lane show a clean FAIL with nothing removed). neither
- skills/direct/scripts/review-lanes:74: `git worktree add` fails, so no test ran, yet the header still reports `unset=N`; the body shows the `fatal:` line (probe `scratchpad/behaviour/probe.sh wtfail`: `LANE clean: FAIL ... unset=0`, `fatal: simulated`; Base prints the name list in the same spot). Common: no (measured: 0 of 16 review.md files with a clean lane show a `fatal:` body). older

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
