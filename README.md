# constack

Spec-driven, test-first feature building with Claude Code: grill the idea, write a spec with numbered acceptance criteria, build its parts in parallel worktrees with no ticket files, then a final review against the spec.

## Install

```bash
git clone <this repo> && cd constack && ./install.sh
```

It links each skill, the hooks and the status line into `~/.claude`, so `git pull` here updates them. Each session start pulls this checkout (`hooks/update-constack.sh`, wired in `settings.example.json`) and warns when it is off its default branch or does not match origin, because then every session runs something other than the merged workflow: change constack in a worktree, never in this folder. Your `~/.claude/CLAUDE.md` gets one import line (`@<this repo>/CLAUDE.md`), so your own rules stay. `settings.json` is copied only when you have none; otherwise merge `settings.example.json` by hand. Anything already there is left alone and listed; `./install.sh --replace` moves those to `~/.claude/backups/` first. Tests: `test/run-all.sh <python with pytest>` runs every test script (`test/*-test.sh` and `skills/*/scripts/test/*-test.sh`) plus `test/lint-portable.sh` and `test/lint-skill-paths.sh`, one line each, and exits 1 on any failure. A venv's `bin/python3` works as the argument.

Needs: Claude Code, `git`, `gh` (for `/pr` and `/resolve`), `node` (status line), `python3` (`afk-loop`). Optional: [rtk](https://github.com/rtk-ai/rtk) (the hook and `RTK.md` do nothing without it). Optional: herdr (`HERDR.md` does nothing outside a herdr terminal).

## The flow

`CLAUDE.md` separates two choices: a **track** by kind of work (Docs, Bug fix, Scoped change, Feature) and a **fresh-context review gate** by what the diff touches (decoupled from planning). The table is the Feature track; Docs, Bug fix and Scoped change skip steps 1 to 3, and still run `/final-review` (diff mode, with no spec) whenever the diff hits a review trigger.

| Step | Command | Writes |
|---|---|---|
| 0 | `git worktree add ../worktrees/<repo>/<feature> -b feature/<feature> <base>`, then `cd ../worktrees/<repo>/<feature> && claude` | |
| 1 | `/grill-me` | conversation only |
| 2 | `/spec` (same session) | `docs/work/<feature>/spec.md` |
| 3 | `/clear`, `/direct <spec>`: no tickets, solo or up to 3 parallel workers; strips the comments it added | `index.md` (Open questions, parts) + code, each AC with a test or proof commit |
| 4 | `/clear`, `/final-review [<spec>]` | `review.md`; fix lines on FAIL, then `/direct <spec>` (or fix directly in diff mode) |
| 5 | `/pr` (`/babysit` runs it on PASS) | draft PR, opened without a preview; review it on GitHub |

Every stage after `/spec` starts fresh and reads only the files. Each acceptance criterion needs one proof commit: `proof(US-n.ACm): ...` with the command and output of a real app run, or `test(US-n.ACm): ...` with a test seen failing first. `wf red` and `/final-review` enforce it; a proof commit alone holds only while the final review's Verify step passes it.

Extras: `/resolve` turns PR review comments into fixes and replies. `/retro` reviews a finished feature's workflow. `/handoff` writes a resume note before `/clear`. `/bro` restates the last answer in plain words. `skills/direct/scripts/afk-loop <index>` runs `/direct` and `/final-review` headless until PASS or a blocker; on a blocker it prints a command that opens `/unblock <index>`, which re-checks each AFK pick against the code, asks you one blocked part at a time and writes the ruling into the index. For phone pushes, put an unguessable topic name in `~/.claude/afk-ntfy-topic` and subscribe to it in the ntfy app. The shared scripts moved from `skills/build/` to `skills/direct/` (skillshare installs only folders with a SKILL.md): restart any afk-loop started from the old path.

## Things to adjust

- **Base branch.** Features merge into what `skills/direct/scripts/wf base` prints: `git config constack.base <branch>` in that repo, else `origin/HEAD` (usually `main`). Set it once per repo if you merge into something else, e.g. `git config constack.base staging`.
- **Private rules (optional).** Skills read extra checks from `~/.claude/checks/` when present, so a team can keep its own rules out of this repo: `spec-*` (executables `/spec` runs on each spec; exit 1 flags, 2 cannot run), `pr.md` (extra `/pr` rules), `afk-disallowed-tools` (tools `afk-loop` sessions may not use, one per line), `clean-suite-env` (env var names `/final-review` unsets for its clean-checkout run).
- **macOS and Linux.** The scripts and tests run on both (BSD and GNU `sed`, bash 3.2 and later). `test/lint-portable.sh` fails on an in-place `sed` with no backup suffix, the form that runs on only one of them.
- **Models.** `/final-review` and its security pass run on Opus; open questions go to Fable.
- **Plugins.** The settings enable [humanizer](https://github.com/blader/humanizer), [pstack](https://github.com/cursor/plugins) and two built-in plugins; the skills work without them.

`DECISIONS.md` explains why each stage works the way it does.

## Credits

`grill-me` and the PR shape are adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). The security pass is adapted from [anthropics/claude-code-security-review](https://github.com/anthropics/claude-code-security-review) (MIT, see `skills/final-review/references/security-LICENSE`).
