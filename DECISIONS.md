# Decisions

Why this repo is the way it is. The log before the 2026-12-31 rewrite, with every retired stage, is in git: `git show aeeeecf:DECISIONS.md`.

## How this repo is judged

1. Bugs that reach users do not go up.
2. Tests still catch deliberate breaks as well as before.
3. Time and tokens per feature go down.
4. It stays small enough to read in ten minutes. A new skill, rule or script has to beat not having it, in a test (`/empirical-research`).

## What the 2026-12-31 rewrite removed, and the evidence

- **Spec files and the proof check.** Over 66 product features, the proof check raised 149 findings and 7 changed what a user would notice. The bug hunt raised 73 and 58 did. About half of the review rounds that raised something led only to tests, docs or nothing. At most 7 bugs across all features needed the spec to be found. The brief agreed in `/align` now goes to the reviewers and into the PR. Gives up: a numbered record of every rule.
- **`wf`, `index.md` and the parallel build tracking.** In 30 days of logs from one machine, about 5 to 10 of its refusals caught something real. The rest were paperwork, and three of them stopped unattended runs.
- **The clean checkout test run.** In 33 paired runs it never found a failure caused by the environment. Full runs still take turns, now with the system's own lock command, because runs did wait for each other (4 of 9 in the product repo).
- **Unattended runs (`/babysit`, `afk-loop`).** Building, reviewing and opening the PR now happen in one session, so nothing has to carry work between sessions.
- **`/encode-comments`, `/retro`, and the `gh` helper of `/resolve`.** The first is a rule in `CLAUDE.md`. The second was never used in 45 days. The third's special features were never needed.
- **The commit check for home folder paths.** It fired three times outside its own development, each time on a scratch copy. Gives up: a Linux home folder path is no longer refused here. The private leak guard still refuses Mac ones.

## What replaced it, and how it did

- **`/align` instead of `/grill-me`.** On three features whose later bugs the author had not seen, its plans raised 46% of the problems that came out later, against 32% for `/grill-me` and 31% with no skill (9 plans each, two blind graders). On two features the author did know, `/grill-me` was ahead, 79% to 71%. The skill is about two thirds of the length, and it asks as few questions (1.5, against 4.1 with no skill).
- **One session builds, then fresh reviewers try to break it.** Tested by rebuilding two shipped features from a plain request.

  | | Old workflow, as shipped | Plain build and one review | Plain build and the new `/final-review` |
  |---|---|---|---|
  | Deliberate breaks the tests catch, small / medium feature | 95% / 96% | 83% / 77% | 92% / 91% |
  | Bugs left after a blind hunt on each, small / medium feature | 5 / 6 | 3 / 5 | 5 / 4 |
  | Ways left to charge for the wrong people | 1 | 2 | 1 |

  Read it as "no worse", not "better": one rebuild per feature, the gaps are within noise, and the review's own fixes brought two of the bugs left. The new flow took 82 and 130 minutes from request to reviewed branch. Shipped features of about that size took 75 to 330, so it is simpler, not proven faster.

- **Two reviewers for money, permissions or saved data.** One reviewer missed both ways to charge for the wrong people on the medium feature. Two found one of them. Every version missed the other: an old copy of the page, kept open in another app. Gives up: time. The two reviews took 65 and 84 of those minutes, and were trimmed afterwards without a new run.
- **Work is committed before the review, and compared with origin's copy of the base.** The first draft skipped both, and its own review caught it: the product repo's local base was 583 commits old.
- **Reviewers name their model and run in the foreground.** The default model for subagents is a smaller one, and a session that ended early lost its reviewers' reports.

## Tested and not adopted

- **A design principles file and a project goals file.** Agents had to predict 35 real past choices of the owner. Averaged over 6 runs each, they got 78% right with nothing, 75% with ten principles written from older decisions, and 72% with principles and goals. Another project measured the same: 152 of 174 with and without. Try again when a principle exists that agents get wrong without it.

## Still in force from before

- **The author of a change never reviews it.** Fresh reviewers get the brief and the diff, not the author's reasoning.
- **Skills, prompts and `CLAUDE.md` are product code**, because they steer what agents do.
- **`/pr` opens a draft with no preview.** The owner reviews on GitHub.
- **Reuse before you write.** An agent once hand-wrote 50 lines of caching in an app that already had it.
- **Tests that pin wording, or that a removed thing stays removed, are not written.** They cost an edit on every change and caught nothing.

## Look again

- After the next 5 features: bugs fixed within 14 days of merging. Before the rewrite it was 17 of 37 features. Also time from the yes to the draft PR.
- If plans still miss page size limits and redirects, which `/align` missed in every run, add an example.
