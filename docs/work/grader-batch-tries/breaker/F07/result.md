# F07 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC9 | 552513e | yes | skills/direct/scripts/try-breaks: empty check narrowed to zero-byte files (`[ ! -s "$a" ]`), so a whitespace-only patch reads as not a valid diff -> try-breaks-invalid-test.sh failed on blank.diff |
