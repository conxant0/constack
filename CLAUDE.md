@RTK.md
@HERDR.md

## How we work

1. **Agree.** If my request leaves open something people would see, or that gets saved, shown or charged, run `/align` and wait for my yes. If it leaves nothing open, say in one line what you will do and start.
2. **Build** in the same session, on a new branch from origin's copy of the base branch (`git config constack.base`, else origin's default). Use a worktree when another session works in the same repo, and always for constack, whose main folder is what every session runs: `git worktree add ../worktrees/<repo>/<name> -b <branch> <base>`. Before you start, decide whether the work splits:
   - **It splits** when two or more big parts can be built at the same time, without waiting for each other or editing the same files. Build one part, give the others to subagents (`model: opus`, not the subagent default), then join the parts and check them together.
   - **It does not split** when the parts depend on each other, or you would have to explain most of the code to a subagent first. Build all of it in this session.
3. **Review.** When product code changed, run `/final-review` yourself. It counts as the security review a repo's own rules ask for. Skip it for docs, and for a fix of a few lines that touches no money, permissions or saved data and deletes nothing. Skills, prompts and `CLAUDE.md` files are product code.
4. **Ship.** `/pr` opens the draft. I try it and review it on GitHub.

After my yes, go through step 4 without checking in. Stop and ask only for these, with your recommendation first:

- weakening, skipping (`--no-verify` too) or deleting a check or an existing test so that new code passes
- raising a limit or a budget
- calling something proven when it was not run, or was run against a fake
- turning down something a PR reviewer asked for
- building more than we agreed

## Bugs

Reproduce it before you fix it, on the real thing. Unless I asked for the fix, fix it only if people hit it in normal use, or if one hit is devastating: lost or leaked data, a wrong charge, a feature nobody can use. Otherwise leave it and tell me in one line. Fix the cause, not the place it showed up, and check the other callers for the same mistake. After two failed fixes, stop editing and test the assumption they share. Take out anything a wrong guess left behind.

## Code

- **Reuse first.** Before writing a general mechanism (caching, retries, shared requests), use what the repo or its packages have, or say in one line why they cannot do it.
- **Delete bloat.** In what you touch, remove code, docs and to-dos nobody will use or act on. Do not park them for later.
- **One status, not several flags.** When two or more booleans or empty fields together mean a mode, use one named status, changed in one place.
- **No comments.** Make the code say it, and finish a todo or tell me about it. The commit check refuses new ones in Python, TypeScript and JavaScript; do the same elsewhere. Licences, instructions to tools and docstrings that say what something does may stay, and so may a note on how an outside system behaves, with a link. When a comment stated a rule a user would notice breaking and no test covers it, write that one test.
- **Refactors keep behaviour.** Pin it with a test first, move every caller and delete the old way in the same change, and keep bug fixes out of it.
- **Tests** fail when something a user or caller would notice breaks. See each one fail once. None for wording, constants, or removed things staying removed.
- **A rule that is cheap to check** is a lint rule or a test, not a paragraph. Its message says how to fix the problem.
- **Full test runs take turns**, because sessions share this machine: `lockf -k /tmp/full-tests.lock <command>` on macOS, `flock -o /tmp/full-tests.lock <command>` on Linux.

## Writing for me

- I cannot ask what you meant. One name for each thing, no internal terms or raw tool output, and what I should do comes first.
- In chat, name the thing in plain words and put file links in parentheses at the end of a clause, never as a noun mid-sentence (the UI shows them as wide chips).
- In chat, a slash command that takes a file path goes alone in its own code block: T3 Code shows the inline form as a file link and drops the command.
- In any file that gets committed, write a repo-relative path or `$HOME`, never a home folder path.
