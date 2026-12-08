# F05 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC7 | 6a3585c | yes | Duplicate check in `pr post` skipped rows that already have a reply url (missing case); post-item-twice-test.sh "item # 1 already posted" failed (exit 0, sent replies) |
