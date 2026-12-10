# Behaviour pass (step 5c)

Why: the blocking findings on heads that had passed this review were states no AC listed. The owner fixes an edge case only when it costs the customer **money** or is **common**; every other one is a **note**, so no fix round is spent on it, except a reproduced bug this branch caused that leaves the user with no way forward or a false reply, which is a finding however rare.

## Find

Spawn one subagent on the security finder's model. Give it the spec path, `<BASE>` and the branch diff (delta: `PREV..HEAD`, plus every caller of a changed function). Do not give it `review.md` or the tickets. Its prompt:

1. List each state the changed code branches on. Always consider: the normal path returning the wrong value, a step ran and found nothing, finished but not marked done, still running, failed, replaced by a newer run, empty input, the same call retried or a chat reopened, a paid step that charged and then errored.
2. For each state, write what the user or client receives and what they can do next, and what the code left behind: data saved, messages sent, outside calls made. For a script or command, the user is whoever runs it: what it prints, whether it crashes or exits non-zero, and the files it writes are its reply.
3. A bug is one of: a state with no way forward; two parts of one reply that disagree; a reply that is false in that state; a charge with no result returned; an ask repeated after it was answered; it leaves wrong, duplicate or missing data behind while the reply looks fine (reproduce this by calling the code and then reading what it saved).
4. Reproduce each bug with a script in the scratchpad that calls the real code. If one call does not reproduce it, try two calls at the same time, a change between two calls, and a controlled clock. Drop a bug only if none of these reproduces it. No style, speed or naming bugs.
5. Answer two questions for each bug, yes or no:
   - **Money:** following the reply charges the customer again, loses what they paid for, or asks them to pay for something they already have.
   - **Common:** a user on the normal path meets it, with no unusual action and no database error, crash or size limit.
6. Open the report with a coverage list: each file in `git diff --name-only <BASE>...HEAD` and the states you considered in it. Name a file even when it has no state to consider.
7. On full and delta runs alike, return every bug whose money or common is yes, and at most 5 others. Order them money first, then common, then the rest: `file:line`, the state, what the user gets, the probe command and its output, money and common, and whether the index's `Base:` gives the same reply.

## Sort

First check coverage. Compare the finder's coverage list with `git diff --name-only <BASE>...HEAD`, `<BASE>` as the finder was given it (`PREV` on a delta run). If it misses files, send the missed files back to the same finder once, and sort the bugs of both its reports together. A second miss is not sent back.

Re-run each probe yourself and answer money and common again from its output; where your answer differs from the finder's, yours stands. Drop a bug the spec's Decisions or Out of Scope chose on purpose. Give each bug the kind from step 3 that it is: `no way forward`, `parts disagree`, `false reply`, `charge with no result`, `ask repeated` or `bad data left`. Then each bug is one of:

- **Finding:** money or common is yes, and the index's `Base:` (also on a delta run, where `<BASE>` is `PREV`) gives a different reply; a `Base:` whose code and instructions cannot produce the input counts as giving a different reply. Also a finding, whatever its money and common answers: a bug caused by this branch (as the Note line below defines it) whose probe reproduces it and whose kind is `no way forward` or `false reply`; its common answer only sets its order. It fails the verdict and goes to the user in step 7.
- **Note:** everything else. One line under `### Notes` in `## Behaviour`: `file:line`, the state, `Kind: <kind>`, and an ending of "older than this branch" or "caused by this branch": a note is older than this branch only if the code and instructions at `Base:` can produce its input and give the same reply to it, otherwise it is caused by this branch. No ticket, no AC.

Every finding and note writes `Kind: <kind>` and its common answer on its bullet line, the common answer as `Common: yes|no (measured: <n> of <m> <what>)`, counted from real rows, folders or callers. For a bug in behaviour this branch adds or changes, a count over rows that cannot hold the changed behaviour is no evidence: count only rows that can hold it, this review's own included; when no row can hold it, answer Common from the normal path and write `Common: yes|no (measured: 0 of 0 <what>; normal path: <reason>)`. On a delta run, a note copied from the previous `review.md` ends `carried from <PREV short sha>` and keeps its `file:line`; copy it only if that file is unchanged between that sha and HEAD, else re-run its probe and write the note without `carried from`. A dropped bug gets no line. `wf check-review` fails a line with no measured count, a note with no kind, a note caused by this branch of kind `no way forward` or `false reply`, and a `carried from` line with no `file:line`, no real sha or a changed file; it does not check whether the counted rows can hold the changed behaviour, so check that yourself.

Done when every bug is a finding or a note.
