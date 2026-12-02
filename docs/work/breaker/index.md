# Each part's tests are broken on purpose before it merges: build index

Spec: docs/work/breaker/spec.md
Branch: feature/breaker
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | breaker check | none | done 0b98e9fb |
| P2 | breaker, grader and step 4 wording | P1 | done 34397881 |

## Open questions

- Q1: The breaker brief on feature/afk-fixes (bb9c2fa:skills/direct/references/breaker.md, Per AC step 2) runs "the part's tests" with "the runner of the matching step under the index's `## Test steps`", but `## Test steps` came from the run-and-compare test command the spec's Out of Scope cuts. How does the breaker run the part's tests on main? Answer: the brief's step 2 runs the test files the part's diff adds or changes, with the index's Test command narrowed to those files when its runner takes paths (`<python> -m pytest -q <files>`; shell tests `bash <file> <the Test command's python>`, joined with `&&`), else the whole Test command; one command from the repo root, no `|`, exits non-zero on a failing test, passes without the patch, else the whole Test command (fable)
- Q2: The grader brief on feature/yes-proof (a96aae6:skills/final-review/references/grader.md, step 4) asks a `yes` row's Note to be `Tries: <file>: <change> -> <test>; ...`, while the spec's Out of Scope holds back "any check that reads a `Tries:` list in a review row". Does the ported brief keep the `Tries:` Note format? Answer: keep the `Tries:` Note format in the grader brief as written; no review-template change and no check (fable)
- Q3: feature/afk-fixes moved the index's Parts-line parser out of check-red-green.sh into a shared part-acs.sh that the breaker check also sources (bb9c2fa). Does this port do the same, or leave check-red-green.sh as it is? Answer: port part-acs.sh, source it from breaker-check, and switch check-red-green.sh's delivers() to it as at bb9c2fa (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/direct/scripts/breaker-check, skills/direct/scripts/test/, skills/direct/scripts/check-red-green.sh, skills/direct/scripts/part-acs.sh, install.sh
- P2: none (wording); files: skills/direct/SKILL.md, skills/direct/references/breaker.md, skills/direct/references/helper.md, skills/final-review/SKILL.md, skills/final-review/references/grader.md

## Rulings
- 2026-12-02, Q1 (fable): how the breaker runs the part's tests without ## Test steps; reproduced: no Test steps on main, check-mutation runs the Note's command with bash -c from the root; decided: Test command narrowed to the part's test files when the runner takes paths, else the whole command; why: smaller change, matches main's narrowing
- 2026-12-02, Q2 (fable): keep the Tries: Note in the grader brief; reproduced: no check on main reads Tries; decided: keep it as written, no template change, no check; why: smaller change, Out of Scope holds back only a check
- 2026-12-02, Q3 (fable): shared Parts-line parser; reproduced: check-red-green, delivers-part, fix-lines-red-green and parts tests pass with the bb9c2fa swap; decided: port part-acs.sh and source it from both scripts; why: the spec's Reuse decision ports that build's end state
- 2026-12-02, P1 (afk): US-1.AC3 worktree case was weak: breaker-check reading the index's checkout still passed breaker-check-test.sh; added breaker-check-worktree-test.sh from bb9c2fa as a new file (fails on that break), commit test(US-1.AC3): fix per review
