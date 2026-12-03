# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | 3b83a65 | yes | missing case: wf doc filter widened from docs/ to also skip any references/ folder; review-md-filter-test.sh failed on skills/x/references/helper.md (exit 0, no line) |
| US-1.AC2 | d3dafec | yes | missing case: DECISIONS dropped from the wf document-name list; review-md-filter-test.sh failed on DECISIONS.md (exit 1, line printed) |
