# Fold /code-review's remaining checks into /final-review: final review

Verdict: FAIL
Spec: docs/work/fold-code-review/spec.md
Range: origin/main...91d529c8b22d0d2ce9224cc07ff017479e18b06e
Mode: delta since 6e1fbc6d89669dee928a52f4d6fbd6c2917f91ab
Date: 2026-11-29

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | bfbc8a7 | yes | Re-judged (P1 file changed): F01 changes only the log line; the stdout test (exact line, exit 0 flagged and clean, first-seen order via the AC2 cases) is unchanged and green |
| US-1.AC2 | 51297f4 | yes | Re-judged (P1 file changed): tests unchanged; F01 adds no matching logic |
| US-1.AC3 | b30be18 | yes | Re-judged (P1 file changed): tests unchanged; F01 adds no matching logic |
| US-1.AC4 | 16556f8 | no | Mutation: mutations/US-1.AC4.diff; bash skills/build/scripts/test/state-machine-test.sh |
| US-2.AC1 | f09e4ae | yes | carried from 6e1fbc6 |
| US-2.AC2 | 74b6f25 | yes | carried from 6e1fbc6 |
| US-2.AC3 | a5bda0c | yes | carried from 6e1fbc6 |
| US-3.AC1 | 4f01235 | yes | carried from 6e1fbc6 |

US-1.AC4: guard 10e01e6 (two flagged files give two lines) and red 16556f8 (swapped pair gives one line) both kill their own mutations, but the reorder test only swaps a two-name pair. A sort that only orders the first two names (mutations/US-1.AC4.diff) keeps the whole suite green, and a fix round that reorders three flagged names (`saving, loading, error` to `loading, error, saving`) then writes two log lines for one file (measured: `src/a.ts: loading, saving, error` and `src/a.ts: error, loading, saving`). HEAD itself is correct for this case (insertion sort over every name); only the test is too narrow.

Wording check:

LANE wording: PASS start=1795965428 end=1795965428

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}` with `PYTEST_PYTHON=/home/lumbab/.local/share/constack/venv/bin/python3` (the default `python3` has no pytest): pass

LANE full: PASS start=1795965428 end=1795965503
LANE clean: PASS start=1795965428 end=1795965503 unset=[private],PUBLIC_BASE_URL

## Out of Scope

none. `wf scope` lists the same 5 files as last round (DECISIONS.md, behaviour-pass-test.sh, decisions-code-review-test.sh, final-review/SKILL.md, references/behaviour.md); all are planned under the index's `## Parts` (P2, P1), so the lines are a tool mismatch. The fix diff (6e1fbc6..HEAD) touches only state-machine and its test, both in F01's Files. No Out of Scope line was built.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 6 files in `git diff --stat 6e1fbc6...HEAD` (state-machine `flush()`, `added()` and the read loop, with callers skills/final-review/SKILL.md:36 and state-machine-test.sh:8,11, and callee `wf warn-log` at wf:723-730; test, index, ticket, mutation and review files read). Spot-checked: skills/final-review/SKILL.md:36 holds `state-machine "$BASE" --log docs/work/<feature>`, and wf:730 dedups with `grep -Fxq --` and writes with `printf '%s\n'`, as reported.

Safe because: the base argument is checked by `git rev-parse -q --verify "<BASE>^{commit}"` before it reaches `git diff`, and diff paths and names reach stdout and the log only as quoted data, never run (F01 does not change this; the new sorted field holds only `[A-Za-z0-9_]` tokens). Proof (previous command re-run at HEAD): `bash /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/79d07eec-4476-4600-b9c9-9bea4dbb3514/scratchpad/sec/proof.sh` -> `option base: exit 2 out=ERROR state-machine: --output=... is not a commit. ...`; `OK: no file written by option base`; `OK: path not executed`; `log: state-machine final-review src/$(touch PWNED).ts: failed, loading`.

## Behaviour

none

### Notes

- skills/build/scripts/state-machine:20: one file declares one mode name in two spellings (`is_loading` and `isLoading`) next to another mode field, and a fix round swaps the two spellings; the dedup keeps the first-seen spelling, so the log gains a second line for the same file and folded names (`src/api.ts: error, is_loading` and `src/api.ts: error, isLoading`). Probe: `bash /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/6c8bc46b-da8a-4593-8d51-6a9f613f158e/scratchpad/behaviour2/probe.sh` (P1). Common: no (measured: 0 of 47 tracked .sh/.sql/.ts/.py files declare one mode name in two spellings). neither
- skills/build/scripts/state-machine:35: a changed path git quotes (tab, `"` or backslash) is printed and logged mangled (`/src/a\tb.ts"`), and a quoted `.md` path escapes the docs skip and is flagged. Probe: same script (P3). Common: no (measured: 0 of 189 tracked paths hold a tab, quote or backslash). neither
- skills/build/scripts/state-machine:16: base is a real commit with no merge base with HEAD (orphan branch or shallow clone); `git diff` fails on stderr and the script exits 0 with no output, the same reply as "nothing found". Probe: orphan-branch repo in /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/6c8bc46b-da8a-4593-8d51-6a9f613f158e/scratchpad/notes -> `A: out=[] exit=0`. Common: no (measured: 0 of 1 review checkouts here lack a merge base with origin/main). neither
- skills/build/scripts/state-machine:56: a line that compares mode names and ends in an assignment (`if (loading === false && error === null) result = null;`) is flagged, because names left of the last single `=` count as declared. Probe: same folder -> `src/a.ts: loading, error. Fix: ...`. Common: no (measured: 0 of 47 tracked .sh/.sql/.ts/.py files hold a marker line that compares a mode word and assigns with a single `=`). neither

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix tickets

F02 state-machine reorder test covers three names: fixes US-1.AC4 (mutation row).

## OPEN

none
