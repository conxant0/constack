# Faster build loop: smaller specs and smaller re-reviews: final review

Verdict: PASS
Spec: docs/work/faster-loop/spec.md
Range: origin/main...bba9183eabe8f24f330e9ff32abaaeb2624023c8
Mode: full
Date: 2026-12-02

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 84f779d | yes | Tries: skills/direct/scripts/wf: refuse from the 17th criterion (`++counted == 17`) -> FAIL US-1.AC1 16 plain criteria; skills/direct/scripts/wf: lettered criteria not counted (`suf == "" && ++counted == 16`) -> FAIL US-1.AC1 15 plain and one lettered |
| US-1.AC2 | 46ef5e9 | yes | Tries: skills/direct/scripts/wf: refuse from the 15th criterion (`++counted == 15`) -> FAIL US-1.AC2 15 plain criteria; skills/direct/scripts/wf: count before the removed-criterion skip, so a removed one counts -> FAIL US-1.AC2 15 plain and one removed |
| US-1.AC3 | ba090c8 | yes | Tries: skills/direct/scripts/wf: limit applied whatever the status (drop `status == "draft"`) -> FAIL US-1.AC3 approved with 16 criteria; skills/direct/scripts/wf: status always read as draft (`status="draft"` on the Status line) -> FAIL US-1.AC3 approved with 16 criteria |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796187739 end=1796187781
LANE clean: PASS start=1796187739 end=1796187781 unset=2

## Out of Scope

none

Changes without a test: all five lines happened (skills/final-review/SKILL.md step 1 delta-or-full and test-only delta, step 2 finder dispatch; skills/spec/SKILL.md rules 6 and 7; DECISIONS.md "Smaller specs and smaller re-reviews").

## Structure

`wf size`: none

none. Considered: skills/direct/scripts/test/spec-size-test.sh:8 `expect()` and :16 `spec()` repeat the per-file copies in skills/direct/scripts/test/removed-acs-test.sh:8 and :16 (and `expect()` in 9 other test files); not raised, because a per-file copy is the existing pattern and no shared test helper holds it, so the smaller structure is a repo-wide move this branch did not start.

## Security

none

Coverage: the finder covered all 7 changed files (skills/direct/scripts/wf `check_spec`, its callers wf:187 `gate` and wf:528 `check-spec`; the test, both SKILL.md files, DECISIONS.md, index.md and spec.md read). Spot-check: wf:187 `have=$(check_spec "$f") || { printf '%s\n' "$have"; ... }` calls check_spec and only prints its output, as reported.

Safe because: the only new executable code is an awk counter that reads the spec file and prints one line built from an integer count and a line number; no text from the spec is run. Proof: `d=$(mktemp -d); m=$d/marker; (16-criterion draft spec whose every criterion holds "$(touch $m)" and a backticked "touch $m"); skills/direct/scripts/wf check-spec $d/s.md; [ -e $m ] && echo "MARKER CREATED" || echo "no marker file"` -> `<tmp>/s.md:33: 16 criteria in a draft spec, limit 15. Fix: split the spec into smaller specs, each built as its own pull request.` exit=1, `no marker file`.

## Behaviour

none

### Notes

Probes: /tmp/fl-probe.MG19/probe-*.sh; at Base run with `W=/tmp/fl-probe.MG19/base/skills/direct/scripts/wf` (that file matches `git show origin/main:skills/direct/scripts/wf`).

- skills/direct/scripts/wf:163: /spec checks the draft at step 3, step 6 adds criteria, step 7 sets approved before its re-check, so a 17-criterion spec passes check-spec and /direct's gate with exit 0 (probe-approve-flip.sh: `[2] step 7, approved with 17: rc=0`, `[3] /direct gate: rc=0`); Base gives the same exit 0 to the same approved 17-criterion spec, so it is a note, not a finding. Common: yes (measured: 0 of 0 committed draft specs; normal path: skills/spec/SKILL.md step 6 adds criteria after step 3's only draft-time check). older
- skills/direct/scripts/wf:186: /direct's gate on a 16-criterion draft prints a "set Status: approved" Fix and a "split the spec" Fix together; following only the first passes the gate (probe-gate-draft16.sh: `[2] after following the status Fix only: rc=0`). Base prints only the status line. Common: no (measured: 0 of 0 draft specs reaching /direct; normal path: /spec approves before /direct runs). neither
- skills/direct/scripts/wf:122: an approved spec with a second `Status: draft` line (in a fenced example) is counted as a draft and refused, and blocks /direct's gate (probe-multistatus.sh ms1: `16 criteria in a draft spec`, rc=1); Base exits 0. Common: no (measured: 0 of 206 specs have more than one Status line). neither
- skills/direct/scripts/wf:122: a 20-criterion draft with a later `Status: approved` line passes with exit 0 and no output (probe-multistatus.sh ms2: rc=0); Base also exits 0. Common: no (measured: 0 of 0 draft specs; normal path: a spec has one Status line, and 0 of 206 approved specs have two). older
- skills/direct/scripts/wf:141: a removed criterion written `Removed <date> (...)` counts toward the limit, printed beside "US-1.AC8 is not Given / when / then"; fixing that line clears both (probe-notes.sh: `16 criteria in a draft spec`, rc=1). Base prints only the Given/when/then line. Common: no (measured: 0 of 0 draft specs hold a removed criterion; normal path: criteria are removed after approval). neither
- skills/final-review/SKILL.md:25: a test-only delta copies the previous Security and Behaviour sections. If the previous review held a security finding or an `unproven` proof, its fix line is a test (step 6 "step 8's new AC states the fact so its fix line's test proves it"; step 8 "a fix that only adds tests is built as guard commits"), so the next review is a test-only delta, copies the same finding, and step 7 fails it again; only `FULL` ends the loop. Traced in the text, no script can run it. Common: no (measured: 0 of 202 review.md files say `unproven`). neither. Decided (fable): Out of Scope line in the spec plus a TODOS.md entry; no wording change.

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
