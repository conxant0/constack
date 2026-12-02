# Faster build loop: smaller specs and smaller re-reviews: build index

Spec: docs/work/faster-loop/spec.md
Branch: feature/faster-loop
Base: origin/main
Test command: `test/run-all.sh ~/.local/share/constack/venv/bin/python3`

Status values: todo | doing | done <merge sha> | blocked: <reason>

| Part | Title | Blocked by | Status |
|---|---|---|---|
| P1 | draft spec size limit | none | done ba090c8b |
| P2 | review and spec wording | P1 | done b2b98cbb |
| F01 | test-only delta: skill and prompt files are product code | none | done 3ad7d1e2 |

## Open questions

- Q1: US-1.AC1 says the refusal is "one line that names the count 16 and the limit 15 and holds a `Fix:`", but not which line number the `file:line:` prefix carries (every other check-spec line has one) nor the exact text. Answer: the line of the 16th counted criterion, text `<file>:<line>: <N> criteria in a draft spec, limit 15. Fix: split the spec into smaller specs, each built as its own pull request.` with N the total count, one line only (fable)

## Parts

- P1: US-1.AC1, US-1.AC2, US-1.AC3; files: skills/direct/scripts/wf, skills/direct/scripts/test/spec-size-test.sh
- P2: none (wording); files: skills/final-review/SKILL.md, skills/spec/SKILL.md, DECISIONS.md
- F01: none (wording); files: skills/final-review/SKILL.md; fixes: /code-review 2026-12-02 finding 1 (skills/final-review/SKILL.md:25, test-only delta gives no rule for skill and prompt `.md` files); SKILL.md:25 parenthesis becomes: "(every changed path is a test file, is under `docs/`, or is a `.md` file that no agent and no program loads as instructions. A skill, a prompt or reference file a skill or the app reads, `CLAUDE.md` and anything under `.claude/` are product code. If unsure, it is product code.)"

## Rulings
- 2026-12-02, Q1 (fable): which line and text the size refusal prints; reproduced: a 16-criterion draft passes check-spec today; decided: <file>:<line of the 16th counted criterion>: <N> criteria in a draft spec, limit 15. Fix: split the spec into smaller specs, each built as its own pull request.; why: existing behaviour stays (problems print on their own line, lead check words limits as N ..., limit M)
- 2026-12-02, final-review (fable): test-only delta after an unproven Security proof copies the finding and fails again until FULL (skills/final-review/SKILL.md:25); decided: Out of Scope line plus TODOS.md entry, no wording change; why: preference 2, the smaller change: 0 of 202 reviews say unproven, and FULL and afk-loop's 3-round cap end the loop
- 2026-12-02, F01 (fable): test-only delta gives no rule for skill and prompt .md files (code review finding 1, skills/final-review/SKILL.md:25); reproduced: rule read from text, and wf check-review exits 0 after a skill-only commit in a scratch clone (same at Base); decided: wording fix at SKILL.md:25 defining product code by role, wf filter parked as Out of Scope plus TODOS.md; why: preference 2, the smaller change. Code review finding 2 (carried findings fail again): no change beyond F01; why: preference 2, a finding's fix is product code once F01 lands, and unproven is already parked
- 2026-12-02, P1 (fable): skills/direct/scripts/test/spec-size-test.sh may change: only as /encode-comments commits 885f5c13 and bba9183e changed it (7 comment lines removed, and the unquoted ids in the AC1 and AC2 loops split into an array with read -ra); no assertion removed or loosened; reproduced: the two diffs touch no expect line and the test prints OK at HEAD; why: preference 4, the repo rules bind (CLAUDE.md step 4 runs /encode-comments after the build)
- 2026-12-02, final-review (fable): a draft over 15 criteria refused at /spec step 3 has no written steps for the split its Fix asks for (skills/spec/SKILL.md:31); decided: Out of Scope line plus TODOS.md entry, no wording change; why: preference 2, the smaller change: step 3 hands the refusal to the owner after two rewrites, so the state has a way forward and US-1's so-that holds
