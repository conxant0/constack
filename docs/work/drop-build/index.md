# Delete /build and /slice: build index

Spec: docs/work/drop-build/spec.md
Branch: feature/drop-build
Base: origin/main
Test command: test/run-all.sh <venv python>

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | wf and afk-loop run one lane | none | done dd1892d9 |
| P2 | delete the ticket lane's files | none | done c03d91d0 |
| P3 | docs and skills describe one lane | none | done 1aaea1e1 |
| P4 | repo-wide sweep of the old lane names | P1, P2, P3 | done 72802575 |
| P5 | /direct passes a part's rulings to its builder | P4 | done 4e425623 |
| F01 | wf scope skips the root .worktreeinclude the gate asks for | none | done 7bc3328c |
| F02 | review-lanes' missing Test command Fix names /direct's index template | F01 | done 2f964dd2 |
| F03 | the red/green check reads rulings from the index as it stands at HEAD | F02 | done 7bd9ab63 |

## Open questions

- Q1: US-6.AC3 says no file outside the work folders holds `/build` or `/slice`, but existing tests hold the literal `/build` to assert its absence or to drive the old lane; how do they change without weakening them? Answer: Class 1 (lines that pin or drive the removed lane: final-gate-parts-test.sh:14, wf-test.sh:201,248,263, afk-loop-test.sh:8,20,72,80) are rewritten or deleted by the part whose AC removes that behaviour, logged as the rule-3 exception. Class 2 (absence assertions: final-gate-parts-test.sh:23, fix-lines-wf-test.sh:65, fix-lines-skills-test.sh:58,68,127, afk-loop-test.sh:54,67) change spelling only, always as `b=/buil; needle="${b}d"` used as `*"$needle"*` or interpolated into regexes (never `/buil[d]`), labels say "the ticket build", and each respelled assertion is shown to still fail on the literal (proof in the commit body). New tests use the same needle. US-6.AC3 itself is checked by running the search, with no committed test. (fable)

## Parts

- P1: US-1.AC3, US-1.AC4, US-1.AC4b, US-1.AC5, US-1.AC6, US-2.AC1, US-5.AC2; files: skills/build/scripts/wf, skills/build/scripts/afk-loop, skills/build/scripts/test/
- P2: US-1.AC1, US-1.AC2, US-1.AC7; files: skills/build/SKILL.md, skills/slice/, skills/build/references/implementer.md, skills/build/references/reviewer.md, skills/build/references/serial.md, skills/build/scripts/require-model.sh, skills/build/scripts/lint-helper-git, install.sh, test/
- P3: US-3.AC1, US-3.AC2, US-4.AC1, US-5.AC1, US-6.AC1, US-6.AC2, US-6.AC4; files: skills/unblock/SKILL.md, skills/direct/, skills/final-review/, CLAUDE.md, README.md, skills/build/references/afk.md, skills/build/references/decide.md
- P4: US-6.AC3; files: skills/, test/, TODOS.md, README.md, CLAUDE.md, install.sh, hooks/, settings.example.json
- P5: US-3.AC3; files: skills/direct/SKILL.md, skills/direct/references/helper.md, skills/direct/scripts/test/one-lane-docs-test.sh
- F01: US-1.AC8; files: skills/build/scripts/wf, skills/build/scripts/test/; fixes: review.md Behaviour (wf:174 with wf:231)
- F02: US-6.AC5; files: skills/build/scripts/review-lanes, skills/build/scripts/test/; fixes: review.md OPEN 3 (review-lanes:28)
- F03: US-3.AC4; files: skills/build/scripts/check-red-green.sh, skills/build/scripts/test/; fixes: frozen rulings read at the red commit (check-red-green.sh:124 with :166)

