# Shared build scripts live in an installed skill

Status: approved
Branch: feature/shared-scripts
Base: origin/main
Date: 2026-12-01

## Problem

PR #25 deleted the build skill's SKILL.md but kept `wf`, afk-loop, the decision prompt and the other shared files in its folder. Skillshare installs only folders that hold a SKILL.md, so its next sync removed the installed `build` folder and every skill that calls `wf` or reads the decision prompt failed with file not found. This change moves those files into the direct skill's folder, points every caller there, and adds a check so a path into a folder skillshare will not install fails the test suite.

## User stories

### US-1 Shared scripts install with /direct

As the owner, I want every installed path a skill, reference, hook or doc names to exist after a sync that installs only folders with a SKILL.md, so that `wf`, afk-loop and the decision prompt keep working.

- US-1.AC1: Given the repo after this change, merged with origin/main as of 2026-12-02 (which adds `skills/build/scripts/dup-test-helpers`, `skills/build/scripts/test/dup-test-helpers-test.sh` and `skills/build/scripts/test/model-acs-test.sh`, and whose `skills/final-review/SKILL.md` names 15 `${CLAUDE_SKILL_DIR}/../build/...` paths), when the installed-path check runs on it, then it prints nothing and exits 0; and `wf base`, run through the direct skill's installed path in a home where only folders holding a SKILL.md are linked in, prints the base branch.
- US-1.AC2: Given a skills folder where one skill names `~/.claude/skills/old/scripts/tool` on line 3 and a folder `old` holds `scripts/tool` but no SKILL.md, when the check runs, then it exits 1 and prints `<file>:3: ~/.claude/skills/old/scripts/tool: old has no SKILL.md, so skillshare will not install it. Fix: move the file into a skill folder that has a SKILL.md (shared scripts go in direct/) and point this line there.`; the same holds for `${CLAUDE_SKILL_DIR}/../old/scripts/tool`; and given `old` has a SKILL.md but no `scripts/tool`, it exits 1 and prints `<file>:3: ~/.claude/skills/old/scripts/tool: no such file in the repo. Fix: point this line at a file that exists, or add the file.`

## Decisions

- Testing seams: the installed-path check's exit code and printed lines; `wf base` run from a temp home built the way skillshare links folders.
- Where the files go: into the direct skill's folder (`scripts/`, `references/`, `checks.conf`), because /direct is the one build lane left and its folder already installs. A stub SKILL.md in build/ would list a fake skill; a skillshare setting would break other installs.
- What the check reads: every file git tracks in the repo (every file under the folder when it is not a git repo) except the work folders and the decisions log, which record history. It reads `~/.claude/skills/<x>/...`, `$HOME/.claude/skills/<x>/...` and `${CLAUDE_SKILL_DIR}/../<x>/...`; a `<x>` holding `<`, `*` or `$` is a placeholder and is skipped.
- Old path: no shim, since skillshare would not install it either. An afk-loop started from the old path must be restarted from the new one after merge (said in the PR and the README).

## Out of Scope

- Changing skillshare's config or how it picks folders.
- Removing the hand-made `~/.claude/skills/build` link (the owner does that after merge).
- Renaming `wf` commands or changing what any moved script does.
- The installed-path check reading repo-relative paths (`skills/<x>/...`); the one such stale path from main (`model-acs-test.sh:54`) is fixed by hand.

## Manual check

1. After merge, pull constack's main checkout and run `skillshare sync`: `~/.claude/skills/direct/scripts/wf base` prints the base branch.
2. Remove the hand-made `~/.claude/skills/build` link, run `skillshare sync` again, and start `/direct` on any small task: its first `wf` call works.
