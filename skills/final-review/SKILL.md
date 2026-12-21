---
name: final-review
description: Whole-branch fresh-context review against the spec (or branch diff with no spec): clean-checkout suite, AC proof & Out of Scope check when specced, Verify, behaviour bug hunt, and security pass against Base. Fails only on real problems.
disable-model-invocation: true
argument-hint: "[<path to spec.md> | <base>] [AFK] [FULL]"
---

# /final-review

Verify that the branch works, meets the spec (or stated change in diff mode), and introduces no real bug or security flaw. Fail only on real problems—never style or refactoring preferences (put non-blocking observations under `## PR notes`).

## Hard rules

1. **Diff against the real base:** `Base:` from `spec.md`/`index.md` (or the base argument / `wf base` in diff mode), never hardcoded `main`.
2. **Read-only on product code.** Do not fix production code in this session. Record failures so `/direct` (or the user in diff mode) fixes them cleanly.
3. **Fail only on real problems:** missing/failing AC proof, failing test suite, Verify failure, out-of-scope code, confirmed security flaw, or a reproduced behaviour bug.
4. **Never invent requirements.** Unspecced design questions or escalations go under `## OPEN` for the user (`${CLAUDE_SKILL_DIR}/../direct/references/decide.md`).
5. **Keep command output concise** (`2>&1 | tail -40`, targeted reads/greps).

## Steps

1. **Gate & mode.**
   - **Spec mode** (first argument is an existing `*.md` spec path; optional `AFK`, `FULL`): run `${CLAUDE_SKILL_DIR}/../direct/scripts/wf gate <spec> --final` (checks branch, clean tree, and any `index.md` parts done). Fetch origin; set `BASE` from `spec.md`/`index.md`, `HEAD=$(git rev-parse HEAD)`, `REVIEW=docs/work/<feature>/review.md`.
   - **Diff mode** (no spec path: empty, `FULL`, or `<base>`): confirm branch is not `main`/base and working tree is clean. Fetch origin; set `BASE` to argument or `wf base`. Do not create or commit `review.md` in `docs/work/`; report the review directly in your reply.
   - **Delta vs full (spec mode):** unless `FULL` is passed, if `$REVIEW` exists and the commit after `...` on its `Range:` line (`PREV`) is an ancestor of HEAD, run a **delta** review (security, behaviour, and Verify cover only `PREV..HEAD` and callers of changed functions; the suite, proof check, and Out of Scope still cover the branch). If `PREV..HEAD` changed only tests/docs/work files, skip the security and behaviour finders and carry their previous sections forward.

2. **Start parallel checks.**
   - Launch the security pass (`references/security.md`) and behaviour bug hunt (`references/behaviour.md`) as independent subagents (unless a test-only delta).
   - Run the clean-checkout test suite in the background via `${CLAUDE_SKILL_DIR}/../direct/scripts/review-lanes` (`review-lanes --reuse <index> <BASE>` if `index.md` exists, else `review-lanes --reuse --cmd "<test command>" <BASE>`; omit `--reuse` when `FULL` is passed). With `--reuse`, it skips re-running when `suite-runs.tsv` already records a passing clean-checkout run on this clean `HEAD` (or with only `docs/work/` changes since). Otherwise it runs an isolated `.env`-free worktree first and only runs the full-checkout lane on failure to separate env-dependent breaks from real bugs. If a test fails in only one lane, run it alone 3 times—passing all 3 records it as a flake/load failure rather than a review failure.

3. **Proof & Out of Scope (spec mode only).**
   - Verify every AC in `spec.md` has real proof on this branch: either a test that exercises the AC's behaviour (not a stand-in) or a passing Verify check from step 5. Check `git log <BASE>..HEAD` for `ACs:` commit hints first to locate each AC's test quickly, then read the test itself. List any missing/weak proof under `## Missing proof`.
   - Check the diff against every `## Out of Scope` line (anything built that was excluded fails) and every `## Changes without a test` line (anything omitted fails).

4. **Security.** Follow `references/security.md`. State the key safety invariant this change relies on and prove it with a targeted test or script run against the real code (in a scratch path, not committed). A failed or unproven safety check is a security finding.

5. **Verify.** Run `${CLAUDE_SKILL_DIR}/../direct/scripts/wf verify-skill` from the repo root.
   - If it exits 1 (`not run: verify skill missing: ...`), record that under `## Verify` and `## OPEN`, and fail the review (escalation).
   - If it prints a path, read and follow that skill (resolving `${CLAUDE_SKILL_DIR}` to its folder) for each observable AC (spec mode) or changed user-visible behaviour (diff mode). Record `pass`, `fail`, `unreachable` (with rule), `not run` (goes to `## OPEN`), or `not observable`. If the branch modifies `.claude/skills/verify/`, flag those files under `## Verify` and `## OPEN` (escalation). Confirm the verify server is stopped and `git status` is clean.
   - If it prints `none`, write `not run: no verify skill` (does not fail by itself, though any AC relying solely on a run proof without a test now counts as missing proof).

6. **Behaviour.** Follow `references/behaviour.md` to re-verify each reproduced bug the finder reports, separate blocking findings from non-blocking notes, and drop anything the spec intentionally chose.

7. **Verdict & handoff.**
   - **PASS** only when suite, proofs, Out of Scope, Security, Verify, Behaviour, and `OPEN` have zero failures.
   - **Diff mode:** do not write `docs/work/`. Print the verdict, any failures/notes, and on PASS include the exact line `Security review: done (/final-review <Date>, <short range>): <findings, or "none">` for `/pr`.
   - **Spec mode:** write `$REVIEW` from `assets/review-template.md` and validate with `${CLAUDE_SKILL_DIR}/../direct/scripts/wf check-review "$REVIEW"`.
     - **On FAIL:** resolve non-escalated questions via `${CLAUDE_SKILL_DIR}/../direct/references/decide.md`, escalate any items on its Escalate list to the user (or stop in AFK), add any new ACs/Out of Scope updates to `spec.md`, and list `F<nn>` fix items in `review.md` (and if `index.md` exists, add both a `todo` table row and a matching `- F<nn>: <AC IDs or none>; files: <paths>` line under `## Parts` for each `F<nn>`, validated with `wf parts`). Commit `docs(review): <feature> fix lines`, then tell the user: `/clear`, then `/direct <spec path>`, then `/final-review <spec path>`.
     - **On PASS:** commit `$REVIEW` (plus any spec/`TODOS.md` updates) as `docs(review): <feature> pass`, and tell the user it is ready for their manual check and `/pr`.
