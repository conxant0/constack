---
name: final-review
description: Fresh reviewers who did not write this branch hunt for real bugs, prove each one by running it, and point out behaviour no test protects. Then you fix what they proved. Use when a change to product code is built, before /pr.
argument-hint: "[base branch]"
---

# /final-review

1. **Commit, then write the brief.** Reviewers see only committed work. Fetch, and compare against origin's copy of the base branch: `<base>` below is `origin/<the argument, else git config constack.base, else origin's default branch>`. The brief is what the branch was asked to do, in the user's words, plus the decisions agreed since. Reviewers get the brief and the diff, never your reasoning or your doubts.
2. **Send fresh reviewers.** Use subagents on the strongest model you have (`model: opus`, not the subagent default). One is enough for most changes. Send two that do not know about each other when the diff touches money, permissions or saved data, deletes things, or takes in outside text, links or files, because one alone misses some of those bugs. Each works in its own copy of the branch, so they do not break each other's runs. Start them together in the foreground (`run_in_background: false`) and wait: a session that ends early loses their reports. Give each this, with the blanks filled, with **Tests** for the first and **Security** for the second (a single reviewer gets both):

   > Review everything this branch changes compared to `<base>`. You did not write it. The brief is below.
   >
   > **Bugs.** Look for anything that gives a user or caller a wrong result, a crash, a wrong charge, lost data, or access they should not have. Read the callers of what changed, not only the diff. Try old data and screens opened before the change, nothing matching, the same thing done twice or out of order, and other tools that read the same data. Run each one before you call it a bug, and spend nothing that costs money.
   >
   > **Tests.** Break the changed lines that matter most, one at a time, and run the tests that cover them. Report each break that no test noticed. Put every line back. Report new tests that would fail for nothing a user would notice, and docstrings that carry a todo, an excuse or a how-it-works note.
   >
   > **Security.** Ask who could abuse this change, and try it: act as another account or a signed-out person, send hostile text, links and files, and follow outside text into any command, query, page or agent tool it reaches. Look for secrets or personal data in logs and replies.
   >
   > Only report, and leave the files as you found them. For each bug give what someone does, how likely they are to do it, what goes wrong, what should happen, file and line, and the command that proves it. List what you suspect but could not prove separately. Leave out style, and choices the brief already made. "No bugs found" is a good answer.
3. **Fix what they proved, when it matters.** Run each proof yourself first. Fix it if people hit it in normal use, or if one hit is devastating: lost or leaked data, a wrong charge, a feature nobody can use. List the rest as still open, one line each. Fix the cause, with a test that fails without the fix. Add a test for each unnoticed break a user would feel. A finding that is really a product choice goes to the user, not into the code.
4. **Look once more, only if a fix changed product behaviour.** Commit the fixes, then send one new reviewer over them and the code that calls them, because fixes bring their own bugs. Stop after that round and report anything still open.
5. **Run it for real.** Start the full tests alongside step 4, so you wait once. After a late fix, run the tests it reaches. If the repo has a verify skill, or `git config constack.verify` names one, run it on what a user would see. Anything you could not run is "not run", with the reason.

Finish with: what was found and fixed, what is still open, what was not run, and one line for the PR: `Security review: done (/final-review <date>, <base>..<head>): <findings or "none">`.
