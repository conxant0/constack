# constack

Spec-driven, test-first feature building for coding agents: grill the idea, write a concise spec with numbered acceptance criteria, build solo or with parallel worktree workers, then run a fresh-context final review against the spec.

## Install

```bash
git clone <this repo> && cd constack && ./install.sh
```

It links each skill, the hooks and the status line into `~/.claude`, so `git pull` here updates them. Each session start pulls this checkout (`hooks/update-constack.sh`, wired in `settings.example.json`) and warns when it is off its default branch or does not match origin: change constack in a worktree, never in this folder. Your `~/.claude/CLAUDE.md` gets one import line (`@<this repo>/CLAUDE.md`), so your own rules stay. `settings.json` is copied only when you have none; otherwise merge `settings.example.json` by hand. Anything already there is left alone and listed; `./install.sh --replace` moves those to `~/.claude/backups/` first. Tests: `test/run-all.sh <python with pytest>` runs every test script plus `test/lint-portable.sh` and `test/lint-skill-paths.sh`.

Needs: `git`, `gh` (for `/pr` and `/resolve`), `node` (status line), `python3` (`afk-loop`, `resolve/scripts/pr`, `retro-log`). Optional: [rtk](https://github.com/rtk-ai/rtk), herdr (`HERDR.md`).

## The flow

`CLAUDE.md` separates two choices: a **track** by kind of work (Docs, Bug fix, Scoped change, Feature) and a **fresh-context review gate** by what the diff touches (decoupled from planning). The table is the Feature track; Docs, Bug fix and Scoped change skip steps 1 to 3, and still run `/final-review` (diff mode, with no spec) whenever the diff hits a review trigger.

| Step | Command | Writes |
|---|---|---|
| 0 | `git worktree add ../worktrees/<repo>/<feature> -b feature/<feature> <base>` | |
| 1 | `/grill-me` | conversation only |
| 2 | `/spec` (same session) | `docs/work/<feature>/spec.md` |
| 3 | `/clear`, `/direct <spec>`: solo (or up to 3 parallel workers when cleanly disjoint); strips added comments | code + tests/verify proof (`index.md` only for parallel or AFK) |
| 4 | `/clear`, `/final-review [<spec>]` | `review.md` in spec mode (direct reply in diff mode) |
| 5 | `/pr` (`/babysit` runs it on PASS) | draft PR, opened without a preview; review it on GitHub |

Every stage after `/spec` starts fresh and reads only the files. Each acceptance criterion gets the cheapest real proof that would fail if it were false: a passing Verify run against the real app or a targeted test seen failing before the code.

Extras: `/encode-comments` strips prose comments on a diff or given paths. `/resolve` turns PR review comments into fixes and replies (always stopping for user approval before declining an ask). `/retro` reviews a finished feature's workflow. `/bro` restates the last answer in plain words. `/babysit` runs `skills/direct/scripts/afk-loop <index>` in the background until PASS or a blocker, opening the draft PR on PASS. For phone pushes, put an unguessable topic name in `~/.claude/afk-ntfy-topic` and subscribe to it in the ntfy app.

## Things to adjust

- **Base branch.** Features merge into what `skills/direct/scripts/wf base` prints: `git config constack.base <branch>` in that repo, else `origin/HEAD` (usually `main`).
- **Private rules (optional).** Skills read extra checks from `~/.claude/checks/` when present: `spec-*` (executables `/spec` runs on each spec), `pr.md` (extra `/pr` rules), `afk-disallowed-tools` (tools `afk-loop` sessions may not use), `clean-suite-env` (env var names `/final-review` unsets for its clean-checkout run).
- **macOS and Linux.** The scripts and tests run on both (BSD and GNU `sed`, bash 3.2 and later). `test/lint-portable.sh` fails on an in-place `sed` with no backup suffix.

`DECISIONS.md` records the history behind each design choice.

## Credits

`grill-me` and the PR shape are adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). The security pass is adapted from [anthropics/claude-code-security-review](https://github.com/anthropics/claude-code-security-review) (MIT, see `skills/final-review/references/security-LICENSE`).
