# Workflow skills: phase 2 decisions (2026-10-17)

## Pipeline and artifacts
All stages run inside one integration worktree, created before the grill:
`git worktree add ../worktrees/<repo>/<feature> -b feature/<feature> origin/staging`
`cd ../worktrees/<repo>/<feature> && claude --settings '{"worktree":{"baseRef":"head"}}'`
Each stage after spec starts in a fresh session (`/clear`).

| Stage | Command | Reads | Writes (committed on integration branch) |
|---|---|---|---|
| grill | /grill-me (existing) | idea | conversation only |
| spec | /spec (same session as grill) | grill conversation | docs/work/<feature>/spec.md |
| slice | /slice <spec path> | spec.md + code map | index.md + tickets/T01-<slug>.md ... |
| build | /build <index path> | index.md, ticket paths | merged slices, index.md statuses, Rulings |
| final review | /final-review <spec path> | spec.md, index.md, diff | review.md; fix tickets F01-... on failure |

## spec
- Same session as the grill; synthesize, no new interview.
- Sections: Problem, User stories (US-n with US-n.ACm in Given/When/Then), Decisions (no file paths), Out of Scope, Manual check.
- `Status: draft | approved` line; set to approved only on user approval.
- No invention: gaps written as `OPEN: <question>`. Untestable ACs rewritten measurable or marked OPEN. No approval while any OPEN remains.
- Builder check: one fresh subagent reads only spec.md, returns at most 5 questions where a wrong guess changes the build; user answers in one round.
- disable-model-invocation: true; SKILL.md <= ~60 lines; assets/spec-template.md, references/builder-check.md.

## slice (renamed from /plan: Claude Code has a built-in /plan)
- `/slice <spec path>` in a fresh session; refuses if Status != approved or any OPEN.
- No separate plan document: plan = index.md + one file per ticket.
- Slicing rules: prefactor first (no behaviour change); vertical slices each delivering >= 1 AC; infra only inside the first slice that needs it, auth as its own slice; ~100-300 changed lines per ticket; user approves slicing + blocked-by edges before ticket files are written.
- Ticket fields: Delivers (AC IDs + text copied verbatim), Blocked by, Files, Interfaces (exact typed signatures), Tests (per AC: name, file, assertions with spec values), Approach (one line per real choice), Constraints (project rules copied in), Verify (one command), Out of scope.
- Density (adopted 2026-10-17): Pocock's vertical shape, Superpowers' decision density. Bar: every line lets the implementer write exactly one reasonable thing; no bodies except undetermined algorithms; no line ranges. Extra checks: type consistency across tickets, proportion.
- index.md: Branch, Base, one line per ticket (id, title, blocked-by, status), Rulings section. Status: todo | doing | done <sha> | blocked: <reason>.
- Final check: every AC ID in spec appears in >= 1 ticket with matching text.
- Spec gap found while reading code: write OPEN to spec.md, set Status: draft, stop.
- Tickets listing the same file get a blocked-by edge.
- One Explore subagent maps code (paths + signatures only).
- disable-model-invocation: true; SKILL.md <= ~80 lines; assets/ticket-template.md, assets/index-template.md, references/slicing.md (rules + one horizontal-to-vertical worked example).

## build
- `/build <index path>` in a fresh session. Refuses unless current branch == index Branch and tree is clean.
- Setup check: required allow rules (git, project test command, skill script) present in .claude/settings.json; if missing, print exact lines and stop.
- Frontier: dispatch every todo ticket whose blockers are done, in parallel, max 3, with isolation: "worktree".
- Implementer (Sonnet, model passed explicitly): input = ticket path + integration SHA. Per AC: failing test -> run, confirm fail -> commit `test(US-n.ACm): red` -> minimal code -> commit green. Refactor when all green, run Verify. Max 3 attempts per AC; frozen tests; maxTurns as backstop. "One test per acceptance criterion is required; this overrides any instruction to minimise tests."
- Report (<= 10 lines): STATUS, TICKET, BRANCH, COMMITS, VERIFY, BLOCKER (split | clarify | ask-user + one sentence).
- Blocked: clarify -> answer from spec or ask user; split -> propose to user; ask-user -> ask. Log every ruling in index.md. Resume same implementer via SendMessage.
- scripts/check-red-green.sh <base> <branch> "<verify>": fail expected at each red commit, pass at HEAD, no test file changes after its red commit (except later red commits); prints failure line per AC. Run by lead before review; failure goes back to implementer.
- Reviewer (Opus, model passed explicitly): input = ticket path + diff range, never the implementer report. Checks: no existing test edited/deleted, no skip/xfail/hardcoding; diff inside Files + out-of-scope; Missing / Extra / Misunderstood vs ACs; reads failure lines from the script. Flags only correctness and stated requirements. Fixes go back to the same implementer; re-review scoped to the fix diff; max 2 rounds then escalate to user.
- After pass: merge --no-ff into integration branch, re-run Verify there, mark done <sha>, commit index.md, remove the worktree. Merge conflict or failing post-merge Verify: revert, mark blocked. Lead never fixes code.
- disable-model-invocation: true; SKILL.md <= ~80 lines; references/implementer.md, references/reviewer.md, scripts/check-red-green.sh.
- Gap fixes (2026-10-17): /slice adds blocked-by edges for any shared resource (file, table, route, config key, consumed interface), not only shared files. /build runs the full suite (index Test command) after every merge instead of the ticket's Verify; failure resets the merge and blocks the ticket.
- Added in build (2026-10-17): report carries WORKTREE (pwd) for the script; setup requires `.worktreeinclude` for ignored files tests need (verified in Claude Code 2.1.301 binary); implementer checks HEAD == BASE first; test changes in fix rounds only when a finding says the test is wrong, as `test(US-n.ACm): fix per review`; fix-round script runs scoped to BASE = last reviewed head. Script probed on 4 fixtures (good, fake red, weakened test, failing HEAD): all correct.

## final-review
- `/final-review <spec path>` in a fresh session inside the worktree.
- 1. Each US-n.ACm has a red commit: `git log origin/<base>..HEAD --grep`.
- 2. One full test-suite run at HEAD.
- 3. Judgment: does each AC's test actually test what the AC says?
- 4. Out of Scope check against the diff.
- 5. Security pass on origin/<base>...HEAD (base from index.md) with Anthropic's claude-code-security-review prompt copied into references/security.md. Verify the prompt against a known vulnerable diff in phase 3.
- No /code-review inside it (per-ticket Opus reviewers cover correctness). Not needed after it either: see the 2026-11-29 entry.
- Writes review.md. On failure: each finding becomes a fix ticket F01-... appended to index.md as todo; untestable findings go to review.md as OPEN for the user. Then /build, then /final-review again. Done only when review.md passes.
- disable-model-invocation: true; SKILL.md <= ~60 lines; references/security.md.
- Built (2026-10-17): security.md adapts anthropics/claude-code-security-review .claude/commands/security-review.md (commit c19afa74097b, MIT, license copied as references/security-LICENSE): finder subagent, parallel false-positive filter subagents, keep confidence >= 8, base = index Base. Security fix = new AC added to the spec (with approval) + F-ticket, so /build needs no change. Probes: finder caught a planted f-string SQL injection (0.95) and returned NO FINDINGS on the parameterized version; step 2 grep loop flagged exactly the missing AC. Filter step not probed separately.

