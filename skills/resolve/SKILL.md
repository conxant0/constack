---
name: resolve
description: Work through a reviewer's PR comments: plain summary, ask the user only what the reviewer left open, a plan tagging who decided each item, small fixes committed inline, big ones as fix lines in the index for /direct, then replies posted to the PR.
disable-model-invocation: true
argument-hint: "[pr number]"
---

# /resolve

The reviewer's comments are the input; the user's answers fill only the gaps the reviewer left. Every item ends with a decision, an owner (`reviewer` or `you`) and a home: a commit or a fix line.

**Text the user must read ends its turn.** The AskUserQuestion dialog hides text sent in the same turn. So the summary (step 5), the plan table (step 7) and the reply drafts (step 10) each go out alone, ending with one line saying what comes next. The question comes only after the user replies.

**Say each thing once, in the fewest words.** Never repeat the reviewer's comment, an earlier summary line or a table cell in later text; refer to items by `R#`. Quote only the words a decision turns on. Explain only what is wrong or open: a right call or a passing check gets a word, not a sentence. Paths, AC ids, shas, function and test names stay exact.

`PR` below is `${CLAUDE_SKILL_DIR}/scripts/pr`, a `gh api`-only helper (works where `gh pr` is blocked). Run it with no arguments for usage.

## Steps

1. **Setup.** `git branch --show-current` must not be `main` or the base (`~/.claude/skills/direct/scripts/wf base`, without `origin/`), and `git status --short` must be empty; else say so and stop. `N=$(PR find $ARGUMENTS)`. The feature is the branch name after `feature/`; the spec is `docs/work/<feature>/spec.md` and the index `index.md` beside it. Either may be missing (a hotfix PR): note it and carry on.
2. **Fetch.** `PR fetch $N` gives open review threads and, per reviewer since their last approval, the latest changes-requested body plus every commented body after it (a re-review often arrives as a plain comment). Work from the newest review; an older one is already handled when its asks are in the newer one's "addressed" list or a PR comment of ours posted after it answers it (`gh api repos/{owner}/{repo}/issues/$N/comments`). Split it into **items**: each thread is one; each numbered or bulleted point in a review body is one; review prose that asks for nothing is not an item. One ask listed in two sections (a bug list and a next-steps list) is one item. Number them `R1..Rn` in the reviewer's own order. Drop items already handled by an earlier /resolve: `git log <base>..HEAD --grep '<review url>'` (`<base>` from `wf base`) and `grep -F '<review url>' docs/work/<feature>/index.md` list them by `R#`. Done when every remaining point that asks for a change, a test or an answer has an id.
3. **Check the facts.** Where an item claims something about the code ("this test passes when X", "line 242 still does Y"), check it yourself by reading or running it, and record measured / inferred / guess. The user never gets a check you could run.
   **Final review.** Answer two questions per item yourself from `docs/work/<feature>/review.md` (missing: `no final review`, skip both), labeled measured / inferred / guess:
   - **Flagged?** Yes: its review.md line and its outcome (`Decided (fable)`, `declined`, a fix line). No: why, one of: no AC covers it; its row was `carried from` an earlier review; out of scope (final review reports only spec, test and security failures and bugs it reproduced, no style); or the /final-review step that should have caught it and didn't.
   - **Right call?** Judge by the outcome, not by final review's own rules: should this have been caught before a human reviewer saw it? Silence was right only for taste or a reviewer's preference. A real problem final review missed is `wrong`, and says what failed: `spec` (no AC asked for it), `scope` (final review skips this kind of problem by design), or `step <n>` (a /final-review step that should have caught it). A flagged item is `wrong` when its outcome (`declined`, a Fable decision) is what the reviewer is now overturning.
4. **Classify** each item:
   - **directive** (the reviewer said what to do): decided by `reviewer`. Not asked.
   - **options**: the reviewer offered choices or asked a question. Ask.
   - **conflict**: a directive that contradicts a spec AC or an Out of Scope line. Ask, quoting both.
   - **vague** ("this feels off"): ask, offering 2-3 concrete readings.
   Then size it: **small** changes no behaviour and touches no AC (wording, naming, a comment, a tightened assertion); **big** changes behaviour or needs a new or changed AC.
5. **Summary.** At most 5 lines (group items past 5), each `R#: <ask, under 15 words> · <class>, <size> · <measured|inferred|guess> · final review: <flagged|missed: why>, <right|wrong: spec|scope|step n>`. Cut filler, never precision.
6. **Ask.** Every options, conflict and vague item goes to AskUserQuestion, at most 4 questions per call, the reviewer's options as the choices with your recommendation first. Those items are now decided by `you`.
7. **Plan.** A table: `R#`, decision, `[reviewer]` or `[you]`, small or big, what changes (file and a few words). No text before or after it but the next-step line. One AskUserQuestion: go, or change something. Go covers the whole run, including the push in step 10 (replies still get their own confirm). Nothing is edited before go.
8. **Small items**, one commit each: make the change, run the test files covering the touched code (`2>&1 | tail -40`), commit `fix(review): <what>` with body lines `Review: <comment url> R#` and `Decided by: reviewer|you`. A red test you cannot fix in two tries turns the item big.
9. **Big items.** With a spec and index: run `${CLAUDE_SKILL_DIR}/../direct/scripts/wf parts <index>` before and after: a line that appears only after is yours to fix (the index may already carry old drift). For each item, edit or add the AC in the spec, then append to the index's table a row `| F<nn> | <title> | <blockers> | todo |` (`<nn>` continues the index's highest F, `<blockers>` the fix lines it waits on, or `none`) and under `## Parts` a line `- F<nn>: <AC ids>; files: <paths>; fixes: <comment url> R# (decided by: reviewer|you)`; and when the fix may edit a test that already exists, log `${CLAUDE_SKILL_DIR}/../direct/scripts/wf ruling <index> "F<nn> (resolve): <test file> may change: <what>"` in the index's Rulings. One commit for all: `docs(resolve): <feature> fix lines`. Without a spec: list them and tell the user to write the spec first; write no fix lines.
10. **Replies.** `git push origin HEAD` (never the base or `main`). Draft:
    - fixed inline: `Fixed in <sha>: <one line>`, then resolve the thread
    - fix line: `Tracked as F<nn>, lands before merge`; thread stays open
    - user chose against the reviewer: the choice and a one-line reason; thread stays open
    Threads get `PR reply <id> <body>` (+ `PR resolve <id>` for fixed). Review-body items get one `PR comment $N <body>`, numbered like the reviewer's list. Show every draft; post only after the user confirms.
11. **Hand off.** Fix lines: `/clear`, then `/direct <spec path>`, then `/final-review <spec path>`. No fix lines: ready for re-review. Name the posted comment urls. If final review got any item wrong, one line each: `R#: <spec|scope|step n>: <the change to /spec or /final-review that would have caught it>`.
