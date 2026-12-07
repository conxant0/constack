# The global git hook refuses a commit that adds a personal home folder path

Status: approved
Branch: feature/personal-path-hook
Base: origin/main
Date: 2026-12-07

## Problem

Files committed from this machine keep picking up absolute paths into one person's home folder (a Linux /home/<name>/ or macOS /Users/<name>/ path), in reviews, notes and docs alike. Those paths leak who ran the work and break for everyone else, and nothing stops them before they reach a commit.

## User stories

### US-1 A commit that adds a home folder path is refused

As someone committing with the shared global git hooks installed, I want a commit refused when its staged added lines hold a personal home folder path, so that the path never lands in history unless I mean it to.

- US-1.AC1: Given a repo where a staged Markdown file adds, on its third line, the macOS home folder of a user named pat followed by a file name, and a staged text file adds, on its first line, the Linux home folder of a user named sam, when the user runs git commit, then the commit is refused, its output names each of those two lines as `<file>:<line>` (the Markdown file at 3, the text file at 1), and it prints the Fix line the Decisions give.
- US-1.AC2: Given a staged change whose only home folder mentions are a placeholder name in angle brackets, a web address whose path starts with /home/, and a removed line that held a real user's home folder, when the user runs git commit, then the commit goes through.
- US-1.AC3: Given a repo whose own pre-commit hook prints a marker and a staged change that adds no home folder path, when the user runs git commit, then the marker is printed, which shows the repo's own hook still runs after this check.
- US-1.AC4: Given a repo whose own pre-commit hook prints a marker, and a merge with a conflict in one file where the other branch already committed, in a different file, a line holding the Linux home folder of a user named sam, when the user resolves the conflict without adding a home folder path and runs git commit, then the commit goes through and the marker is printed; and given the same merge where the resolved file itself adds, on its first line, the macOS home folder of a user named pat, when the user runs git commit, then the commit is refused, its output names that line as `<file>:1` and not the other branch's line, and it prints the Fix line the Decisions give.

## Decisions

- Testing seams: git commit in a throwaway repo, with a throwaway home folder whose global hooks path is this project's shared git hooks; read the commit's output and whether it went through.
- What counts: on a staged added line, /home/ or /Users/ followed by a name of letters, digits, dots, underscores or hyphens, where the /home or /Users does not directly follow a letter, digit, dot or slash (so a web address such as example.com/home/page/ does not count). Any file type counts; a binary file is skipped.
- Output, to standard error, in the same shape as the existing Co-Authored-By block:
  - first line: "pre-commit: blocked: staged lines add a personal home folder path:"
  - then one line per hit: "  <file>:<line>"
  - last line: "  Fix: write a repo-relative path or $HOME instead; use git commit --no-verify only for a file that must hold one."
- Order: this check runs first; when it passes, the repo's own pre-commit hook runs as it does today.

## Out of Scope

- Judging CHANGELOG wording.
- Any CI check in other repos.
- Windows paths (C:\Users\<name>) and ~ paths.
- Scanning lines already committed, or the commit message.
- Telling a system or shared account's folder (/home/node, /home/runner, the macOS Shared folder) or a web route that starts with /home/ (such as '/home/dashboard') apart from a person's home folder: such a line is refused like any other.
- Printing the exact file name when it holds a space or a non-ASCII character, or when the repo sets diff.noprefix or a custom diff prefix: the commit is still refused, the printed name may be off.
- A way to skip only this check: the only way past it is git commit --no-verify, which also skips the repo's own pre-commit and commit-msg hooks.
- Exempting lines brought in by a conflicted cherry-pick or revert finished with git commit: only a merge's other-branch lines are exempt (US-1.AC4); elsewhere such a line counts as a staged added line.

## Manual check

1. In a scratch repo with the shared hooks installed, add a line holding your own home folder path to a .md file, stage it and run git commit: the commit is refused and names that file and line with the Fix line.
2. Replace the path with $HOME and commit again: it goes through.
