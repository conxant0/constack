# The behaviour finder returns every bug that matters in one round: build index

Spec: docs/work/finder-cap/spec.md
Branch: feature/finder-cap
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | finder return rule, coverage list and TODOS lines | none | done c3455163 |

## Open questions

- Q1: The spec's wording line says "the reviewer compares it [the coverage list] with the branch's changed files", but on a delta run the finder is given only the `PREV..HEAD` diff plus callers (skills/final-review/references/behaviour.md:7). Which changed files does the reviewer compare the coverage list with on a delta run? Answer: `git diff --name-only <BASE>...HEAD` with `<BASE>` as the finder was given it (the index's `Base:` on a full run, `PREV` on a delta run); no skip for the plan folder, a file with no states is still named; callers are not part of the comparison; spec wording line 2 updated (fable)

## Parts

- P1: none (wording); files: skills/final-review/references/behaviour.md, TODOS.md

## Rulings
- 2026-12-02, Q1 (fable): which changed files the reviewer compares the behaviour coverage list with on a delta run; reproduced: behaviour.md:7 gives a delta finder only PREV..HEAD, security.md:8 compares Coverage against git diff --name-only <BASE>...HEAD with <BASE>=PREV on delta (SKILL.md:37); decided: git diff --name-only <BASE>...HEAD with <BASE> as the finder got it, no plan-folder skip, callers not compared, spec wording line 2 updated; why: preference 3, delta runs and the security coverage check keep their existing range
- 2026-12-02, P1 (afk): Test command kept as test/run-all.sh ${PYTEST_PYTHON:-python3} per the 2026-11-28 fable ruling (python set per run); this session ran it with PYTEST_PYTHON=~/.local/share/constack/venv/bin/python3: 46 ok, exit 0; bare python3 here has no pytest
