# F01 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC3 | d568f85 | yes | Partial match: the ", when" search in wf check_spec changed to ",when", so it falls back to the first "when" and takes the Given's /resolve as the When; "US-1.AC3 a slash command inside the Given is not the When" in slash-when-test.sh failed |
