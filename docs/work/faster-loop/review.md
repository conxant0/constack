# Faster build loop: smaller specs and smaller re-reviews: final review

Verdict: PASS
Spec: docs/work/faster-loop/spec.md
Range: origin/main...3a754204949b96e006b89e3ced4461b9a4be3647
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 84f779d | yes | Tries: skills/direct/scripts/wf: refuse from the 17th criterion (`++counted == 17`) -> FAIL US-1.AC1 16 plain criteria; skills/direct/scripts/wf: lettered criteria not counted (`suf == "" && ++counted == 16`) -> FAIL US-1.AC1 15 plain and one lettered |
| US-1.AC2 | 46ef5e9 | yes | Tries: skills/direct/scripts/wf: refuse from the 15th criterion (`++counted == 15`) -> FAIL US-1.AC2 15 plain criteria; skills/direct/scripts/wf: count before the removed-criterion skip, so a removed one counts -> FAIL US-1.AC2 15 plain and one removed |
| US-1.AC3 | ba090c8 | yes | Tries: skills/direct/scripts/wf: limit applied whatever the status (`if (over)`) -> FAIL US-1.AC3 approved with 16 criteria; skills/direct/scripts/wf: status always read as draft (`status="draft"` on the Status line) -> FAIL US-1.AC3 approved with 16 criteria |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796191864 end=1796191907
LANE clean: PASS start=1796191864 end=1796191907 unset=2

## Out of Scope

none

`wf scope` printed `TODOS.md: changed, but no part lists it`. Its two added entries are the parking lines of the earlier Fable decisions (commits 1df5229 and 306bf59), each matching a spec Out of Scope line; no excluded work was built.

Changes without a test: all five lines happened (skills/final-review/SKILL.md step 1 delta-or-full and test-only delta, step 2 finder dispatch; skills/spec/SKILL.md rules 6 and 7; DECISIONS.md "Smaller specs and smaller re-reviews").

## Structure

`wf size`: none

none

## Security

none

Coverage: the finder covered all 9 changed files (skills/direct/scripts/wf `check_spec`, callers wf:186 `gate` and wf:527 `check-spec`; both SKILL.md files as agent text; the test, DECISIONS.md, TODOS.md and the three work files read). Spot-check: wf:186 `have=$(check_spec "$f") || { printf '%s\n' "$have"; ... }` calls check_spec and only prints its output, as reported.

Safe because: the only new executable code is an awk counter that reads the spec file and prints one line built from an integer count and a line number; no text from the spec is run. Proof: `/tmp/claude-1000/-home-lumbab-Developer-faster-loop/5bd0969c-aab7-4199-8141-3560351c7d70/scratchpad/sec-proof.sh` (16-criterion draft whose every criterion holds `$(touch $m)`, a backticked `touch $m` and `; touch $m`; runs `wf check-spec` and `wf gate`) -> `<tmp>:27: 16 criteria in a draft spec, limit 15. Fix: split the spec into smaller specs, each built as its own pull request.` exit=1, `no marker file`.

## Behaviour

none

### Notes

Probes: /tmp/claude-1000/-home-lumbab-Developer-faster-loop/5bd0969c-aab7-4199-8141-3560351c7d70/scratchpad/behaviour/probe-*.sh, each run as `bash <probe> <path to wf>`; Base run from a detached worktree of origin/main.

- skills/direct/scripts/wf:162: /spec checks the draft at step 3, step 6 adds criteria, step 7 sets approved before its re-check, so a 17-criterion spec passes check-spec with exit 0 (probe-spec-flow.sh: `step 7 (approved, 17 ACs): exit 0 ''`); Base gives the same exit 0 to the same approved 17-criterion spec. Common: yes (measured: 0 of 0 /spec runs since the limit exists; normal path: skills/spec/SKILL.md step 6 adds criteria after step 3's only draft-time check). older
- skills/direct/scripts/wf:186: /direct's gate on a 16-criterion draft prints a "set Status: approved" Fix and a "split the spec" Fix together; following only the first passes the gate (probe-gate-draft.sh: `after following the first line's Fix (set approved, commit, re-run): exit 0`). Base prints only the status line. Common: no (measured: 0 of 207 committed specs are draft; normal path: /spec approves before /direct runs). neither
- skills/spec/SKILL.md:31: a draft over 15 criteria is refused at /spec step 3 with "split the spec into smaller specs, each built as its own pull request"; /spec's exit-1 handling only rewords, then after two rewrites shows the owner the output and asks, and no step says how to make the separate specs, branches and pull requests (probe-split-same-branch.sh: `docs/work/a/spec.md:33: 20 criteria in a draft spec, limit 15. Fix: split ...` exit 1; its later stages, two specs built by hand on one branch, give `wf scope` "revert the change" lines). Base exits 0 on the draft. Common: no (measured: 0 of 0 /spec runs since the limit exists; normal path: step 3 hands the refusal to the owner after two rewrites). neither. Decided (fable): Out of Scope line in the spec plus a TODOS.md entry; no wording change.

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
