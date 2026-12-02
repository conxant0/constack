# The behaviour sort stops waiving bugs on empty evidence: final review

Verdict: PASS
Spec: docs/work/review-waivers/spec.md
Range: origin/main...8f3840035d098895b3e171a76c31fb126dea4173
Mode: delta since 8a3efad6317c3fd968f1ddeff4aa8959ac9ebfec
Date: 2026-12-02

## Acceptance criteria

none. F02 moved US-1.AC1 to AC4 to wording lines under the spec's `## Changes without a test` (the owner's pick in the previous round), so the spec has no AC and `wf red` prints nothing. The four rows of the previous review are not carried: the test they cite (`behaviour-pass-test.sh`) is deleted at HEAD. Each wording line is checked against the diff under Out of Scope below.

## Full suite

`test/run-all.sh ${PYTEST_PYTHON:-python3}`: pass

Run with `PYTEST_PYTHON` set to a scratch venv with pytest 9.2.0 (this machine's `python3` has no pytest; the first run without it failed both lanes with `python3 has no pytest`).

```
LANE full: PASS start=1796180123 end=1796180168
LANE clean: PASS start=1796180123 end=1796180168 unset=<db token>,PUBLIC_BASE_URL
```

## Out of Scope

none. `wf scope` lists no unplanned file. The branch diff (`git diff --merge-base origin/main`) touches only `TODOS.md`, the three `docs/work/review-waivers` files and `skills/final-review/references/behaviour.md` lines 22, 23 and 25. No Out of Scope line was built: the Find questions and the 5-bug cap are unchanged, `wf` is unchanged, and no review-checker line rejects zero counts.

Changes without a test, each checked against the branch diff:

- removal (behaviour-pass-test, mutate-copy, mutate-copy-test): happened. None of the three is in HEAD's tree (`git ls-tree -r --name-only HEAD | grep -E 'mutate-copy|behaviour-pass'` prints nothing); taken in by F02's merge 389d38f.
- wording, Common count: happened, `behaviour.md:25` ("a count over rows that cannot hold the changed behaviour is no evidence: count only rows that can hold it, this review's own included; when no row can hold it, answer Common from the normal path and write `Common: yes|no (measured: 0 of 0 <what>; normal path: <reason>)`").
- wording, `older`: happened, `behaviour.md:23` ("a note is `older` only if the code and instructions at `Base:` can produce its input and give the same reply to it, otherwise it is `neither`").
- wording, finding clause: happened, `behaviour.md:22` (money or common still required; "a `Base:` whose code and instructions cannot produce the input counts as giving a different reply").
- wording, check-review sentence: happened, `behaviour.md:25` ("fails a line with no measured count and a `carried from` line with no `file:line`, no real sha or a changed file; it does not check whether the counted rows can hold the changed behaviour, so check that yourself"); "fails any line that breaks this" is gone. The sentence is true: the three rules are at `wf:321`, `:377` and `:378` both in HEAD's `skills/build/scripts/wf` and in origin/main's `skills/direct/scripts/wf`.

## Structure

`wf size`: none

none

## Security

none

Coverage: the finder ran against `origin/main...HEAD`, not `PREV...HEAD`: the PREV range is mostly main's own merged commits, and the net diff against the merge base holds everything the branch adds. It covered all 5 files of `git diff --stat origin/main...HEAD` (TODOS.md, index.md, review.md, spec.md, behaviour.md), found no changed code, and reported NO FINDINGS. Caller spot-checked: `skills/final-review/SKILL.md:46` (step 6c, "Follow `references/behaviour.md`") is the reader it names.

Safe because: the branch changes no file that runs; every path it changes against the merge base with origin/main is a `.md` file and none is executable. The previous proof is not re-run: it proved a fact about `mutate-copy`, which F02's merge deleted. Proof: `bash /tmp/claude-1000/-home-lumbab-Developer-review-waivers/095e0814-120f-4bf4-b52c-d153cdd2d56b/scratchpad/proof/proof.sh` -> `non-md changed: none`, `executable changed: none`, `RESULT: safe (docs only)`, rc 0.

## Behaviour

none

### Notes

- skills/final-review/references/behaviour.md:25: on a delta run, a note labelled `older` under the old meaning is copied unchanged from the previous review while its file is unchanged, so it is never re-sorted under the new rule (re-probed: the sentence "copy it only if that file is unchanged between that sha and HEAD" is still on line 25 at HEAD); Common: no (measured: 1 of 28 unique past `older` notes is money or common yes, direct-parts `wf:407`, and the base produces its input so it stays `older`); neither carried from 8a3efad

The previous review's three notes on `mutate-copy:99`, `review-lanes:128` and `review-lanes:99` are dropped: they were about the wording lane, and at HEAD `mutate-copy` is deleted and `review-lanes` has no wording lane (`grep -nE 'wording|mutate' skills/build/scripts/review-lanes` prints nothing). The behaviour finder's probe of `wf check-review` (`bash /tmp/claude-1000/review-waivers-behaviour/probe-carried.sh <abs path to wf>`) was re-run here and gave the same 6 replies (`0 of 47 ...` rc=0, no count rc=1, `carried from` with no sha rc=1, changed cited file rc=1, valid carried line rc=0).

## Verify

not run: no verify skill
0 minutes

## Check warnings

none

## Fix lines

none

## Decided

1. origin/main moved past F02's merge (d145d0f -> 293d461, shared-scripts). Probe: `git merge-tree --write-tree --name-only HEAD origin/main` -> `CONFLICT (content): Merge conflict in TODOS.md`, the only conflict; main appends two lines after line 5 and the branch appends one at the same spot. `git diff d145d0f origin/main -- skills/final-review/references/behaviour.md` is empty. Fable merged origin/main in a throwaway clone, kept all three TODOS lines, and `test/run-all.sh` passed. Decided (fable): no fix line; resolve TODOS.md at PR time by keeping all three lines (the branch's `wf header` line plus main's `test-re.sh` and `lint-skill-paths` lines).

## OPEN

none
