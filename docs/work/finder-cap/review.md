# The behaviour finder returns every bug that matters in one round: final review

Verdict: PASS
Spec: docs/work/finder-cap/spec.md
Range: origin/main...ef8122746511fda6a70f0ed37aa4aca37f3b91dc
Mode: full
Date: 2026-12-02

## Acceptance criteria

The spec has no acceptance criteria: its five changes are wording lines under `## Changes without a test`. `wf red` printed nothing.

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|

Changes without a test, each read against `git diff origin/main...HEAD`:

- Return rule (every money or common bug, at most 5 others, full and delta runs): happened, skills/final-review/references/behaviour.md:17.
- Coverage list opens the report; the reviewer compares it with `git diff --name-only <BASE>...HEAD` (`PREV` on a delta run) and sends missed files back once: happened, skills/final-review/references/behaviour.md:16 and :21.
- TODOS "Behaviour finder per part": happened, TODOS.md:8.
- TODOS "Lighter lane for wording-only specs": happened, TODOS.md:9.
- TODOS "TODOS.md conflicts between branches": happened, TODOS.md:10.

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}`: pass

LANE full: PASS start=1796181600 end=1796181640
LANE clean: PASS start=1796181600 end=1796181640 unset=<vendor token>,PUBLIC_BASE_URL

## Out of Scope

none

`wf scope` printed nothing. One finder per part: not built (behaviour.md still spawns one subagent). A check that the coverage list names every changed file: not built (no script or test changed). The money and common questions: unchanged.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder's report opened with a Coverage section naming TODOS.md, docs/work/finder-cap/index.md, docs/work/finder-cap/spec.md and skills/final-review/references/behaviour.md, the same four files as `git diff --name-only origin/main...HEAD`. Caller spot-checked: skills/final-review/SKILL.md:26 and :46 name `references/behaviour.md` as instructions to follow; no script reads it.

Safe because: the branch changes only Markdown files, with no script, test or file-mode change. Proof: `git diff --name-status origin/main...HEAD; git diff --summary origin/main...HEAD; git diff --name-only origin/main...HEAD | grep -vc '\.md$'` -> `M TODOS.md`, `A docs/work/finder-cap/index.md`, `A docs/work/finder-cap/spec.md`, `M skills/final-review/references/behaviour.md`; `create mode 100644` for the two new files and no mode change; `0` files not ending in `.md`.

## Behaviour

none

### Notes

none

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
