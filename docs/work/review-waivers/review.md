# The behaviour sort stops waiving bugs on empty evidence: final review

Verdict: FAIL
Spec: docs/work/review-waivers/spec.md
Range: origin/main...f2b1a7bbaa39d81c12fc20d9d104a205312ad014
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | aeabee3 | yes | `sort_need` greps the Sort section for the four AC1 phrases (no evidence, rows that can hold it incl. this review's own, normal path, the `0 of 0` form); removing any one prints FAIL and Fix |
| US-1.AC2 | c09c897 | yes | the pinned Sort Note line changed to the new `older` rule, plus two `sort_need` phrases; any edit to the rule fails the pin |
| US-1.AC3 | c326a9c | yes | the pinned Sort Finding line carries the clause that a `Base:` which cannot produce the input gives a different reply, plus one `sort_need` phrase |

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}`: pass

First run, with no `PYTEST_PYTHON` set: this machine's `python3` has no pytest, so both lanes stopped at run-all's pytest check before running any test.

```
LANE full: FAIL start=1796142420 end=1796142420
  FAIL run-all: python3 has no pytest. Fix: pass a python that has pytest as the first argument, e.g. test/run-all.sh <venv>/bin/python3.
LANE clean: FAIL start=1796142420 end=1796142420 unset=<db token>,PUBLIC_BASE_URL
  FAIL run-all: python3 has no pytest. Fix: pass a python that has pytest as the first argument, e.g. test/run-all.sh <venv>/bin/python3.
LANE wording: PASS start=1796142420 end=1796142420
```

Second run, `PYTEST_PYTHON` set to a scratch venv with pytest 9.2.0 (applying that Fix):

```
LANE full: PASS start=1796142448 end=1796142554
LANE clean: PASS start=1796142448 end=1796142554 unset=<db token>,PUBLIC_BASE_URL
LANE wording: PASS start=1796142448 end=1796142448
```

## Out of Scope

none. `wf scope` printed nothing. The diff changes only the Sort section of `skills/final-review/references/behaviour.md`: the Find questions (money, common), the 5-bug cap and `wf check-review` are unchanged, and no other skill text changed.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 4 changed files (`docs/work/review-waivers/index.md`, `docs/work/review-waivers/spec.md`, `skills/build/scripts/test/behaviour-pass-test.sh`, `skills/final-review/references/behaviour.md`), matching `git diff --name-only origin/main...HEAD`, and reported NO FINDINGS. Caller spot-checked: `skills/build/scripts/wf:308` (`check-review`), whose `Common:` regex `measured: [^)]*[0-9]+ of [0-9]+` accepts the new `measured: 0 of 0 <what>; normal path: <reason>` form, as the finder said.

Safe because: the only new executable code is in the wording test, which reads `behaviour.md` as data through fixed-string `grep -qF` and `awk`, so shell text inside that file is never run. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/38cef98f-fd8a-40d3-9f77-ee7cee988c1d/scratchpad/proof.sh` (runs the real test against a copy of `behaviour.md` with `$(touch …)`, backtick and `; touch …;` text appended) -> `OK behaviour-pass-test`, `test exit 0`, `files created by injected text: 0`.

## Behaviour

- skills/final-review/references/behaviour.md:25: the Common paragraph ends "`wf check-review` fails any line that breaks this", which now also covers the new counting rule, but `wf check-review` only checks that a measured count is present and that a carried-over note names a real file and commit; the reviewer gets a clean exit 0 on a note whose count is over rows that cannot hold the changed behaviour and reads it as checked; money no; Common: yes (measured: 1 of 1 reviews sorted under the new rule, this one: its first draft wrote a Note counting 0 of 112 past Behaviour lines written before the rule existed, `wf check-review` exited 0 and it was committed as PASS); at `Base:` the paragraph has no counting rule (`git show origin/main:skills/final-review/references/behaviour.md | grep -c 'no evidence'` -> `0`), so the sentence was true there: different reply. Probe: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/38cef98f-fd8a-40d3-9f77-ee7cee988c1d/scratchpad/behaviour/overclaim.sh skills/build/scripts/wf` -> `exit 0 (fresh yes-proof note)`, `exit 0 (carried yes-proof note, file unchanged)` for `Common: no (measured: 0 of 47 reviews have Tries yet); older`. New AC US-1.AC4 (F01). Decided (fable): reword the sentence to name what `wf check-review` checks and say the reviewer checks the counted rows; add wording assertions; no checker change (Out of Scope).

### Notes

- skills/final-review/references/behaviour.md:25: on a delta run, a note labelled `older` under the old meaning is copied unchanged from the previous review while its file is unchanged, so it is never re-sorted under the new rule; money no; Common: no (measured: 1 of 28 unique past `older` notes is money or common yes, direct-parts `wf:407`, and the base produces its input so it stays `older`); neither

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

F01 check-review sentence names only what it checks: fixes US-1.AC4 (## Behaviour, behaviour.md:25)

## OPEN

none