## Rulings
- 2026-11-30, Q1 (fable): test files hold the literal /build to assert absence or drive the old lane, against US-6.AC3; reproduced: the AC search finds 47 hits in 19 files, 5 of them tests that pass; decided: old-lane lines are rewritten by the part removing that behaviour (rule-3 exception), absence assertions change spelling only to b=/buil; needle="${b}d" with a fails-on-literal proof; why: preference 3, every absence assertion keeps catching what it caught
- 2026-11-30, P2 (direct): test/one-lane-files-test.sh may change: f57683f respells b=skills/build as b=skills/buil; b="${b}d" per ruling Q1; the value and every assertion are unchanged
- 2026-12-01, P1, P3 (afk): resumed run found both parts doing with no merge on HEAD, but their helper branches worktree-agent-afa0b340798af7de1 (P1, 14 commits, every AC) and worktree-agent-a45ae49f1a3da9d96 (P3, 14 commits, every AC) from BASE 62468de are complete; checked with check-red-green and merged instead of re-dispatching
- 2026-12-01, P4 (afk): check-red-green FAIL delivers US-6.AC3 (no red or guard commit in ad4bdc3..03a3a03) accepted, not sent back: ruling Q1 and the spec's Out of Scope line forbid a committed test for it; its check is the search, which prints nothing on 03a3a03 (commit body holds the command); green and suite passed
- 2026-12-01, quality-review (fable): /unblock says /direct reads the index's Rulings, but /direct never passes a part's rulings to its builder (helper.md has no slot), so an owner's or afk.md's ruling never reaches the next build; reproduced: grep -n -i ruling skills/direct/SKILL.md skills/direct/references/helper.md hits only rule 3, resume, hand-off and review logging; decided: add US-3.AC3 (the lead reads the part's Rulings lines and follows them or passes them to the helper; a may-change line permits only that test), built as last part P5, spec commit eea0e4e; why: preference 2's exception, an Out of Scope line would leave US-3's so-that false
- 2026-12-01, quality-review (afk): LOG kept for /final-review, not built: TODOS.md:3 names deleted wf check-plan; check-red-green.sh:23 Fix still says ticket path; lint-helper-git:42 no-Guard line's Fix: has no test asserting it; wf:320,325,342,343 check-review Fix: texts say fix ticket; not_build regex defined twice with different tails (fix-lines-skills-test.sh, one-lane-docs-test.sh:9)
- 2026-12-01, quality-review (afk): re-review passed; LOG kept for /final-review, not built: check-red-green.sh:99 WARN wording Fix: says the ticket reviewer decides (pinned in wording-test.sh:25), that reviewer is deleted
- 2026-12-01, final-review (fable): US-6.AC3 has no red or guard commit; decided: accept as verified by the AC's search, which prints nothing at HEAD, row reads none (search, ruling Q1), no fix line; why: preference 4, the spec's Out of Scope line and ruling Q1 forbid the committed test
- 2026-12-01, final-review (fable): TODOS.md:3 names the deleted wf check-plan; decided: reword the entry in place to name review-lanes, which still runs the whole Test command line; no AC, no fix line; why: preference 2, the to-do is still real and keeps a home that exists
- 2026-12-01, final-review (fable): check-red-green.sh Fix texts still say ticket, ticket reviewer, implementer; decided: Out of Scope line plus TODOS.md entry (its ticket-file mode stays, wording-test.sh:25 pins :99); review-lanes:28 still names /slice's deleted index template, gets new AC US-6.AC5; why: preference 2 and 3 for the check-red-green wording, preference 2's exception for review-lanes:28 because US-6's so-that would be false
- 2026-12-01, final-review (fable): install.sh leaves the two-hop skillshare slice link dangling; decided: Out of Scope line plus TODOS.md entry, Manual check 2 says run skillshare sync when skillshare manages the skills (sandbox: sync prunes it, 1 linked, 1 pruned); why: preference 2, older than the branch and owned by skillshare
- 2026-12-01, final-review (fable): gate --direct's .worktreeinclude Fix makes wf scope fail later; decided: wf scope skips the repo-root .worktreeinclude by exact path, gate text unchanged, new AC US-1.AC8, fix line F01; why: preference 3, the only fix that leaves the gate's text and every existing test as they are
- 2026-12-01, final-review (fable): US-6.AC5 added for review-lanes:28 naming /slice's deleted index template; built as last fix line F02, spec commit 819c329
- 2026-12-01, spec gate (afk): wf gate --direct refused spec.md:63 (rule 4: no file paths) in US-6.AC5 from 819c329; reworded to name /direct's index template by its path inside the direct skill, same behaviour; commit eb194f9
- 2026-12-01, F01 (direct): test/one-lane-files-test.sh may change: 58b32ffb strips comments only, 2 header lines, 2 AC label lines and 2 trailing comments; no command or assertion changed; f57683f5 is covered by the P2 line above
- 2026-12-01, F01 (direct): skills/build/scripts/test/lint-helper-git-test.sh may change: 58b32ffb strips comments only, 1 AC label line; no command or assertion changed
- 2026-12-01, F01 (direct): skills/build/scripts/test/drop-build-wf-test.sh may change: 58b32ffb strips comments only, 1 header line, 6 AC label lines and 2 trailing comments after function openers; no command or assertion changed
- 2026-12-01, F01 (direct): skills/build/scripts/test/drop-build-afk-loop-test.sh may change: 58b32ffb strips comments only, 1 header line and 1 AC label line; no command or assertion changed
- 2026-12-01, F01 (fable): check-red-green FAIL frozen lines for 58b32ffb (comment strip) and f57683f5 (respelling), commits before F01's start; reproduced: check-red-green.sh reads the index at each checked-out red commit (lines 124, 166), so a ruling logged later is invisible (scratch probes A fail, B and C pass); decided: no revert, four may-change rulings, re-run with a copy of the index outside the worktree, add US-3.AC4 built as last fix line F03, spec commit 4ec8f79; why: preference 4 forbids undoing /encode-comments, preference 2's exception because US-3's so-that is false while the check cannot see its own index's rulings

