---
name: direct
description: Build an approved spec (or a short one-line task) solo or with parallel worktree workers when work splits cleanly, verify every AC with the cheapest real proof, strip added comments, and hand off to /final-review.
disable-model-invocation: true
argument-hint: "<path to spec.md> [AFK] | \"<one-line task>\" [feature-slug]"
---

# /direct

Build the feature cleanly and verify every acceptance criterion before handing off to `/final-review`. `WF` below is `${CLAUDE_SKILL_DIR}/scripts/wf`. If invoked with `AFK`, also read `${CLAUDE_SKILL_DIR}/references/afk.md`.

## Hard rules

1. **Prove every AC with the cheapest real evidence that would fail if it were false.**
   - **Real app run:** when the AC is observable and the repo has a verify skill (`WF verify-skill` prints a path), run it against the real app in one batched verify pass after building.
   - **Test:** otherwise (no verify skill, unreachable via verify, internal invariant/ordering/limit/billing rule, or a cheap test using existing helpers). See the test fail before writing the code (or add a row to an existing table test when only data differs).
   - Never prove an AC through a stand-in (prompt wording, fake model) instead of what its Then states.
2. **Never weaken or skip pre-existing tests.** The only exception is an existing test pinning a count, list, or contract that an AC intentionally changes—update only that pin and note why in the commit message (or `WF ruling` when using an index). Any other test weakening escalates to the user (`references/decide.md`).
3. **Minimal, clean scope.** Build only what the spec asks for; Out of Scope lines bind. Before writing logic, make data shapes, explicit status/state transitions (no implicit boolean state machines), and external boundary checks clear.
4. **No prose comments left behind.** Strip added comments before handoff (follow `/encode-comments` steps 1–2 in diff mode against `Base`).
5. **Queue full test runs.** Run the whole project test suite through `${CLAUDE_SKILL_DIR}/scripts/suite` (`suite --cmd "<test command>"` or `suite <index>`) so parallel sessions do not collide. Keep test output short (`2>&1 | tail -40`).

## Steps

1. **Entry & gate.**
   - **Existing spec path:** run `WF gate <spec> --direct` (checks branch, clean tree, `Status: approved`, `wf check-spec`, `.worktreeinclude`). Fix any refusal before proceeding.
   - **One-line task** (no spec path; attended only, never AFK): verify you are on a feature branch/worktree (not `main` or `WF base`), read the touched code and callers, and check fit (at most ~3 ACs, no open product/UX/data/architecture choices). If it needs grilling, stop and say `/grill-me`. Otherwise draft `docs/work/<feature>/spec.md` using `${CLAUDE_SKILL_DIR}/../spec/assets/spec-template.md`, run `WF check-spec` and any `~/.claude/checks/spec-*`, ask the user once for approval (with any open questions), then set `Status: approved`, commit `docs(spec): <feature>`, and continue.
2. **Plan & settle open questions.**
   - Read the touched code, callers, and existing test helpers first (optionally dispatching 1–2 read-only explore subagents on larger repos).
   - If the spec leaves any behaviour ambiguous or contradictory, settle it via `${CLAUDE_SKILL_DIR}/references/decide.md` before coding (escalating only items on its Escalate list to the user, and updating `spec.md` if behaviour or Out of Scope changes).
   - **Solo (default):** build directly in this session without creating an `index.md` unless running AFK (see `${CLAUDE_SKILL_DIR}/references/afk.md`) or resuming an existing `index.md`.
   - **Parallel (only when worthwhile):** if a larger feature or multi-fix round splits into 2–4 cleanly disjoint parts sharing no files, folders, or mutable state (DB tables, config, caches, locks), create `docs/work/<feature>/index.md` from `assets/index-template.md` (`P1` for shared types/wiring/fixtures, `P2..Pn` blocked by `P1`), validate disjointness with `WF parts <index>`, and commit `docs(direct): <feature> index`.
3. **Build.**
   - **Solo:** work through the ACs cleanly in logical commits, writing targeted tests (seen failing first) as you go and running only the tests your changes reach. If an AC takes more than 3 failed attempts, stop and reassess or report what blocked you.
   - **Parallel:** build and commit `P1` yourself, mark it done with `WF done`, then dispatch up to 3 worker subagents in isolated worktrees (`references/worker.md`) for runnable parts (`WF frontier <index>`). Merge passing branches with `git merge --no-ff`, resolve trivial glue conflicts (imports/wiring) once yourself, or abort and build solo on logic conflicts. Remove merged worktrees and branches.
   - **Fix round** (existing `index.md` with `todo` `F<nn>` rows, or a `Verdict: FAIL` `review.md` beside the spec when no `index.md` exists): build only the `todo` fix items—from `index.md` (marking each done with `WF done`) or from `review.md`'s `## Fix lines` when working solo without an index.
4. **Clean up.** Run `/encode-comments` steps 1–2 against `Base` to strip added prose comments (keeping licenses, shebangs, public API docs, necessary suppressions, and external-quirk notes). Also check your diff for any implicit multi-boolean state machines and replace them with one explicit status. Re-run affected targeted tests if code changed.
5. **Verify and full suite.**
   - If the repo has a verify skill (`WF verify-skill`), boot the app once and run all observable AC checks in one batched pass, capturing commands and trimmed outputs for handoff. Fix any failure and re-verify.
   - On a first build or resume (skip on targeted fix rounds from `index.md` `F<nn>` rows or a `Verdict: FAIL` `review.md`, since `/final-review` runs the clean suite next), run the full test suite once via `${CLAUDE_SKILL_DIR}/scripts/suite`. Note any pre-existing baseline failures that also fail on `Base`.
6. **Hand off.** Summarize each AC with its proof (test path or verify command/result), any decisions/rulings made (`decide.md`), and any open escalations. Tell the user: `/clear`, then `/final-review <spec path>`. (In AFK mode, print the summary only.)
