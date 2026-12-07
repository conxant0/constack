# F01 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC4 | 05050ca | yes | wrong source: git-hooks/dispatch read ORIG_HEAD instead of MERGE_HEAD for the merge parents -> "conflicted merge: blocked for the other branch's line" and "names the other branch's line" failed |
