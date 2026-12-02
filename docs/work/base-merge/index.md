# Every round starts from a fresh Base: build index

Spec: docs/work/base-merge/spec.md
Branch: feature/base-merge
Base: origin/main
Test command: `test/run-all.sh ${PYTEST_PYTHON:-python3}`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | base-merge | none | done f352c528 |

## Open questions

- Q1: When no index exists yet, afk-loop runs one `/direct <spec> AFK` session before round 1. Does the Base merge also run before that session, or only at the top of each round (spec Decisions, Merge: "at the top of every round, round 1 included, before any session")? Answer: merge once before the pre-index /direct session and again at the top of every round (a no-op when Base has not moved). (fable)
- Q2: The gate refuses on a `todo` F line (US-1.AC3, Decisions Gate). Does an F line left `doing` by an interrupted fix round also count, since /direct resets it to `todo` only after the gate passes? Answer: todo only, as the spec says. (fable)
- Q3: What does the gate do when the Base ref does not resolve locally (`git merge-base --is-ancestor` exits 128, not 1), and does the check run in `--direct` only or also `--task` and `--final`? Answer: --direct only; refuse only when Base resolves and is not an ancestor of HEAD (exit 1), silent when it does not resolve; Base from the index beside the spec; git stderr silenced. (fable)
- Q4: Which remote does afk-loop fetch: the remote named by Base's first part (`origin` from `origin/main`), or `git fetch` with no arguments? And with no previous review.md or no sha on its Range line, does the review get `FULL`? Answer: git fetch -q <remote before the first / of Base>, stderr to /dev/null; FULL only when review.md exists, its Range end sha resolves, Base resolves, and the two merge-bases differ; otherwise no FULL. (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/direct/scripts/afk-loop, skills/direct/scripts/wf, skills/direct/scripts/test/base-merge-afk-loop-test.sh, skills/direct/scripts/test/base-merge-gate-test.sh

## Rulings
- 2026-12-02, Q1 (fable): merge before the pre-index session too?; reproduced: the no-index /direct run sits before the round loop; decided: merge before it and at the top of every round; why: story's promise (pref 2)
- 2026-12-02, Q2 (fable): does a doing F line count for the gate?; reproduced: a doing row first passed the gate as todo; decided: todo only; why: smaller change (pref 2)
- 2026-12-02, Q3 (fable): gate when Base does not resolve, and which modes?; reproduced: is-ancestor exits 128 on a missing ref, 1 on a non-ancestor; decided: --direct only, refuse on exit 1 only, Base from the index; why: smaller change (pref 2)
- 2026-12-02, Q4 (fable): which remote to fetch, and FULL without a prior Range?; reproduced: git fetch -q origin with no remote exits 128 with stderr; decided: fetch Base's remote quietly, FULL only when both merge-bases compute and differ; why: existing behaviour stays (pref 3)
