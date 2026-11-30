# Fold /code-review's remaining checks into /final-review: final review

Verdict: PASS
Spec: docs/work/fold-code-review/spec.md
Range: origin/main...fe2cec6df220558f3354a4fe7a272e952ec42388
Mode: delta since de32aa089b6f0d78bdc8c618eb173ec189f68773
Date: 2026-11-30

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3b9f0ea | yes | Re-judged (its test file changed): F02 only adds an AC4 block; the AC1 stdout test is unchanged and green |
| US-1.AC2 | f4db7fe | yes | Re-judged (its test file changed): tests unchanged; no production change in de32aa0..HEAD |
| US-1.AC3 | 681e2f6 | yes | Re-judged (its test file changed): tests unchanged; no production change in de32aa0..HEAD |
| US-1.AC4 | b94c08a | yes | Guard 3d57476 (three names reordered in a fix round leave one log line) kills mutations/US-1.AC4.diff: applied at HEAD, state-machine-test.sh prints `FAIL state-machine-test: AC4 three names reordered re-run` with two log lines; guards cac26c1 and red b94c08a still cover the two-file and swapped-pair cases |
| US-2.AC1 | 06347bd | yes | carried from de32aa0 |
| US-2.AC2 | 9651615 | yes | carried from de32aa0 |
| US-2.AC3 | f24564e | yes | carried from de32aa0 |
| US-3.AC1 | 91819ad | yes | carried from de32aa0 |

Wording check:

LANE wording: PASS start=1795972246 end=1795972246

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}` with `PYTEST_PYTHON=/home/lumbab/.local/share/constack/venv/bin/python3` (the default `python3` has no pytest): pass

LANE full: PASS start=1795972246 end=1795972322
LANE clean: PASS start=1795972246 end=1795972322 unset=[private],PUBLIC_BASE_URL

## Out of Scope

none. `wf scope` lists the same 5 files as last round (DECISIONS.md, behaviour-pass-test.sh, decisions-code-review-test.sh, final-review/SKILL.md, references/behaviour.md); all are planned under the index's `## Parts` (P2, P1), so the lines are a tool mismatch. The fix diff (de32aa0..HEAD) touches only state-machine-test.sh (in F02's Files) and docs. No Out of Scope line was built.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 5 files in `git diff --stat de32aa0...HEAD` (index.md, mutations/US-1.AC4.diff, review.md, the F02 ticket, state-machine-test.sh); no production function changed, so no callers to check. Spot-checked: skills/build/scripts/test/state-machine-test.sh:10-11 define `mk` and `run` as reported (throwaway repo, runs `$sm` inside it).

Safe because: the base argument is checked by `git rev-parse -q --verify "<BASE>^{commit}"` before it reaches `git diff`, and diff paths and names reach stdout and the log only as quoted data, never run (the fix diff does not change this). Proof (previous command re-run at HEAD): `bash /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/79d07eec-4476-4600-b9c9-9bea4dbb3514/scratchpad/sec/proof.sh` -> `option base: exit 2 out=ERROR state-machine: --output=... is not a commit. ...`; `OK: no file written by option base`; `OK: path not executed`; `log: state-machine final-review src/$(touch PWNED).ts: failed, loading`.

## Behaviour

none

### Notes

- skills/build/scripts/state-machine:20: one file declares one mode name in two spellings (`is_loading` and `isLoading`) next to another mode field, and a fix round swaps the two spellings; the dedup keeps the first-seen spelling, so the log gains a second line for the same file and folded names (`src/api.ts: error, is_loading` and `src/api.ts: error, isLoading`). Probe: `bash /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/6c8bc46b-da8a-4593-8d51-6a9f613f158e/scratchpad/behaviour2/probe.sh` (P1). Common: no (measured: 0 of 47 tracked .sh/.sql/.ts/.py files declare one mode name in two spellings). neither carried from de32aa0
- skills/build/scripts/state-machine:35: a changed path git quotes (tab, `"` or backslash) is printed and logged mangled (`/src/a\tb.ts"`), and a quoted `.md` path escapes the docs skip and is flagged. Probe: same script (P3). Common: no (measured: 0 of 189 tracked paths hold a tab, quote or backslash). neither carried from de32aa0
- skills/build/scripts/state-machine:16: base is a real commit with no merge base with HEAD (orphan branch or shallow clone); `git diff` fails on stderr and the script exits 0 with no output, the same reply as "nothing found". Probe: orphan-branch repo in /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/6c8bc46b-da8a-4593-8d51-6a9f613f158e/scratchpad/notes -> `A: out=[] exit=0`. Common: no (measured: 0 of 1 review checkouts here lack a merge base with origin/main). neither carried from de32aa0
- skills/build/scripts/state-machine:56: a line that compares mode names and ends in an assignment (`if (loading === false && error === null) result = null;`) is flagged, because names left of the last single `=` count as declared. Probe: same folder -> `src/a.ts: loading, error. Fix: ...`. Common: no (measured: 0 of 47 tracked .sh/.sql/.ts/.py files hold a marker line that compares a mode word and assigns with a single `=`). neither carried from de32aa0

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix tickets

none

## OPEN

none
