# The behaviour sort stops waiving bugs on empty evidence: final review

Verdict: FAIL
Spec: docs/work/review-waivers/spec.md
Range: origin/main...8a3efad6317c3fd968f1ddeff4aa8959ac9ebfec
Mode: delta since f2b1a7bbaa39d81c12fc20d9d104a205312ad014
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | aeabee3 | yes | re-judged (the test file changed in f2b1a7b..HEAD, by 12 added lines only): `sort_need` greps the Sort section for the four AC1 phrases (no evidence, rows that can hold it incl. this review's own, normal path, the `0 of 0` form); removing any one prints FAIL and Fix |
| US-1.AC2 | c09c897 | yes | re-judged: the pinned Sort Note line holds the new `older` rule, plus two `sort_need` phrases; any edit to the rule fails the pin |
| US-1.AC3 | c326a9c | yes | re-judged: the pinned Sort Finding line carries the clause that a `Base:` which cannot produce the input gives a different reply, plus one `sort_need` phrase |
| US-1.AC4 | 3f8f2df | yes | three `sort_need` phrases (fails a line with no measured count; the `carried from` checks; "it does not check whether the counted rows can hold the changed behaviour, so check that yourself") and a FAIL when the Sort section still says "fails any line that breaks this"; each part of the AC has its own assertion |

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}`: pass

Run with `PYTEST_PYTHON` set to a scratch venv with pytest 9.2.0 (this machine's `python3` has no pytest). The installed review-lanes (main's) has no wording lane.

```
LANE full: PASS start=1796145950 end=1796146047
LANE clean: PASS start=1796145950 end=1796146048 unset=<db token>,PUBLIC_BASE_URL
```

## Out of Scope

none. No Out of Scope line of the spec was built: `wf check-review` code is unchanged (only its sentence in behaviour.md), the Find questions and the 5-bug cap are unchanged, and no review-checker line rejects zero counts. The spec has no `## Changes without a test` section.

`wf scope` listed 5 files no part planned: `TODOS.md`, `skills/build/scripts/mutate-copy`, `skills/build/scripts/review-lanes`, `skills/build/scripts/test/mutate-copy-test.sh`, `skills/build/scripts/wf`. None breaks an Out of Scope line; they are OPEN item 2.

## Structure

`wf size`: none

- skills/build/scripts/test/behaviour-pass-test.sh:103-113 (F01's AC4 block, in f2b1a7b..HEAD): a new test that only checks the wording of a skill doc (`skills/final-review/references/behaviour.md`), which the CLAUDE.md at `Base:` now forbids ("Write no test ... for the wording of a prompt, skill or doc"); main's 6b1798c deleted this whole test file on purpose. No smaller structure inside this branch removes it without deleting the only test of US-1.AC4; it is tied to OPEN item 1. Removed by OPEN 1's merge resolution (F02 deletes the file); no separate fix line. Decided (fable): no refactor line, F02 deletes the whole file.

## Security

none

Coverage: the finder covered all 10 files of `git diff --stat f2b1a7bb...HEAD` and reported NO FINDINGS. Caller spot-checked: `skills/build/scripts/review-lanes:107` (`"$here/mutate-copy" --base "$base" "${files[@]}" -- bash -c "${wtests:-$cmd}"`) passes `--` as the report says; `skills/build/scripts/check-red-green.sh:95` too.

Safe because: the only executable change in f2b1a7b..HEAD is `mutate-copy` `main()`'s `--` split, and without a `--` it runs no command at all: text before `--` is never run. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/717334a1-dc7a-4d45-ba0b-beb22ab84fb5/scratchpad/proof/proof.sh` (runs HEAD's mutate-copy in a throwaway repo with `m.py touch <marker>`, `m.py bash -c 'touch <marker>'`, `m.py --`, `--only X m.py --`) -> every case `exit=2`, first line `usage: mutate-copy ...`, `marker=none`.

## Behaviour

none

### Notes

