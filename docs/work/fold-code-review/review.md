# Fold /code-review's remaining checks into /final-review: final review

Verdict: FAIL
Spec: docs/work/fold-code-review/spec.md
Range: origin/main...6e1fbc6d89669dee928a52f4d6fbd6c2917f91ab
Mode: full
Date: 2026-11-29

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | bfbc8a7 | yes | Exact line, exit 0 flagged and clean; first-seen order and spelling also held by the AC2 cases (`isLoading`, `loading, error, saving, failed`) in the same test file |
| US-1.AC2 | 51297f4 | yes | All seven languages and the four-name file; fd2d7fb adds fold, `has` prefix, every marker and every mode word |
| US-1.AC3 | b30be18 | yes | Every quiet case with a flagged control beside it; 01a321a adds the skip list and the three-dot diff case |
| US-1.AC4 | ee4e82c | no | Mutation: mutations/US-1.AC4.diff; bash skills/build/scripts/test/state-machine-test.sh |
| US-2.AC1 | f09e4ae | yes | Phrase in Find item 1; item 5 and the Sort section pinned unchanged |
| US-2.AC2 | 74b6f25 | yes | Every phrase in items 2 and 3 |
| US-2.AC3 | a5bda0c | yes | Three tries and the drop rule in item 4; old "Drop any you cannot reproduce" banned |
| US-3.AC1 | 4f01235 | yes | Old large-branches claim banned; dated section must name every required item |

US-1.AC4: Logging only the first flagged file keeps the test green: the test never flags two files with `--log`, so "one line per flagged file" is unchecked. Also false at HEAD: a fix round that swaps the two flagged lines (same file, same names) writes a second log line (`src/app.tsx: error, busy`), because the log line keeps first-seen order and `wf warn-log` dedups by exact match; the test only moves the pair down, never reorders it (see Behaviour)

Wording check:

LANE wording: PASS start=1795961863 end=1795961863

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}` with `PYTEST_PYTHON=/home/lumbab/.local/share/constack/venv/bin/python3` (the default `python3` has no pytest): pass

LANE full: PASS start=1795961863 end=1795961938
LANE clean: PASS start=1795961863 end=1795961938 unset=[private],PUBLIC_BASE_URL

## Out of Scope

none. `wf scope` listed all 7 changed non-doc files as planned by no ticket; this index plans files under `## Parts` (P1, P2), and every listed file is named there, so the lines are a tool mismatch, not unplanned work. No Out of Scope line was built.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 9 changed files (state-machine with callers SKILL.md:36 and state-machine-test.sh:7, plus `wf warn-log` at wf:723-730; tests, docs, spec and index read). Spot-checked: skills/final-review/SKILL.md:36 runs `scripts/state-machine "$BASE" --log docs/work/<feature>`, and wf:730 writes with `printf '%s\n'` after a `grep -Fxq --` dedup, as reported.

Safe because: the base argument is checked by `git rev-parse -q --verify "<BASE>^{commit}"` before it reaches `git diff`, and diff paths and names reach stdout and the log only as quoted data, never run. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-fold-code-review/79d07eec-4476-4600-b9c9-9bea4dbb3514/scratchpad/sec/proof.sh` -> `option base: exit 2 out=ERROR state-machine: --output=... is not a commit. ...`; `OK: no file written by option base`; `OK: path not executed`; `log: state-machine final-review src/$(touch PWNED).ts: loading, failed`.

## Behaviour

- skills/build/scripts/state-machine:61 (names built at :53, deduped by exact line at skills/build/scripts/wf:730): a fix round swaps the order of the two flagged declarations in the same file; stdout looks right but check-warnings.log holds two lines for one finding (`src/app.tsx: busy, error` and `src/app.tsx: error, busy`), so the grader grades it twice and the log is never pruned. Money: no. Common: yes (measured: 1 of 1 swap-order fix rounds probed wrote a duplicate line). Base: the script does not exist at origin/main, so the reply differs. Probe: `S=<scratchpad>/behaviour bash p1-reorder.sh` -> `state-machine final-review src/app.tsx: busy, error` / `state-machine final-review src/app.tsx: error, busy`. This is the same failure as the US-1.AC4 row; fixed by F01, no new AC.

### Notes

- skills/build/scripts/state-machine:17: base is a real commit with no merge base with HEAD (shallow `--depth 1` clone or orphan branch); `git diff` fails on stderr, the pipeline hides it, and the script exits 0 with no output, the same reply as "nothing found". Common: no (measured: 0 of 1 review checkouts here lack a merge base with origin/main). neither
- skills/build/scripts/state-machine:44: a TS line that compares mode names and ends in an assignment (`if (loading === false && error === null) result = null;`) is flagged, because names left of the last single `=` count as declared. Common: no (measured: 0 of 47 tracked .sh/.sql files here compare a mode word with a single `=`). neither

## Verify

not run: no verify skill
Minutes: 0

## Check warnings

none

## Fix tickets

F01 state-machine logs one line per flagged file, stable under reorder: fixes US-1.AC4 (mutation row and the Behaviour finding).

## OPEN

none
