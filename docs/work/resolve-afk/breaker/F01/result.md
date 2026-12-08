# F01 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC4 | f5da42d | yes | partial match: item # check `re.fullmatch` changed to `re.match`, so `2.` and `1a` pass; post-malformed-test.sh failed on item # '2.', '1a' and "unapproved no above a bad item #" |
