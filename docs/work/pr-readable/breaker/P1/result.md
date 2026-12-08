# P1 breaker

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | e5771da50f7ef750dde7801567e9415e49cdbc26 | yes | Dropped the `^\|` case from the outside-the-fold rule (a table row above the fold passes); check-affected-fold-test.sh failed on "outside: \| CSV export \| nothing \| ran it \|". |
| US-1.AC2 | 627af3ae070df73853318bba6e5c1088e266eaf2 | yes | Raised the block limit test from `flines > 12` to `flines > 13`; check-affected-block-test.sh failed on "13-line block". |
| US-1.AC3 | cf58431acacb69e87ee68af4e627f6eaa13766bc | yes | Counted every visible line as the ask (not only lines under What I need from you); check-affected-ask-section-test.sh failed on "side effect named only under What this does". Mutation kept in US-1.AC3.diff. |
