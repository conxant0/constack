# constack

A small way of working with coding agents: agree on what to build, let the agent build it, have someone who did not write it try to break it, then open a PR.

| Step | Command | What it leaves |
|---|---|---|
| 1. Agree | `/align` | A short brief in the chat, after your yes |
| 2. Build | none, the same session carries on | Code and tests |
| 3. Review | `/final-review` | Proven bugs fixed, each with a test |
| 4. Ship | `/pr` | A draft PR with the brief and what was checked |

`CLAUDE.md` holds the rules, and the agent runs steps 2 to 4 without checking in. No spec files, no per-feature folders, no scripts to keep in step.

Also here: `/resolve` works through PR review comments, `/empirical-research` tests an idea before you adopt it, and `/bro` says the last answer again in plain words.

## Install

```bash
git clone <this repo> && cd constack && ./install.sh
```

It links the skills, hooks and status line into `~/.claude`, so `git pull` here updates them. Run it again when a skill is added. It never changes a `CLAUDE.md` or `settings.json` you already have: it prints the one import line to add, and you merge `settings.example.json` by hand. Other things already there are left alone too (`--replace` moves them to `~/.claude/backups/` first). Each session start pulls this checkout, so change constack in a worktree, never in this folder.

Needs `git`, `gh` and `node` (status line). Optional: [rtk](https://github.com/rtk-ai/rtk), herdr (`HERDR.md`).

- **Base branch:** `git config constack.base <branch>` in a repo, else origin's default branch.
- **Private PR rules:** `/pr` also follows `~/.claude/checks/pr.md` when it exists.
- **Tests:** `test/run-all.sh`.

`DECISIONS.md` says why it is this small, with the numbers.

## Credits

`/final-review` grew out of [anthropics/claude-code-security-review](https://github.com/anthropics/claude-code-security-review) (MIT). The idea of keeping only skills that teach judgment, and testing each one, is [Lauren Tan's](https://x.com/poteto/status/2137630422595231887).
