# Fold /code-review's remaining checks into /final-review: build index

Spec: docs/work/fold-code-review/spec.md
Branch: feature/fold-code-review
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | state-machine check in the final review | none | done cdb173a2 |
| P2 | behaviour pass additions and decision log | none | done 3be06ab7 |
| F01 | state-machine logs one line per flagged file, stable under reorder | none | done 65087138 |
| F02 | state-machine reorder test covers three names | none | done faf813dc |

## Open questions

- Q1: The spec names a "state-machine check" run "on a branch" (US-1.AC1) and says the final review records its lines "with the existing warning-log writer" (Decisions, Log line), but not its command line: what does it take, which diff does it read, and what does it do on a bad base ref? Answer: `skills/build/scripts/state-machine <BASE> [--log <feature-dir>]`, run in the current repo, reads lines added in `git diff <BASE>...HEAD`; stdout is the AC1 lines, exit 0 flagged or not; `--log` calls the sibling `wf warn-log <feature-dir> state-machine final-review "<path>: <names>"` once per flagged file (the stdout line cut before `. Fix:`); wrong arguments, a base `git rev-parse -q --verify "<BASE>^{commit}"` rejects, no git repo, or a missing `--log` dir: one line `ERROR state-machine: <what>. Fix: <how>`, exit 2, nothing logged; SKILL.md step 5b passes the index's Base on delta runs too, and says so (fable)
- Q2: US-1 and Decisions say a name counts when "declared next to a marker on an added line". Does a line that only uses or compares fields count (`if (loading === false && error === null)`), or only lines that declare, assign or type a field? Answer: only declare, assign or type: a name counts when, on an added line holding a whole-word marker, it is followed by `:`, sits left of a single `=` (not `==`, `===`, `!=`, `<=`, `>=`, `=>`), is directly followed by a marker type (`loading bool`) or directly preceded by one (`bool loading`, `private boolean loading;`); a line that only reads or compares names counts nothing (fable)
- Q3: Decisions say names compare "without case and underscores", and each mode word may carry an `is`/`has` prefix. Are `loading` and `isLoading` added in one file one name or two? Answer: two names; the `is`/`has` prefix is not folded, so the file is flagged as `<path>: loading, isLoading. Fix: ...` and the grader marks it false alarm if it is one field (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3, US-1.AC4; files: skills/build/scripts/state-machine, skills/build/scripts/test/state-machine-test.sh, skills/final-review/SKILL.md
- P2: US-2.AC1, US-2.AC2, US-2.AC3, US-3.AC1; files: skills/final-review/references/behaviour.md, DECISIONS.md, skills/build/scripts/test/behaviour-pass-test.sh, skills/build/scripts/test/decisions-code-review-test.sh

## Rulings
- 2026-11-29, Q1 (fable): state-machine command line; reproduced: three-dot diff avoids lines base dropped, warn-log dedups exact lines; decided: state-machine <BASE> [--log <feature-dir>], ERROR...Fix exit 2; why: repo rule (Fix on every check), smaller change
- 2026-11-29, Q2 (fable): read/compare lines count?; reproduced: prototype awk matcher; decided: only declare/assign/type lines count, AC3 wording extended; why: smaller change
- 2026-11-29, Q3 (fable): loading vs isLoading; reproduced: spec folds only case and underscores; decided: two names; why: smaller change
- 2026-11-29, quality review (direct): 5 test-strength findings on P1 (underscore fold, has prefix, skip list, three-dot diff, marker and mode words); fixed with test-only commits, re-review pass
- 2026-11-29, F01 amends Q1 for the check-warnings log line only: state-machine logs the flagged names sorted by their folded form (lowercase, underscores dropped), so a fix round that reorders the same names keeps one log line. Stdout keeps first-seen order and spelling (US-1.AC1 unchanged).