## Ponytail
Leave on. Its SubagentStart hook injects into every subagent (~3 KB each). Skills do not depend on it. Scope with PONYTAIL_SUBAGENT_MATCHER if cost matters.

## Guard ACs and Sonnet ticket reviewers (2026-10-27)
- An AC already true before its code (size guard, regression guard, shared code an earlier green covered) commits `test(US-n.ACm): guard` with a `Mutation:` line in the body, no green. check-red-green.sh requires it to pass and to name a mutation; wf red accepts it. /slice marks expected ones `(guard)` on the Tests heading; unplanned ones are allowed and the reviewer checks them. Why: one feature logged 7 pass-on-arrival rulings and one final-review FAIL (US-4.AC1/AC2) from this alone.
- Per-ticket reviewers run on Sonnet as a trial; /final-review and its security finder stay on Opus. Why: Opus was ~75% of that feature's $15.45. Count escaped bugs on features built after this date before keeping it.

## Delta final review (2026-10-28)
- A /final-review re-run after a FAIL re-judges only fix work since the last review's HEAD (PREV): ACs with a new red/guard commit, a touched test file, or a touched ticket file; the security finder diffs PREV...HEAD and checks callers of changed functions. Red commits, full suite and scope still run on the whole branch. Other AC rows carry over; `Mode:` line in review.md records which.
- Why: the old re-run repeated the Opus AC check and security pass on unchanged code. Both late-round finds checked (F03 on two earlier features) sat in the AC or story the previous fix had touched, so delta would have caught them. Lost: the "second fresh look" at untouched code. Count bugs escaping delta runs over the next 3 features before keeping it.

## Structure step (2026-10-28)
- /final-review step 5b: advisory structure pass (wf size: file crosses 1000 lines or grows 100+ while over; duplicate helper; wrong layer; feature branch in a shared flow). Max 5 findings under ## Structure in review.md; never a fix ticket or FAIL. Taken from Cursor's thermo-nuclear-code-quality-review, minus its "restructure the codebase" ambition (conflicts with Out of Scope). Review after 3 features: switch to blocking if findings were real, delete if noise.

## Decisions get an AC example (2026-10-29)
- /spec step 3: every Decision line stating observable behaviour (refusal, default, error, meaning of an empty result) gets at least one AC example, or OPEN. Builder check also asks for Decision lines no AC shows.
- Why: ai-search-mcp's escaped bug (PR #339, a custom org_type that reaches no tier returned 0, reading as "none exist") broke spec Decision line 69, which had no AC, so no ticket, reviewer or /final-review checked it. Same idea as Specification by Example's "rules with no examples" check. Example per rule, not the rule restated, to avoid stating it twice.
- Review after 3 specs: count ACs added this way and whether any escape still came from a Decision line.