- skills/build/scripts/review-lanes:128: mutate-copy crashes (a latin-1 `.py` with a coding cookie raises `UnicodeDecodeError`, exit 1) and the wording lane prints `LANE wording: SURVIVED` with no sentences and no `Fix:`, so the wording check silently never ran; Common: no (measured: 0 of 4116 tracked non-test .py files in 6 repos under ~/Developer crash `constants()`); neither. Probe: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/717334a1-dc7a-4d45-ba0b-beb22ab84fb5/scratchpad/behaviour/lanes-crash.sh` -> `LANE wording: SURVIVED`, `review-lanes rc=1`.
- skills/build/scripts/mutate-copy:99: after a SIGKILL or SIGHUP mid-run the file keeps one sentence deleted, and the retry says `copy.py has uncommitted changes (or is not tracked); commit first`, which leads to committing the mutated file; Common: no (measured: 0 of 3 call sites pass an untracked file, and the state needs a kill or hangup mid-run); neither. Probe: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/717334a1-dc7a-4d45-ba0b-beb22ab84fb5/scratchpad/behaviour/kill-retry.sh` -> `SIGKILL: rc=137; copy.py now: NOTE = 'Totals are rounded.'`, retry prints `commit first`.
- skills/build/scripts/review-lanes:99: a base ref that does not resolve makes `git diff` fail, the changed-file list is empty and the lane prints `LANE wording: PASS` rc 0 having checked nothing; Common: no (measured: 14 of 14 `Base:` refs in docs/work/*/spec.md resolve in this repo); neither. Probe: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/717334a1-dc7a-4d45-ba0b-beb22ab84fb5/scratchpad/behaviour/lanes-badbase.sh` -> `fatal: bad revision 'origin/mian...HEAD'`, `LANE wording: PASS`, `rc=0`.
- skills/final-review/references/behaviour.md:25: on a delta run, a note labelled `older` under the old meaning is copied unchanged from the previous review while its file is unchanged, so it is never re-sorted under the new rule (re-probed: the sentence "copy it only if that file is unchanged between that sha and HEAD" is still on line 25 at HEAD); Common: no (measured: 1 of 28 unique past `older` notes is money or common yes, direct-parts `wf:407`, and the base produces its input so it stays `older`); neither

All three new notes are in code that `origin/main` deleted (6b1798c removed mutate-copy and the wording lane), so `Base:` cannot produce their input.

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

F02 merge origin/main, taking its deletions: fixes OPEN 1, OPEN 2 and ## Structure line 1
F03 TODOS wf-header line states only what is true: fixes OPEN 2

## Decided

1. Stale base: `origin/main` moved from the branch's merge base 00f64df to d145d0f (test-bloat, PR #31), and its 6b1798c deleted `skills/build/scripts/test/behaviour-pass-test.sh` (the only test of US-1.AC1 to AC4), `skills/build/scripts/mutate-copy` and `mutate-copy-test.sh`, and changed CLAUDE.md to forbid tests of a skill or doc's wording. Probe: `git merge-tree --write-tree --name-only origin/main HEAD` -> `CONFLICT (modify/delete): skills/build/scripts/mutate-copy`, `CONFLICT (modify/delete): skills/build/scripts/test/behaviour-pass-test.sh`, `CONFLICT (modify/delete): skills/build/scripts/test/mutate-copy-test.sh`, `CONFLICT (content): Merge conflict in skills/build/scripts/wf`. Every resolution either deletes the only test of the four ACs or re-adds a test main removed on purpose, against the spec's Decisions ("Testing seams: the text of the behaviour pass's instructions, checked by the behaviour pass's existing wording test"). Decided (fable): merge origin/main taking its deletions, and move US-1.AC1 to AC4 to wording lines under the spec's `## Changes without a test` (F02); escalated, owner chose this pick.
2. Unplanned files from `/encode-comments`: it diffed two-dot against the moved main (`git diff --name-status origin/main HEAD -- skills/build/scripts/mutate-copy` -> `A`), so it treated comments already at the merge base as added. Result: comment strips 937a374 and cc48dff, refactor aef1819 and nine `test(comment)` commits (431db14..168965f) on `mutate-copy`, `mutate-copy-test.sh` and `review-lanes`, files no part planned and two of which main deleted. Also 8a3efad (wf header: `wf entry` and check-spec's model-AC line; both are true at HEAD, `wf:508` and `wf:119`) and a TODOS.md line saying "review-waivers dropped the model-AC line from check-spec's entry", which `git diff origin/main...HEAD -- skills/build/scripts/wf` shows this branch never did (it only adds the line). Decided (fable): no reverts; F02's merge drops mutate-copy, its test and review-lanes from the diff and resolves wf to main's version; F03 rewrites the TODOS line.

## OPEN

none
