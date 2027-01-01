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
- **The separate security pass.** It raised 4 of the 272 findings in the product repo, and 3 changed the product, so it is kept as the second reviewer's focus instead of a stage of its own. This was not measured on its own.
- **`/retro`.** Never used in 45 days.
- **`/encode-comments`.** Replaced by a commit check (`no-comments.py`), because asking was not enough: 8 of the owner's 57 product commits in three weeks still added comments. On 1,101 product files it found the same 14,589 comments as TypeScript's own parser. It reads only added lines, so other people's comments stay. It mostly stops clutter: one comment in over a hundred was a todo. Take it out if it blocks good commits more than once or twice.
- **`/resolve`.** Removed at the owner's request. `CLAUDE.md` still says to stop before turning a PR reviewer down.
- **The commit check for home folder paths.** It fired three times outside its own development, each time on a scratch copy. Gives up: a Linux home folder path is no longer refused here. The private leak guard still refuses Mac ones.

## What replaced it, and how it did

- **`/align` instead of `/grill-me`.** On three features whose later bugs the author had not seen, its plans raised 46% of the problems that came out later, against 32% for `/grill-me` and 31% with no skill (9 plans each, two blind graders). On two features the author did know, `/grill-me` was ahead, 79% to 71%. The skill is about two thirds of the length, and it asks as few questions (1.5, against 4.1 with no skill).
- **`/align` has no limit on questions.** The first draft stopped at three, a number carried over from `/grill-me`. It made no real difference to how many were asked: an open request got 2 or 3 questions with it (5 plans) and 3 without it (4 plans), and a small one got 0 or 1 with it and 1 without it (3 plans each). The plans without the limit were counted, not graded. Probably the rule to ask only what the owner could decide differently is what keeps the list short.
- **One session builds, then fresh reviewers try to break it.** Tested by rebuilding two shipped features from a plain request.

  | | Old workflow, as shipped | Plain build and one review | Plain build and the new `/final-review` |
  |---|---|---|---|
  | Deliberate breaks the tests catch, small / medium feature | 95% / 96% | 83% / 77% | 92% / 91% |
  | Known bugs still there, same checks on every version, small / medium feature | 5 / 6 | 3 / 5 | 3 / 2 |
  | Of those, ways to charge for the wrong people (medium feature) | 1 | 2 | 1 |

  Read it as "no worse", not "better". The bug list was built from hunts on the first two columns, which favours the third. One blind hunt on the third found 6 more bugs a user could hit, 5 minor and 1 medium, and two came from the review's own fixes. Those 6 were not run on the other versions. It was one rebuild per feature, the test gaps are within noise, the build prompts already held choices the old planning had made, and `/align`, building and reviewing were tested apart, never as one run. The new flow took 82 and 130 minutes from request to reviewed branch. Shipped features of about that size took 75 to 330, so it is simpler, not proven faster.

- **The building session chooses whether to use subagents.** Tested on 2027-01-01 by building two shipped features again, two builds per way, all on the same model. Blind agents found the bugs, and the same checks ran on every build, before and after `/final-review`.

  | Average of two builds | One session, small / large feature | Main agent writes no code, subagents do, small / large feature |
  |---|---|---|
  | Minutes to build | 12 / 32 | 24 / 54 |
  | Minutes with the review | 40 / 95 | 62 / 166 |
  | Bugs before the review | 5.5 / 2.0 | 2.0 / 0.5 |
  | Bugs after the review | 3.5 / 1.5 | 2.0 / 0.5 |

  By the rule set beforehand, subagents won on bugs for the small feature. For the large one they won before the review, only just, and no longer after it. The owner did not make subagents the rule: 11 of the 12 different bugs were minor wording in help texts and messages, and the only wrong number came from a subagent build. Subagents were slower because nobody split the code: in all four builds one subagent wrote all of it, after 3 to 6 minutes of instructions. So neither way is the default. The session picks what is fastest with the fewest bugs, and can change course, because how the work splits often shows only once it is in the code. Letting it choose is not tested.

- **Two reviewers for money, permissions or saved data.** One reviewer missed both ways to charge for the wrong people on the medium feature. Two found one of them. Every version missed the other: an old copy of the page, kept open in another app. Gives up: time. The two reviews took 65 and 84 of those minutes, and were trimmed afterwards without a new run.
- **Work is committed before the review, and compared with origin's copy of the base.** The first draft skipped both, and its own review caught it: the product repo's local base was 583 commits old.
- **Reviewers name their model and run in the foreground.** The default model for subagents is a smaller one, and a session that ended early lost its reviewers' reports.

## Tested, not added

- **A design principles file and a project goals file.** Agents had to predict 35 real past choices of the owner. Averaged over 6 runs each, they got 78% right with nothing, 75% with ten principles written from older decisions, and 72% with principles and goals. Another project measured the same: 152 of 174 with and without. The principles were drafted by an agent in half an hour, not shaped by the owner. Taking out one line gave 80%, and so did taking out a different line, with single choices flipping from 0 of 6 to 6 of 6 on edits that had nothing to do with them. So differences this small are noise: the test shows no gain and no loss. It also only measured guessing past choices, not the quality of what gets built. `CLAUDE.md` already holds the principles and loads in every session, so a skill would be a second place for the same rules. Two of the owner's went in there: fix only reproduced bugs that are common or devastating, and delete bloat. The owner dropped both skills.

## Still in force from before

- **The author of a change never reviews it.** Fresh reviewers get the brief and the diff, not the author's reasoning.
- **Skills, prompts and `CLAUDE.md` are product code**, because they steer what agents do.
- **`/pr` opens a draft with no preview.** The owner reviews on GitHub.
- **Reuse before you write.** An agent once hand-wrote 50 lines of caching in an app that already had it.
- **Tests that pin wording, or that a removed thing stays removed, are not written.** They cost an edit on every change and caught nothing.

## Look again

- After the next 5 features: bugs fixed within 14 days of merging. Before the rewrite it was 17 of 37 features. Also time from the yes to the draft PR.
- The first builds that use subagents: were they faster than one session would have been, and did the parts fit together? If not, go back to one session.
- If plans still miss page size limits and redirects, which `/align` missed in every run, add an example.
