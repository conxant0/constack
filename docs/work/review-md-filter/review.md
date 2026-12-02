# A passing review goes stale when a skill or prompt file changes: final review

Verdict: PASS
Spec: docs/work/review-md-filter/spec.md
Range: origin/main...e09bf9a0dd273e8bc18133f1540bedea65a68560
Mode: full
Date: 2026-12-03

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3b83a65 | yes | Tries: skills/direct/scripts/wf: added CLAUDE to the document-name group -> review-md-filter-test.sh "US-1.AC1 CLAUDE.md: exit 0, want 1"; skills/direct/scripts/wf: added `(^\|/)\.claude/` to the grep -vE filter -> review-md-filter-test.sh "US-1.AC1 .claude/rules/style.md: exit 0, want 1". Also caught: exit code forced to 0, Fix text changed to "re-run /direct", SKILL added to the name group, `references/` treated as a document folder, the name anchor dropped (MYREADME.md), every `.md` filtered. |
| US-1.AC2 | d3dafec | yes | Tries: skills/direct/scripts/wf: `(^\|/)docs/` dropped from the filter -> review-md-filter-test.sh "US-1.AC2 docs/guide.md: exit 1, want 0"; skills/direct/scripts/wf: DECISIONS dropped from the name group -> review-md-filter-test.sh "US-1.AC2 DECISIONS.md: exit 1, want 0". Also caught: README, TODOS and CHANGELOG each dropped, `docs/` narrowed to the repo root, the whole name group removed. |

## Full suite

`test/run-all.sh ~/.local/share/constack/venv/bin/python3`: pass

LANE full: PASS start=1796241282 end=1796241326
LANE clean: PASS start=1796241282 end=1796241326 unset=2

## Out of Scope

none. `wf scope` printed nothing. The `wf size` filter (wf:270) is untouched, no `Carried from` check was added, the document list is fixed in the one filter, and the delta-or-full rule is unchanged. Both `## Changes without a test` lines happened: skills/final-review/SKILL.md:25 names the same documents as the check, and the TODOS entry keeps only the `wf size` filter and the `Carried from` check.

## Structure

`wf size`: none
none

## Security

none

Coverage: the finder covered all 7 files of `git diff --name-only origin/main...HEAD` (TODOS.md, the three files under docs/work/review-md-filter/, skills/direct/scripts/test/review-md-filter-test.sh, skills/direct/scripts/wf, skills/final-review/SKILL.md). Caller spot-checked: skills/direct/scripts/afk-loop:106 runs `"$wf" check-review "$dir/review.md"` and exits 1 with a notice when it prints anything, as the report says.

Safe because: the new filter ignores only paths the Base filter already ignored, so no changed path that Base's `wf check-review` flags goes unflagged at HEAD. Proof: `/tmp/claude-1000/rmf-review.pXHJqY/proof.sh <Base wf> skills/direct/scripts/wf` (runs both copies of `wf check-review` over 25 one-file commits in a scratch repo) -> `paths=25 flagged_at_base=7 flagged_at_head=15 lost=0`, exit 0.

## Behaviour

none

### Notes

- skills/direct/scripts/wf:381: after a PASS the only change is an instruction file on an exempt path (a `.md` under `.claude/docs/`, a `README.md` in a skill folder, a `SKILL.md` in a skill folder named `docs`, `test`, `tests` or `fixtures`); exit 0 and no line, 7 of 7 probed paths, same at Base. Common: no (measured: 0 of 23 tracked `.md` files under `skills/` and `.claude/` sit on an exempt path). older. Decided (fable): Out of Scope line plus a TODOS.md entry; AC1's four cases all go stale and the spec's Decisions chose the exemptions.
- skills/direct/scripts/wf:381: an instruction file renamed into a document path (`git mv skills/z/SKILL.md docs/z.md`); exit 0 and no line because `git diff --name-only` lists only the new path, same at Base. Common: no (measured: 0 of 54 renames in this repo's history move a non-document `.md` to a document path). older
- skills/direct/scripts/wf:381: a document on a non-ASCII path (`docs/café.md`) is printed quoted by git, so it is flagged as product code, and a non-ASCII feature folder never clears; same at Base. Common: no (measured: 0 of 240 tracked paths are non-ASCII). older
- skills/direct/scripts/wf:381: 7 instruction files changed after a PASS; the line names 5 and does not say there are more (Base printed nothing for `.md` files, and the same 5 of 7 for `.sh` files). Common: no (measured: 1 of 21 reviews in docs/work had more than 5 product files change after the Range end). neither

## Verify

not run: no verify skill

## Check warnings

none

## Fix lines

none

## OPEN

none
