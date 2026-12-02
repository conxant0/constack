# Every round starts from a fresh Base: final review

Verdict: PASS
Spec: docs/work/base-merge/spec.md
Range: origin/main...abc4e0edcabb32210a1b52c38b0d2fd1b8aaf930
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | be1aa38 | yes | base-merge-afk-loop-test.sh: the stubbed claude records whether HEAD contains origin/main's tip at the first session, and the test greps for `/final-review ... AFK FULL`. Removing the merge or the FULL makes it fail. |
| US-1.AC2 | 441bd58 | yes | base-merge-afk-loop-test.sh: a conflicting a.sh; asserts exit 1, no session, empty `git status --porcelain`, and the exact Fix line. Dropping `git merge --abort` leaves a dirty tree and fails it. |
| US-1.AC3 | fa232ca | yes | base-merge-gate-test.sh: todo F01 must exit 1 with the line ending in the Fix; done F01 and no F line must exit 0 and print nothing. Refusing on any F line, or never refusing, fails it. |

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}`: pass

```
LANE full: PASS start=1796182518 end=1796182557
LANE clean: PASS start=1796182518 end=1796182557 unset=<vendor token>,PUBLIC_BASE_URL
```

Run with `PYTEST_PYTHON=/tmp/bm-venv/bin/python3` (a scratch venv with pytest 9.2.0). This machine's `python3` has no pytest, so the first run stopped both lanes at run-all's pytest check before any test ran. That is the machine, not the branch.

## Out of Scope

none

`wf scope` printed nothing. Base moving inside a round: not built (one merge at the top of each round). A Base refusal on a first build: not built (the gate needs a todo F line). A TODOS.md union merge driver: not built. The spec has no `## Changes without a test` section.

## Structure

`wf size`: none

none

## Security

none

Finder coverage: all 6 files in `git diff --name-only origin/main...HEAD` (afk-loop `merge_base()`, `full()`, the no-index block and the `/final-review` call; wf `gate()` --direct block; both tests, spec and index read). Spot-checked callers: `skills/direct/scripts/afk-loop:83` and `:88` call `merge_base`, `:104` runs `/final-review $spec AFK$(full)`, `skills/direct/scripts/wf:532` dispatches `gate "$@"`. Finder result: NO FINDINGS.

Safe because: afk-loop and `wf gate --direct` pass the Base value to git only as one quoted argument, never through a shell evaluation, so a Base line holding shell syntax runs nothing. Proof: `bash /tmp/bm-proof/proof.sh` (runs the real afk-loop with a do-nothing stubbed claude and the real `wf gate --direct` on a throwaway repo; Base is set to `origin/$(touch …)`, `origin/main;touch …` and a backtick command, each created as a real ref one commit ahead of HEAD so the fetch, merge and merge-base calls all receive it) ->

```
payload=origin/$(touch${IFS}/tmp/tmp.aCTEIspvAA/PWNED1) ref:ref merged:yes gate exit=0 afk-loop last: afk-loop: build made no progress, see /tmp/tmp.aCTEIspvAA/.claude/afk-logs/r-2026_12_02_1150/1.txt
payload=origin/main;touch${IFS}/tmp/tmp.aCTEIspvAA/PWNED2 ref:ref merged:yes gate exit=0 afk-loop last: afk-loop: build made no progress, see /tmp/tmp.aCTEIspvAA/.claude/afk-logs/r-2026_12_02_1150/1.txt
payload=`touch${IFS}/tmp/tmp.aCTEIspvAA/PWNED3`/main ref:ref merged:no gate exit=0 afk-loop last: afk-loop: build made no progress, see /tmp/tmp.aCTEIspvAA/.claude/afk-logs/r-2026_12_02_1150/1.txt
SAFE: no payload ran (0 of 3 marker files created)
```

The third payload is not merged because its remote part cannot be fetched, which skips the merge as the spec's Decisions say. "build made no progress" is the expected stop with a stub that builds nothing.

## Behaviour

none

### Notes

- skills/direct/scripts/afk-loop:69: a merge already in progress (or an uncommitted edit to a file Base changed) is reported as "merging origin/main conflicts, merge aborted", and the unconditional `git merge --abort` throws away a staged hand resolution. Probe `bash /tmp/bm-probe/p2-abort.sh <afk-loop>`. Common: no (measured: 0 of 15 worktrees under ~/Developer have a MERGE_HEAD), neither
- skills/direct/scripts/afk-loop:67: a Base that resolves locally but cannot be fetched (a local-branch Base, or origin offline after an earlier fetch) skips the merge, then each round spends one /direct session that only hits the new gate and exits "build made no progress"; the real Fix is only in that session's log. Probe `bash /tmp/bm-probe/p3-localbase.sh <afk-loop> local|offline`. Common: no (measured: 10 of 267 real index Base lines are local branches, and `wf base` always prints origin/<branch>), neither
- skills/direct/scripts/afk-loop:88: after afk-loop merges Base, check-red-green.sh's frozen walk blames a Base commit that edited a red test's file without conflicting: `FAIL frozen US-1.AC1: <main sha> "chore: main edits a shared test" changed tests/t.sh after its red commit`. Probe `bash /tmp/bm-probe/p1-frozen.sh <afk-loop>`. Common: no (measured: 0 of 6 behind-Base feature branches with red commits in constack and the product repo would reach it; the 2 whose Base touches a red test file both conflict with Base, so afk-loop stops first), neither

## Verify

not run: no verify skill

0 minutes.

## Check warnings

none

## Fix lines

none

## OPEN

none
