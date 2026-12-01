# Quote the carried marker as written

Status: approved
Branch: feature/carried-marker
Base: origin/main
Date: 2026-11-30

## Problem

When a final-review note says "Carried from <sha>" and its file changed, `wf check-review` tells the reviewer to drop "carried from <sha>" from the line, quoting a lowercased copy. The line holds no exact match for that text, so an exact-string edit changes nothing and the line stays flagged (measured: 4 of the 9 real changed-file carried notes across 70 reviews use a capital C).

## User stories

### US-1 Fix text matches the note's line

As a reviewer fixing a flagged carried note, I want the fix text to quote the marker exactly as my line writes it, so that an exact-string edit removes it.

- US-1.AC1: Given a review note on a changed file written `Carried from <sha>`, when check-review runs, then the flag ends `After a re-run, drop "Carried from <sha>" from the line.`
- US-1.AC2: Given a review note on a changed file written `carried from <SHA>` with the sha in uppercase hex, when check-review runs, then the flag ends `After a re-run, drop "carried from <SHA>" from the line.` with the sha in uppercase.

## Decisions

- Testing seams: the check-review command run on a review file in a throwaway git repo, reading its printed lines (the existing check-review warnings test).
- Marker source: the quoted text is cut from the note's original line at the same place the case-blind match found it, so the lowercase form keeps working unchanged.

## Out of Scope

- The start of the flag ("note carried from <sha> cites <file>") keeps today's lowercase wording and sha.
- Which notes get flagged does not change.

## Manual check

1. In a review file, write a Behaviour note on a file that changed since the carried sha, ending `Carried from <sha>`; run `wf check-review` on it and see the flag quote `"Carried from <sha>"` with the capital C.
