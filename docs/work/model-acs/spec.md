# Catch ACs that only a real model can prove

Status: approved
Branch: feature/model-acs
Base: origin/main
Date: 2026-12-01

## Problem

On the ai-agent-pr1 branch, seven ACs said what the model answers (no matches gets an honest answer, a follow-up keeps the earlier filters, a CRM push gets an honest no). No test can run the real model, so the decision agent chose to prove them by checking the rule text is in the prompt and scripting a fake model, without asking the owner. The final review graded them `yes`, and the eval had no question for three of them. The fix belongs at the spec, while the owner is still there: split such an AC into what code can prove.

## User stories

### US-1 The spec check flags an AC judged by what the model says

As the owner, I want the spec check to flag an AC whose result depends on what the model says, so that I split it into a rule-text AC and an eval-question AC before anything is built.

- US-1.AC1: Given a spec whose line 20 is `- US-1.AC1: Given a CRM push request, when the agent answers, then it says it can't do that from this chat.`, when the spec check runs on it, then it prints the line `<spec path as typed>:20: US-1.AC1 is judged by what the model says, which no test can run. Fix: split it into an AC on the agent's rules (Given the agent's rules, when read, then they say <the rule>) and an AC on the eval (Given the eval questions, when read, then one asks <this AC's example> and its grading fails an answer that <breaks the rule>); if the Then is only about what the code shows, name the code in the When (when the page shows the reply).` and exits 1. The number is the file's own line number.
- US-1.AC2: Given AC lines that hold, one per line, `when the model replies`, `when the assistant responds`, `when the answer is shown`, `when the answer is read`, `then the agent's search keeps the earlier filters`, the same with a curly apostrophe (`agent’s`), and `Given any answer`, in any letter case, when the spec check runs, then it prints one such line for each, with the full Fix text, and exits 1; an AC line that holds two of these phrases prints one line.
- US-1.AC3: Given AC lines that hold any one of the following, when the spec check runs, then it prints nothing about them: `Given the get_seller_profile description, when read, then it says ... the agent says so and does not guess`; `when the search tool's description is read, then it tells the agent to say the organization is not in our data`; `Given an answer with a table, when the page shows it, then ...`; `when the agent answers` in a Decisions or Out of Scope line rather than an AC line; any of the US-1.AC2 phrases only inside backticks on an AC line.

### US-2 Proving an AC through a stand-in goes to the owner

As the owner, I want a decision to prove an AC through a stand-in to come to me, so that a weaker test is never chosen without me, as my workflow says.

- US-2.AC1: Given the decision agent's instructions, when its list of decisions that stay the owner's is read, then it holds the exact text `proving an AC through a stand-in (the rule text in a prompt, a scripted or fake model) instead of the behaviour its Then states`.

## Decisions

- Testing seams: the spec check's printed lines and exit code on a throwaway spec file (US-1); the text of the decision agent's instructions (US-2).
- Where: a new rule inside the existing `wf check-spec`, so /spec step 3, /direct's one-line task path and `wf gate --direct` all run it with no new wiring.
- The match, case-insensitive, only on AC lines (`- US-n.ACm:`), with each backtick pair on the line and the text between replaced by spaces first, so a spec can quote a phrase (an unpaired backtick is left as it is): `when (the )?(agent|model|assistant) (answers|replies|responds)`, `when the answer is (shown|read)`, `the agent's search`, `given any answer`.
- Measured 2026-12-01 over every spec in the app repo's and this repo's work folders: it flags 8 ACs in the ai-agent-pr1 spec (US-2.AC4, US-3.AC1, US-3.AC2, US-4.AC1, US-5.AC1 to AC4) and nothing in any other spec. US-2.AC4 is a false alarm (a table AC worded "when the answer is shown"); the Fix's last clause rewords it.
- Left out of the match: `when it is read` (14 honest "the text says" ACs in other specs) and `given an answer` (12 table and formatting ACs in ai-agent-pr1).
- The decision agent's line in US-2 is prose with a text test, a backup only: US-1's check is the guard, since it removes these ACs before any build starts.
- No way to silence the check on one AC: an AC that truly needs the real model is split as the Fix says, and its eval question is then an AC a normal test proves.
- Test examples use made-up specs only.

## Out of Scope

- An eval-coverage check that matches AC ids to eval questions: the split ACs make each eval question an ordinary AC with its own red test.
- Changing how the final review grades a model AC: the split removes such ACs before the build, and more review prose did not stop US-4.AC1.
- Running the real model in any check (it costs money; the eval stays hand-run).
- Rewording the ai-agent-pr1 spec.

## Manual check

1. Run the spec check on the ai-agent-pr1 spec: it prints 8 lines, for US-2.AC4, US-3.AC1, US-3.AC2, US-4.AC1 and US-5.AC1 to AC4.
2. Run it on this spec: it prints nothing (its examples sit in backticks).