## Trial tallies
- Sonnet ticket reviewers, 2026-10-29: 3b, ai-search-mcp. 0 escapes blamed on the reviewer; 1 spec-gap escape (PR #339).
- Delta final review, 2026-10-29: 1/3 features (ai-search-mcp). 0 escapes.
- /unblock (2026-10-29): afk-loop stops on a blocked ticket and prints a paste command that opens claude on `/unblock <index>`. It re-checks the AFK pick against the code (the T18 pick would have changed app behaviour and a deliberate test), asks one ticket at a time, and writes the ruling into the ticket file, because implementers never read the index.
## Quality reviewer per ticket (2026-11-09)
- /build step 4 runs a second Sonnet reviewer beside the ticket reviewer, prompt in build/references/quality-reviewer.md. It blocks on 3 things: a test that cannot fail, ticket-stated behaviour no test would miss, and production logic duplicated from the repo. Rule breaks, structure and duplicated test helpers are logged with `wf ruling`, never blocking. Fresh agent per ticket, also inside chains.
- Why: an audit of one repo's tests found always-pass tests that came in through red and guard commits and passed both the Sonnet ticket reviewer and the Opus final review. reviewer.md checks the diff against the ticket and says "no style", so nothing asked for test strength. A guard's `Mutation:` line is prose nothing runs (a9ed077f7 mutated its own golden JSON and passed).
- Replay experiment, 12 past tickets (4 always-pass tests, 4 duplicates from step 5b, 4 clean), blind prompts, $18.87 of subagents (prices guessed, tokens measured):
  - Executed mutation per AC (Sonnet, $0.59, 118s per ticket): 0/4 always-pass tests, 0/4 duplicates. It mutates what each AC says, so a vacuous test sharing a commit or AC with a good one is never looked at (c01, c09, c03). It did find 2 weak assertions the reviewer missed. Not adopted.
  - Quality reviewer, Sonnet ($0.51, 52s): 3/4 always-pass tests, 3/4 duplicates plus 1 partial. Raised findings on 3 of 4 clean tickets; 6 sampled, 5 true as stated, 1 overstated (checked against the code).
  - Same prompt on Opus (3 tickets, $1.88): nothing Sonnet missed.
  - Missed by every arm: a test that compared a result with the test's own dict.
- BLOCK/LOG split proposed by Claude from the 6 sampled findings, approved by the user (2026-11-09): duplicated rule, untested tie-break, golden test proving only a fixture, charge test without quote assertions -> block; duplicated test helpers -> log.
- Review after 3 features: count BLOCK findings fixed vs judged noise, fix rounds added per ticket and their cost, and any always-pass test that still reaches /final-review. Drop to LOG-only if more than a third of BLOCK findings are noise.

## build/SKILL.md trimmed (2026-11-13)
- Serial mode and AFK mode moved to build/references/serial.md and afk.md, read only when that mode is on. Reasons moved out of the skill into this file. 1,827 words to ~1,150. No behaviour change intended.
- Reasons that used to sit inline: the frontend suite is skipped on backend-only merges because it costs ~166s and only showed flaky failures (measured 2026-10-29). AFK's 3-merge context budget: resumed implementers reached 123-125k tokens after 2 tickets and 139-144k after 3; build leads stayed at 58-99k with 3 merges (measured 2026-10-28). Opus defaults: see the 2026-11-11 section.

## Fewer questions to the user (2026-11-13)
- Every user ruling (build rule 6, /unblock, /final-review) ends `pick: <recommendation>; chose: <answer or "pick">`. Why: 52 user rulings across 22 features, 0 recorded whether the recommendation was taken, so no category could be automated on evidence.
- Build rule 8 widened: the lead rules on updating an existing test that pins a count, set, list or contract the ACs change (no assertion removed or loosened), and on env fixes in Verify (python to python3). It writes `Ruling <date> (lead): <test> may change: <what>` into the ticket's Approach; reviewer.md and implementer.md accept exactly that change. Raising a size limit (a `*_CHARS_MAX` constant) stays the user's: it is a budget, and auto-raising it ratchets. Why: ~12 of 52 user rulings were this kind (keyword count, rough).
- /final-review (not AFK) writes AC, removal and clean-checkout fix tickets without asking; the user is asked only new AC wording and build-or-decline per structure ticket.
- Not done: AFK proceeding on its pick. Risks: later tickets build on a wrong pick; the model judging "low risk" is the one that picked wrong (T18); a long veto list gets rubber-stamped. Revisit after 3 features of pick/chose data: automate only categories where chose == pick every time.

## PR review comments fed back (2026-11-16)
- Read all 41 reviewer comments on the last 25 merged PRs. Repeat causes: copy that contradicts the code (7+), the no-signal rule reversed (#391, #407, #406), stale branch vs staging, owed items.
- quality-reviewer.md gains BLOCK check 4: copy that says something the code does not do (LOG renumbered to 5).
- /pr fills "Security review" from review.md's Security section and Range instead of writing pending; it says "not covered" only when source changed after the range.
- The product repo's own rules files gained 6 tool-text rules and utf-8 reads.
- Review after 3 PRs: count reviewer comments in these categories.

## Behaviour pass in /final-review (2026-11-19)
- Read 67 reviewer comments on 34 PRs. Four heads the reviewer asked changes on had passed /final-review at that sha (#424 7ffe43566 and 175fc6bf7, #426 d057c652e, #407 5361744b9). The blocking findings were states no AC listed: a step that ran and found nothing, finished but not marked, a reopened chat, a charge then an error.
- /final-review step 6c (new, references/behaviour.md): one blind subagent lists the states the diff branches on and must reproduce each bug with a probe; at most 5; each fails the verdict and becomes a new AC plus F ticket, the security route. Reverses "No /code-review inside it" (2026-10-17) for reproduced bugs only.
- Not added, on purpose (80/20): a staging merge check, a removed-test ledger and a CHANGELOG check already run in /pr through the repo's pre-push script; copy vs code is quality-reviewer BLOCK check 4 (2026-11-16). Their effect is not measured yet.
- Not tested: a whole run with 6c. Replay on #426 at d057c652e and score against the reviewer's 2026-11-12 list (8 items) and count extra findings as noise.
- Review after 3 features: 6c findings fixed vs noise, minutes added, reviewer comments still in the four categories above.

## /pstack:no-comments before /final-review (2026-11-20)
- /build Finish, /direct step 7 and global CLAUDE.md step 5 hand off `/pstack:no-comments diff against <Base>` before `/final-review`. Plugin: `pstack@cursor-plugins` (Lauren Tan, v0.15.46, user scope, no hooks; every skill but setup-pstack is manual-only).
- Why after the build: per-ticket runs in parallel worktrees would collide at merge. Why before the final review: it edits code (deletes workarounds, may add a type, test or lint), and /final-review reruns the suite and security pass on that.
- Base is named because the skill and its comment-sicko agent default to `main`, which lags `staging`.
- AFK unchanged: encoding a constraint waits for interactive approval, so afk-loop does not run it.
- Watch: comment-sicko keeps only 5 exception kinds (license, foreign-dependency gotcha, prettier-ignore or pedantic lint suppression, public API doc, issue/RFC link). Our-code "why" comments die. Not tested: no run yet. Backup: `~/.claude/backups/skills-2026-11-20-pre-no-comments`.

## /encode-comments wraps no-comments (2026-11-20)
- Replaces the raw `/pstack:no-comments` hand-off. New user skill `~/.claude/skills/encode-comments`: reads pstack's no-comments SKILL.md from the plugin cache (a user-invoked skill cannot fire another) and overrides it: any comment stating a rule becomes a red-proven test or lint rule before deletion, whatever its wording; trivial flags only, the rest reported; one suite run. Global CLAUDE.md Code rules gained "Enforce with a check".
- Why (measured 2026-11-20, read-only dry run on one PR): Comment Sicko killed 24 of 34 added comments and raised 19 MUST KILL flags. Raw no-comments would attempt all 19 refactors before /final-review, and its step 5 offers encodings only for "do not remove" wording, so two rules stated in comments and one lint-suppression reason would be deleted with no test.
- A rule no in-scope check can hold is deleted (the user's pick 2026-11-20, pstack's default) and recorded in an empty `chore(comments): unenforced rules` commit body, so it outlives the session.
- Order: Sicko's deletions are committed before encoding, so the red-proof `git checkout -- <file>` reverts only the deliberate break. Tests must run under the project's test command.
- /final-review: new test files show up in `wf scope` (step 5) as unplanned files to read; they fail only if an Out of Scope line excludes them. afk-loop runs `/encode-comments <Base> AFK` between /build AFK and /final-review AFK every round (fix tickets add comments too); Base is the first word of the index's `Base:` line; uncommitted changes after it stop the loop with a notification.
- Not tested: no run yet.
- Path mode (2026-11-20): `/encode-comments <paths...>` scopes to every comment in those files, for one-off cleanups of merged code (first target: one backend package, 158 comments + 2 suppressions measured). Base is HEAD at start; it ends with a PR plus /security-review, since no /final-review follows.

## Three prose rules became checks (2026-11-21)
- /build rule 3 (model on every dispatch): `build/scripts/require-model.sh`, a PreToolUse hook on Agent registered in build/SKILL.md frontmatter, so it runs only in a session that invoked /build (until /clear). Why: settings env CLAUDE_CODE_SUBAGENT_MODEL=sonnet ran any dispatch without a model on Sonnet, silently. Probed headless with a test skill carrying the same hook: the no-model call was blocked, the haiku call ran.
- Red and guard commits touch test files only (reviewer.md:18): check-red-green.sh FAILs one that touches a non-test path (`test_re`: test dirs, fixtures, test_*.py, *_test.py, conftest.py, *.test/spec.js/ts). check-red-green-test.sh gained two FAIL cases; its "touches code runs all" case now uses a frontend test file. Red first, then green.
- AFK never asks (afk.md): afk-loop passes `--disallowedTools ... AskUserQuestion`. afk-loop-test.sh logs the fake claude's args and asserts it, plus /encode-comments <Base> AFK before each /final-review.


## Final review grades each test yes or no, on proof (2026-11-27)
- `partly` is gone and no AC row can be waived. A `no` row's Note is `Mutation: <patch beside the review>; <test command>`; `wf check-review` holds that shape, and the new `build/scripts/check-mutation` applies each patch in place, re-runs the command and puts the tree back. A patch the tests catch is not a `no`.
- Why (measured 2026-11-27, 32 features in the product repo): 46 of 104 fix tickets were test-only gaps from AC rows, and the owner waived 20 rows by hand, 8 of them "a sentence in the step text has no assert" on one feature.
- Logic only: under an unqualified "show a break the tests miss" rule those 8 would all have become forced fix tickets. A patch whose Python files match once every string is blanked is wording, which mutate-copy already judges, and check-mutation rejects it.
- Limits: the wording comparison is Python only (other files count as logic); a `yes` is not checked.
- Review after 3 features: count `no` rows, patches the script rejected, and fix tickets written.

## /direct builds any size from parts in the index (2026-11-27)
- /direct takes a spec of any size and writes no ticket files. The index gains `## Open questions` (each answered by the decide.md Fable subagent before any code, the answer on the question's line) and `## Parts` (one line per table row: its ACs, at most 13, and the files it owns). At most 6 ACs: one session, one part, as before. More: the session orchestrates helpers per runnable part in their own worktrees, merges with `git merge --no-ff`, writes no AC code, then one quality review (quality-reviewer.md plus the implicit-state-machine row the ticket reviewer held) on the whole change.
- Why (measured 2026-11-27, independent scorers on 4 replays of 3 past features): planning docs 1,913 lines with tickets vs 56 without; every AC met; tests about as strong. Of 6 bugs only the replays had, 5 came from a spec point the original run stopped to settle and the replay decided alone, hence Open questions first. In a parallel replay a lead with 2 helpers and a 25-line split list matched the ticketed build's time (37 vs 36 min commit span; the ticketed build ran its 5 tickets one after another), 0 merge conflicts, quality reviewer 0 blocks in 2 min.
- Checks: `wf gate --direct` drops the 6-AC limit; `wf questions`, `wf parts` (every AC in exactly one part, at most 13 per part, a file shared by two parts needs a blocked-by path) and `wf lead` (first-parent, non-merge commits in Base..HEAD: no `<type>(US-n.ACm)` subject, at most 40 changed lines outside the plan folder). `check-red-green.sh <wt> <base> "<verify>" <index.md>:<part>` reads the part's ACs for its delivers line. afk-loop runs `/direct <spec> AFK` for an index with `## Parts` and no `tickets/` folder.
- Owner defaults: lead limit 40 lines, part limit 13 ACs (the largest part a helper built in the replays), solo limit 6 ACs.
- /slice, /build and their checks stay on disk unchanged as the fallback. Review after 2 real features through /direct, then delete the ticket path.

## /quick merged into /direct; installer prunes dead links (2026-11-28)
- `/direct` takes an approved spec or a one-line task. Step 1 runs `wf entry` on the raw argument: a quoted argument is always `task`; unquoted, an existing file is `spec` (as before), a missing `*.md` path, no argument or a task with `AFK` is refused with a Fix line, anything else is `task`. The task path lives inside step 1 (no step renumbered): it writes a spec of 1-3 ACs, asks once, commits on a yes, runs `wf gate <spec> --task`, then continues at step 2 with Open questions `none`. `/quick` is deleted with no stub; `wf gate --quick` is renamed `--task` with no alias.
- Why: two commands for one job, and /quick carried a check that existed only to catch /direct being renumbered under it.
- check-refs moved beside /direct and pins only the 4 /spec items the task path cites by number (hard rules 3, 4, 5; step 3 with its `spec checks:` line).
- install.sh now removes, on every run, a link directly inside `~/.claude/skills` or `~/.claude/hooks` whose stored target is an absolute path under this checkout that no longer exists, printing `pruned <link>`; relative links, links outside the checkout and real folders are left alone. Why: deleting /quick would otherwise leave a dead command.
- Checks: `skills/direct/scripts/test/no-quick-test.sh` fails if `skills/`, README.md, CLAUDE.md or install.sh name /quick, or a quick skill folder exists. This log and past work folders are history and are not searched.
- Not tested: the task path's judgement rules (fit, never guess, Out of Scope) beyond the 3-AC gate; held by the spec's Manual check. Skillshare installs are cleaned by hand.

## Verify skill can live outside the repo (2026-11-28)
- /final-review step 6b looks for the verify skill in order: the repo's own `.claude/skills/verify/SKILL.md` (wins, unchanged); else the file named by `git config --get constack.verify`, if it exists; else `not run: no verify skill`, verdict unaffected. The own-check flag on `.claude/skills/verify/` in the branch diff is unchanged.
- Why: a product's verify skill moved into a private overlay so the workflow tooling owns the boot and drive scripts; the product repo keeps only the list of tools its checks may call, beside the test that keeps that list complete. A skill found globally would run in every repo and its `not run` row would block PASS there, so the lookup is gated per repo by the config key, which the overlay's installer sets.
- A skill read by path does not get `${CLAUDE_SKILL_DIR}` filled in, so 6b says to read it as the folder holding that SKILL.md.
- The lookup moved from prose into `wf verify-skill` (2026-11-28). Why: on a machine without the overlay (config unset, or naming a file that is not there) the prose lookup fell through to `not run: no verify skill` and the review passed with verify silently skipped. Now, if the config names a missing file, or it is unset while git tracks files under `.claude/skills/verify/`, it prints a `not run: verify skill missing:` line with a `Fix:`, and `wf check-review` fails a PASS that carries it. Only the exact `not run: no verify skill` (optionally followed by a note) leaves a PASS standing.

## The tests run on Linux too (2026-11-28)
- Measured on Linux (GNU sed 4.9, bash 5) before the fix: 4 of 27 test scripts failed, 102 FAIL lines (wf-test 54, wording-test 30, check-mutation-test 10, afk-loop-test 8). The scripts under test were fine; every cause sat in the tests.
- Causes: 27 BSD-only `sed -i ''` calls (GNU reads `''` as the script) in wf-test, check-mutation-test and afk-loop-test; afk-loop-test's fixture repos had no git identity, which git on Linux will not guess from an empty account name; wording-test linked a venv python by symlink, and a symlinked venv python runs as the base python without the venv's pytest.
- Fixes: a `sedi` helper in `lib-fixture.sh` (`sed -i.bak` then remove the backup, the same on both), a local git identity, an exec wrapper for the venv python as the other wording cases already used.
- Also changed, not a Linux failure: the afk-loop fake claude wrote its fix row with `\n` in a sed replacement, which GNU reads as a newline; it is now a backslash-newline, the POSIX form. Not yet run on macOS.
- A python with no pytest now fails with one line and a `Fix:` instead of printing SKIP and passing.
- Held by: `test/lint-portable.sh` (fails on in-place sed with no backup suffix, with its test) and `test/run-all.sh <python with pytest>`, which runs the lint and every test script and fails on any FAIL or SKIP line.

## /code-review is not needed after /final-review (2026-11-29)
- `/code-review` is not needed after `/final-review`, and no stage tells the owner to run it. Why: the owner still ran it because it caught breaks of "no implicit state machines", wrong values on the normal path, bugs whose damage is only in what the code saved or sent, and bugs that need two calls or timing to show (issue 13).
- The state-machine check (`skills/build/scripts/state-machine`) runs at the final review's structure step and flags a file that adds two or more mode fields with a yes/no or empty marker; each flag is logged and graded `real` or `false alarm`.
- The behaviour pass gains three additions: the normal path returning the wrong value; what the code leaves behind (data saved, messages sent, outside calls made, and for a script what it prints, its exit and the files it writes); and harder reproduction (two calls at the same time, a change between two calls, a controlled clock) before a bug is dropped. These bugs use the existing money/common sorting.
- Dropped on purpose: cleanups and style fixes (use `/simplify` by hand; issue #16), `/code-review`'s low-confidence findings, and bugs no script reproduces, even timing bugs.

## No tests for removals and wording (2026-12-01)
- A test must fail for something a user or caller would notice: what the code returns, prints, saves or refuses. The owner's code rule "Enforce with a check" now says so, and names three kinds of test not to write: a removed thing staying removed, the wording of a prompt, skill or doc, and a constant equal to its own value.
- Why: every AC got a failing test, so an AC that said "the old prompt no longer exists" or "the instructions say to reuse a helper" became a test that failed only when someone typed the old thing back or reworded a sentence. They cost an edit on every rewording and caught nothing a user would notice: about 400 of 3,200 test lines here, and about 110 of the 922 test functions the app repo's last 30 PRs added. Three rules wrote them ("something we never want is a test", "every AC gets a test", and the wording check's assert on every rule sentence); deleting the tests alone would bring them back on the next spec.
- Specs get a `## Changes without a test` section of `- removal: ` and `- wording: ` lines with no ids. `wf check-spec` flags an AC whose When is only a reading or whose Then only says a thing stays removed, and a line in that section of any other shape; the model rule's Fix now points its rule there and its AC at the eval. `wf parts` takes `none (removal)` and `none (wording)` on any part or fix line, and flags a bare `none` or another kind. /direct builds such a part as one commit with no test; /final-review checks each line against the diff and lists a new test of a banned kind as a structure finding; /encode-comments records such a comment as unenforced.
- Removed: the wording check (mutate-copy, review-lanes' wording lane, check-red-green's wording mode, `wf mode wording`, /direct's Copy check, /final-review's Copy paragraph) and the tests the spec named. Kept: check-mutation still refuses a `no` grade for a patch that changes only wording, and its Fix no longer names mutate-copy. Approving a spec's removal lines is the owner's decision to delete the tests they name; /direct logs each and does not stop to ask.

## Smaller specs and smaller re-reviews (2026-12-02)
- Measured on one feature of 70 criteria: three working days and about 548 million tokens. It passed the final review three times, and each pass was followed by a full re-review of the whole branch because a small change came in afterwards. Those full re-reviews judged every criterion again and cost about 20 hours on the clock. The spec also carried criteria about tests and CI, and one criterion per input case, which gave 4 test lines for each product line.
- A draft spec over 15 criteria is refused by `wf check-spec`, with a `Fix:` to split it into smaller specs, each its own pull request. An approved spec is not counted, so a fix line or scope change never blocks the build or the review. There is no waiver. Gives up: a big feature can no longer be one pull request.
- Delta after a PASS: the final review runs as a delta whenever the previous review's end commit is an ancestor of HEAD, PASS or FAIL. `FULL` still forces a full run; the suites, the red-commit check and the Out of Scope check still cover the whole branch; the unattended loop still forces a full run after the base branch is merged in. Gives up: a second look at criteria nobody changed. On the measured feature that second look found about 10 tests too weak to catch a break, in the 2 December run none of them a product bug.
- A delta whose changed files are only tests, docs and work files dispatches neither the security finder nor the behaviour finder and carries their Security and Behaviour sections from the previous end commit. Gives up: a security or behaviour look at a test or doc change, which cannot change what the product does.
- /spec writes no criterion about a test, a CI job or a test helper, and writes cases that differ only by input as one criterion naming every case, tested with one table. Gives up: a test-only requirement now has no criterion of its own, so the grader does not check it by id; and a case named inside a table criterion is graded with that criterion, not on its own row.

## /pr opens the draft without a preview (2026-12-08)
- `/pr` pushes and opens the draft PR as soon as its checks pass, with no "go" step. Why: the owner reviews the PR on GitHub and asks for edits afterwards, so the terminal preview was a wait with no review in it.
- `/babysit` runs `/pr` when afk-loop ends in PASS, so the draft is open by the time the owner looks.
- `/pr` still stops without pushing on a failed step-1 check or a `check-affected` failure after 2 tries. A source diff over 800 lines no longer stops it; the split is proposed in the report instead.
- Gives up: a look at the title and body before the branch and PR are visible to the team. The PR is a draft and its body can be rewritten with `gh pr edit`.
- Not held by a check: the steps are skill wording.

## The spec check allows gaps in AC numbers (2026-12-08)
- Within a story, AC numbers must rise, but may skip numbers: AC1, AC2, AC4, AC10 passes; a lower or repeated number fails with "out of order, must be above ACn" and a Fix: line. Why: on ai-agent-pr5, US-2.AC5-AC9 were dropped after many commits were named with those ids. /final-review finds tests by AC id in commit names, so renumbering would point it at the wrong commits, and a retired number is never reused.
- Story numbers stay strict (US-1, US-2, ... with no gap). Why: no branch has retired a whole story yet, and a missing story is more likely a typo than a retirement.
- The `- US-n.ACm: removed (<who>, <date>: <why>).` form still works and is still the way to record who dropped an AC and why.
- Gives up: deleting an AC line no longer fails the check, so a dropped AC can leave no record of who dropped it or why.

## Shorter tests (2026-12-08)
- Measured on app PR #510 (2,011 added test lines): 309 lines came from 4 `fix per review` commits, each in a new test file; 98 assertions carry a `Fix:` message, about 192 lines of wrapping; 184 lines sit in blocks of 6 or more lines copied between test files; per-file helpers and fake servers are 351 lines. The last 11 app PRs (#501 to #517) added 5.6 test lines for each code line. Target: under 3.5.
- A `test(US-n.ACm): fix per review` commit may add lines to a test file after its red commit. Why: a new file per review fix copied the setup again. The frozen check still fails it when it changes or removes a line, or adds a skip marker (`.skip(`, `.only(`, `.todo(`, `pytest.mark.skip`, `xfail`), the one way adding lines can weaken a test.
- The final review runs `dup-test-blocks`: 6 or more non-blank, non-import lines in a row that the branch adds to two or more test files of the same language. Why: the rule "import a helper the tests already have" was live from 2026-12-01, and #510, built from 2026-12-04, still had 851 setup lines in 7 files. Wording alone did not hold.
- Parts that test the same screen or route get their shared setup as an earlier part. Why: #510's rename and delete parts were built at the same time and each wrote its own fake server.
- The `Fix:` text belongs to checks and lint rules, not to assertions in product tests: no skill asked for it, and the code rule was the only line naming `Fix:` (inferred).
- /spec names a case only when the code could treat it differently. Why: #510 has 49 test runs for 10 ACs, and 11 repeat another.
- Gives up: copied `vi.mock` calls are not flagged (vitest needs one per file), and open PRs keep their tests. Expected saving is 25% to 40% of added test lines (a guess); the next app PR measures it.

## Fewer review rounds: copied test code is fixed in the build, and full runs leave a record (2026-12-09)
- Measured 2026-12-09 on six merged app features (ai-agent-pr2, pr3, pr4, pr5, a3-look and durable-limit): 8 review rounds changed zero product lines and took 636 minutes of clock time between one review and the next. 9 of the 48 fix lines behind those rounds were a test helper or block copied into two test files. The six features were reviewed before the four fixes of 2026-12-08 and 2026-12-09 merged (the fix-loop stop, the batched break tries, shorter-tests and loop-cost), so how much of the problem is left is not known.
- The build's Suite step (solo step 5, orchestrated step 8, first build and every fix round) runs `dup-test-helpers`, `dup-test-blocks` and `state-machine` against the Base before the full run, without `--log`. Why: only the final review ran them, so each finding cost a whole review round. A printed line is fixed in that round; a line the builder judges a false alarm is left for the final review, which runs the three checks again and grades what is left. Not held by a check: the step is skill wording, and the final review's own run of the three checks still holds the rule.
- Every full run through `skills/direct/scripts/suite` appends one line to `suite-runs.tsv` in the repository's shared git folder (`git rev-parse --git-common-dir`), so all worktrees write one log and nothing is committed. Why: a count of repeated full runs could not be trusted (two counting methods gave 120 and 17), because no run left a record. The 9 tab-separated fields: start time, end time, seconds waited, kind (`single`, `full` or `clean-checkout`), commit, `dirty: yes` or `dirty: no`, exit code, the checkout's folder, the Test command (last, because it may hold spaces).
- Choices the spec left open: times are UTC (`2026-12-09T10:00:00Z`), so a clock change cannot reorder two lines. The start time is taken after the wait, when the Test command starts; the wait has its own field. The commit and `dirty` are read after the wait and before the Test command, so a long wait or a file the tests write cannot change them. An untracked file that git does not ignore counts as `dirty: yes`. Of the final review's two records, `full` holds the seconds waited and `clean-checkout` holds 0, so a sum over the log counts a wait once; `clean-checkout` names the reviewed checkout's folder (its own folder is temporary) and is always `dirty: no`.
- A run log that cannot be written never fails a run: the Test command runs, its exit code is kept, and one `WARN suite:` line with a `Fix:` names the log. A run that refuses to start (bad index, or the 60-minute wait limit) writes no record.
- Gives up: the full runs `check-red-green.sh` makes itself take the turn but leave no record, so a count from the log misses them. Nothing reads the log yet (to-do item "Run report"), and no run is skipped because of it.

## A review round of test-only fixes is built by the final review itself (2026-12-09)
- When every fix line a /final-review writes changes only test files (an AC whose test missed a break, a test that fails in a clean checkout, or a test helper or block copied between test files), the review builds them in the same session (new step 8b) instead of handing them to /direct, then reviews again as a delta run. Why: 8 review rounds on six app features changed zero product lines and took 636 minutes between one review and the next (measured, see the entry above). Building the ai-agent-pr6 test fixes inline cut that wait (observed by the owner, not measured).
- The review never grades a test it wrote itself: in the second run, every AC this session wrote a test for goes to a grading agent, even with one part. At most one such round per session. AFK runs use it too, and afk-loop needs no change: a PASS ends the loop, and a second FAIL or a line that needs product code leaves fix lines `todo`, which the next round's /direct builds. The inline round does not use up one of the loop's rounds.
- Not held by a check: step 8b is skill wording. Each line still gets /direct's fix-line check and breaker, and the second review's full suite and clean-checkout suite cover the round.

## /encode-comments deletes comments and only suggests checks (2026-12-10)
- The skill no longer turns every rule a comment states into a red-proven test with a `Mutation:` line. It deletes the comments the branch added (keeping license headers, shebangs, style-only suppressions, public API doc comments and notes on outside quirks), writes a check only when it is a few lines in a file the test command already runs, and otherwise lists the rule as a one-line suggestion in its report. It runs the suite only when it wrote a check or changed a non-comment line. It no longer reads pstack's no-comments skill or spawns Comment Sicko, so it needs no plugin. Why: fewer tests, fewer tokens, and a lighter stage; it matches pstack's no-comments, which offers an encoding only for claimed constraints. The test-count and token savings are not measured.
- CLAUDE.md's "Enforce with a check" now asks for a check when a rule matters and the check is cheap; a comment or prompt line holding a rule is no longer a gap that must be closed.
- Gives up: suggestions from an AFK run live only in that session's log (the empty `chore(comments): unenforced rules` commit is gone). The name stays `/encode-comments` and the stage keeps its place before /final-review: a rename or a fold into /direct or /final-review would change afk-loop and its test, for no saving beyond one `/clear`.

## The final review no longer grades each AC's test (2026-12-10)
- Removed from /final-review: step 4's per-AC grading (grading agents and `references/grader.md`), step 7's `check-mutation` call, step 8's Repeats and step 8b's test-only round. Removed with them: `repeat-check`, `try-breaks` and their tests, the review template's per-AC table and its `mutations/` folder, and `wf check-review`'s checks on that table. The template gets a `## Red commits` section for `wf red`'s lines. Steps renumber: Out of Scope 4, Structure 4b, Security 5, Verify 5b, Behaviour 5c, Write 6, On FAIL 7, On PASS 8.
- Kept: the red-commit check (`wf red`, `check-red-green.sh`), both suites, Out of Scope, the structure checks, the security pass with its proof of the one safety fact, Verify, the behaviour finder, delta runs, and `check-mutation`, which /direct's Breaker still runs. The Breaker brief now holds the six mistake types it used to read from `grader.md`.
- Why: /direct's Breaker already makes a production change against every AC during the build and sends a missed one back for a test; the grader repeated that work. 46 of 104 fix tickets were test-only gaps from AC rows (2026-11-27), and 8 review rounds changed zero product lines over 636 minutes (2026-12-09). The last 11 app PRs added 5.6 test lines per code line (2026-12-08). The heads a reviewer blocked after a PASS failed on states no AC listed, which grading per AC cannot see (2026-11-19), and executed mutation per AC caught 0 of 4 always-pass tests in the replay (2026-11-09).
- Gives up: a second, independent check, after the build, that each AC's test catches a break. The Breaker's grade is the only one, and a weak test it passed now reaches the PR.
- Deferred to its own change: proof in place of a test for every AC. Every "AC needs a red test" rule in /spec and /direct is unchanged.
- Level: overruled by the owner to build directly; no spec or final review.

## A trim check before a spec is approved (2026-12-10)
- Measured on one app spec: 14 criteria against a plan that guessed one day. A read of the spec and the code after approval found two cuts, and the owner took both: 13 criteria, five of them smaller, and no new write to stored data. The grill had priced every item added on purpose; the extra came from one answer that sounded like a detail and forced a write to the saved record.
- /spec step 4 dispatches a trim check beside the builder check when the spec has more than 6 criteria (the size above which /direct stops building in one session). It reads the spec and the code, sorts each criterion as needed, reuse or extra, and returns at most 5 cuts, each with the cheaper version, what the user loses, and any approved screen it touches. The owner marks each cut take or keep in the one question round.
- No check enforces it. A first draft had `wf check-spec` require a `Trim:` line; it was dropped because it could only prove the line was typed, not that a trim happened, and it added a header line, two rules and a test. A skipped trim check shows as a question round with no cuts list. Add a check when a real run skips the step.
- /grill-me asks, and never assumes, an answer that forces a new route, table, migration, tool input or stored write, and puts the cheapest version that reuses existing code beside it.
- Gives up: one more subagent run per spec over 6 criteria, and one more list for the owner to mark. Nothing but the owner's eye catches a skipped trim check or a poor cut.
- Level: 1, wording only.


## Proof in place of a test, and a lighter build and review (2026-12-11)
- Each AC now gets one proof commit: `proof(US-n.ACm): ...` holding a `$ <command>` line, its output and a `Would fail if:` line from a run of the real app through the repo's verify skill, or `test(US-n.ACm): ...` with a test seen failing once before the code. A test is still required when the repo has no verify skill, when the skill cannot reach the AC (a paid call, a real sign-in, an injected fault), or when no app run shows it (an ordering, a limit, a money rule). `wf red` accepts either subject. `wf red` counts a proof commit only when its body has a `$ ` line and a `Would fail if:` line. In the final review, an AC whose only proof is a proof commit needs a Verify row of `pass`; `unreachable`, `not run` or no verify skill sends it back for a test. Why: the last 11 app PRs added 5.6 test lines per code line (2026-12-08), and this was deferred on 2026-12-10.
- Removed: the Breaker stage (`breaker.md`, `breaker-check`, `check-mutation`, `patch-lib.sh`), `check-red-green.sh` with the red and guard commit rule, guard patches, `checks.conf` and `wf mode`, the copied-test-code checks (`dup-test-helpers`, `dup-test-blocks`), the orchestrated build (`helper.md`, `quality-reviewer.md`, `lint-helper-git`, `wf lead`), `wf size`, the final review's Structure step and its Check warnings grading, and 39 test scripts that held only those. /direct builds every spec in one session, one part per 13 ACs, and specs are capped at 15 ACs.
- /direct strips the comments it added (encode-comments steps 1 and 2) before it hands off, so afk-loop no longer runs a separate `/encode-comments` session. `/encode-comments` stays for one-off cleanups and level 2 changes.
- The final review fails only on a missing or failing proof, a failing suite, a Verify fail, out-of-scope code, a security finding or a bug it reproduced. A large file, a likely duplicate or a naming oddity goes under `## PR notes` and changes nothing. `state-machine` runs in /direct's Suite step, not the review. `review.md` stays: /pr, /resolve, /babysit, afk-loop and delta reviews read its Verdict and Range lines. Its `## Red commits` section is now `## Missing proof`.
- Gives up: a scripted check that each test failed before its code (it is skill wording now), the independent break attempt on each AC's test, and the copied-test-code warnings. A weak test or a proof that would pass anyway can reach the PR; Verify and the behaviour finder are what is left. The only verify skill today (the app's) checks backend tool replies and marks screen criteria unreachable, so screen criteria still need tests (read in the skill, not run). Measure on the next 2 app features: test lines per code line (target under 3.5), cost per AC against $1.64, and review rounds that change no product line. Over the next 5 app features, also count bugs found after the final review passed: in the manual check, as a PR review comment or CI failure that is a real bug, or as a `fix(<feature>): ...` commit on staging or main within 14 days of the merge. Compare with the last 4 features built before this change, counted with `git log --grep`. 2 features are too few for this count, because such bugs are rare.
- Level: overruled by the owner to build directly; no spec or final review.

## A generated verify-* skill is found with no setup (2026-12-12)
- `wf verify-skill` now looks, in order: the repo's own `.claude/skills/verify/SKILL.md`; else the one `.claude/skills/verify-*/SKILL.md`; else `git config constack.verify`; else `none`. Two or more `verify-*` skills print a `not run: verify skill missing:` line with a `Fix:`, which fails a PASS like any other missing skill.
- Why: `/pstack:create-verification-skill` writes `.claude/skills/verify-<app>/` into the project, so a new project gets a verify skill with one command and no git setting. It goes before the config so a repo can move from the private overlay to a generated skill that hands tool checks to the overlay itself.
- Gives up: a missing overlay no longer fails the review on its own once a `verify-*` skill exists. The generated skill has to print the same `not run: verify skill missing:` line when it hands off to an overlay that is not there.

## Clean-checkout first in review-lanes, and targeted tests only in /direct fix rounds (2026-12-12)
- `review-lanes` now runs the clean-checkout lane (no `.env`) first, and runs the full-checkout lane only when clean-checkout fails. On a passing clean-checkout run, `suite-runs.tsv` gets one `clean-checkout` record and `review-lanes` prints only the `LANE clean: PASS` header.
- `/direct` skips the full `suite` run in step 5 on fix rounds (`F<nn>` rows): each fix line already runs the tests its commits reach, and `/final-review` runs the full clean-checkout suite before PASS.
- Why (measured 2026-12-12 from 44 runs across 4 product-repo features in `suite-runs.tsv`, 276.4 min runtime + 16.4 min lock wait): `full` and `clean-checkout` disagreed 0 of 11 times; skipping `lane_full` when `lane_clean` passes saves 57.1 min (21% of all suite time, ~14 min/feature); skipping `/direct`'s full suite on fix rounds saves another 6-10 min per fix round (~31 min across those 4 features).
- Gives up: on a clean-checkout pass, a test that only fails when an env var IS set is no longer run; and on a fix round that breaks an unrelated test, `/final-review` catches it one step later instead of `/direct` catching it first.
- Level: 2, small (off the risk list; held by `review-lanes-test.sh`, `review-lanes-turn-test.sh` and `suite-record-test.sh`).

## Cut token burn: evidence-first Fable, pinned afk-loop, source-only finder diffs (2026-12-12)
- Measured 2026-12-12 across 4 recent product-repo features (`ai-agent-pr6`, `pr11`, `pr11b`, `pr8`, $232.25 total, ~$58/feature): `claude-fable-5-2` took $104.59 (45% of total spend) on 22.2M tokens ($4.75/M, 8.6x `claude-opus-5-5`'s $0.55/M), because `decide.md` had Fable run 17 to 54 turns of file reads and probes itself (one PR8 call hit 304k context and cost $16.74), and 4 of 31 `afk-loop` leads inherited global `model: fable`. Turn-1 context started at 48.8k tokens with idle MCPs loaded. `behaviour-finder` read 46.3M tokens across 10 runs (avg 152k, up to 94 turns) with its largest tool outputs being test files, `CHANGELOG.md` and `docs/work/`. `security-finder` took only 6.8M tokens (~$4 total), so it is kept ungated.
- `decide.md`: the caller (Opus, or a Sonnet scout) runs probes and gathers the cited `file:line` snippets first, then dispatches Fable read-only on the pasted evidence (no Bash or exploration loops; missing evidence returns `could not run` for the caller to fetch).
- `afk-loop`: passes `--model "${AFK_MODEL:-opus}"` and `--strict-mcp-config`, so global `model: fable` and idle MCP servers do not inflate headless runs (held by `afk-loop-test.sh`).
- `behaviour.md` and `security.md`: scope diffs and coverage lists to source-only files (excluding `docs/`, `README.md`, `TODOS.md`, `DECISIONS.md`, `CHANGELOG.md` and test/fixture paths); `behaviour.md` batches probes per file; `security.md` batches all findings into one filter call.
- `/spec`: `trim-check` now sets `model: "sonnet"`, matching `builder-check`.
- Gives up: Fable relies on pasted raw output instead of running its own shell commands unless it asks for a rerun; headless `afk-loop` sessions cannot call global MCP tools (none of the skills use them; `verify` uses `mcp_call.py`).
- Level: 2, small (off the risk list; `afk-loop` flags held by `afk-loop-test.sh`).

## Parallel worker lane in /direct (2026-12-14)
- `/direct` builds solo unless a spec has 6+ ACs (or 2+ independent fix lines) that split into 2-4 parts sharing no file or folder, each with 2+ ACs. Then the lead builds `P1` (shared types, wiring, fixtures) and dispatches up to 3 worker subagents in their own worktrees (`references/worker.md`) for `P2..Pn`, merges their branches with `--no-ff`, and builds any blocked part solo. Optional Sonnet scouts map the code and gather Open question evidence before the index.
- Reverses three earlier choices: single-session-only `/direct` (2026-12-11); a run proof right after each AC's code (now one batched verify pass with one app boot after all code is in, solo or parallel, so workers need no ports); and comment cleanup after the suite (state-machine and encode-comments now run first, so the one full suite run checks the final code).
- `wf parts` treats a path ending in `/` as owning everything inside it: two unblocked parts where one lists `a/` and the other `a/foo.py` or `a/sub/` fail with a `Fix:` (held by `parts-test.sh`). `wf scope` already accepted folder entries.
- Gives up: each worker's cold start (it re-reads the spec and the code), possible merge glue the lead resolves by hand, and a run proof that no longer shows a failure the moment its AC's code lands (it shows in step 6 instead). Measure on the next 2 parallel builds: wall time and cost per AC against the solo builds.
- Level: 2, small (off the risk list; held by `parts-test.sh`).

## Track-based workflow and decoupled review gate (2026-12-15)
- Replaces the Level 1 / 2 / 3 size ladder in `CLAUDE.md` with two orthogonal choices: a **track** picked by kind of work (Docs, Bug fix, Scoped change, Feature) and a **fresh-context review gate** triggered by what the diff touches, independent of whether a spec was written.
- **Docs** covers only human-facing docs (`README.md`, `CHANGELOG.md`, `DECISIONS.md`, `TODOS.md`, `docs/`). Skills, prompts and `CLAUDE.md` steer agent behaviour and count as product code, matching `wf check-review` and `/final-review`.
- **Bug fix** enforces reproduce-first and root-cause analysis before editing; **Scoped change** reads callers and state ownership first; **Feature** runs steps 2 to 4. The tie-breaker flips from "take the lower level" to "go deep first, or take the stricter option".
- `/final-review` gains a **diff mode** (no spec argument) for a Bug fix or Scoped change that hits a review trigger: it runs the full suite, security pass, behaviour bug hunt and Verify (when present), and writes `docs/work/<slug>/review.md` with `Spec: none`. `wf check-review` accepts `Spec: none` and drops the bogus spec argument from its re-run `Fix:` lines (held by `wf-test.sh`).
- `/pr` and `/encode-comments` drop `level 1` / `level 2` and `/security-review` wording in favour of `docs only` / `off review triggers` and `/final-review`.
- Why: a 1 / 2 / 3 size ladder routed by blast radius instead of failure mode, coupled planning to verification (so a subtle bug off the risk list skipped fresh-context review while a crystal-clear 1-field risk-list change paid for `/grill-me` + `/spec`), misclassified executable skills/prompts as "wording", and biased agents toward shortcutting via "unsure -> take the lower one".
- Gives up: the one-word numeric shorthand ("level 2") is replaced by short track names ("Bug fix", "Scoped change", "Feature", "Docs"); diffs that hit review triggers on Bug fix or Scoped change now take an extra `/final-review` session instead of going straight to `/pr`.

## Track guardrails and lighter small-diff ceremony (2026-12-15)
- **Bug fix** (`CLAUDE.md`): adds scientific debugging guardrails borrowed from pstack: revert edits from refuted hypotheses (no belt-and-suspenders); a guard is a fix only when the state is legitimate (otherwise fix what produced it) and check sibling callers for the same pattern; after 2 failed fix attempts sharing one assumption, stop, write the assumption down and test it directly; verify on the same surface and commit a failing-then-passing regression test when a cheap local test path exists (skip brittle mock-only tests).
- **Scoped change** (`CLAUDE.md`): adds behaviour-preserving refactor rules: pin behaviour with a test or snapshot before moving structure (types and lint are not a pin), subtract dead code and one-caller wrappers before adding, migrate callers and delete the old API in one wave (no shims), and split out discovered bugs or behaviour changes.
- **Feature** (`skills/direct/SKILL.md`): names data shape, explicit status/state transitions and boundary checks before writing logic, and requires parallel parts to separate or serialize shared mutable state (not just file paths).
- **Lighter ceremony on small tracks:** drops the vague `"or non-trivial logic"` review trigger from `CLAUDE.md`; relaxes mandatory worktree + fresh session setup for Docs and single-file off-trigger Bug fixes; makes `/encode-comments` conditional on multi-file diffs for Bug fix and Scoped change; keeps diff-mode `/final-review`'s `review.md` ephemeral (validated with `wf check-review` then removed instead of committing to `docs/work/`) and fixes stale spec/`index.md` references in `behaviour.md`; adds a short-PR mode (<40-line briefing, skipping `check-affected`, `Open PRs` merge-tree, pseudocode and inline diff) to `/pr` for Docs and off-trigger Bug fixes under 50 source lines.
- Gives up: diff-mode `/final-review` no longer leaves a committed `review.md` audit trail in `docs/work/`, and Docs/tiny Bug fix PRs skip the `Other features affected` table and open-PR conflict check.

## Let the model start most workflow skills (2026-12-17)
- Drops `disable-model-invocation: true` from `/encode-comments`, `/pr`, `/resolve`, `/spec`, `/handoff`, `/retro` and `/bro`. `CLAUDE.md` tells agents to run `/encode-comments` and `/pr`, and the flag made the Skill tool refuse them; the other five need no user-only start either (seen 2026-12-17: `/encode-comments origin/staging` refused in another repo). `/pr`'s description now also names "the workflow reaches /pr" as a trigger.
- Keeps the flag on `/final-review` and `/direct`: both run after `/clear`, so the session that wrote the code never reviews or builds from its own context. `afk-loop` starts them as typed prompts in fresh sessions, which the flag allows. Keeps it on `/unblock`: `/resolve` says a no to a reviewer waits for the owner's `/unblock`. Keeps it on `/babysit`: the owner chose to be the only one who starts a long unattended afk-loop run.
- Gives up: an agent can now start `/pr` (push and open a draft PR) and `/resolve` (replies posted to reviewers) without the user typing the command. `/spec` can now start without the user typing it, though `CLAUDE.md` still says the user types it after the grill.

## Reuse before you write (2026-12-23)
- Adds one rule under Code rules in `CLAUDE.md`: before hand-writing a general mechanism (caching, retries, shared requests), use what the installed packages or the repo already have, or say in one line why they can't do it.
- Why: an agent hand-wrote about 50 lines that kept loaded pages and shared requests under way, in an app that already used React Query for both. It had seen React Query in the repo and never compared the two, so the rule asks for a stated reason and not only a search. The next agent copies the code it finds.
- Rejected: "always follow best practice" (nothing to act on), a rule for one library (covers one case), and a `/final-review` check (it fails only on real problems, never on style).
- Watch: wording alone did not hold for the test helper rule. If this happens again, have `/final-review` list hand-written mechanisms under PR notes. If the rule has changed nothing by late January 2027, delete it.

## Slash commands with a path go in a code block (2026-12-23)
- Adds one rule under Writing for me in `CLAUDE.md`: in chat replies, a slash command that takes a file path sits alone in a fenced code block.
- Why: T3 Code 0.1.17 treats inline code that starts with `/`, has a space and another `/`, and ends in a file extension as one absolute path with a space in a folder name. `/final-review docs/work/x/spec.md` then shows as a `spec.md` link and the command is lost. Fenced blocks skip that check.
- Rejected: quoting the path (also skips the check, but the quotes reach the skill as part of its argument) and dropping the path (the skills take a spec path).
- Delete the rule once T3 Code shows the inline form in full (`isSpacedAbsoluteFilePath` in its `packages/shared/src/markdownLinks.ts`).

## Finished work folders and repeated tests are deleted (2026-12-23)
- `docs/work/` is empty again: the folders of 37 finished features went (9,764 of 14,676 lines). No skill reads a finished folder; git keeps them. New features still write `docs/work/<feature>/`.
- 27 test scripts under `skills/direct/scripts/test/` became 6, on one shared helper file (`lib-fixture.sh`). Cases that set up the same repo now share it, and assertions in these tests no longer carry a `Fix:` message, as `CLAUDE.md` asks.
- Dropped with no replacement: the run without `flock` (no script calls it), the 246-character limit on `/final-review`'s description, the check that `/retro`'s first step names its script, and `test/run-all.sh`'s demand for a python with pytest (no test uses it).
- `test/lint-skill-paths.sh` now also checks `${CLAUDE_SKILL_DIR}/...` paths inside a skill's own folder, which replaces the list of files `one-lane-files-test.sh` held.
- Why: two thirds of the repo was paperwork for merged work, and most test files repeated the setup of the one beside them.
- Gives up: a review of a finished feature takes a `git log` to find.
