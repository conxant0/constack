# F03 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC5 | 95e73a3 | yes | wrong source: in wf check_spec kept the last-", when" split's When/Then for the wording and removal checks (dropped `wn=w0; th=t0`); slash-when-test.sh "US-1.AC5 the wording and removal lines read the When from the first when" failed |
