# <Feature title>: final review

Verdict: PASS | FAIL
Spec: <spec path>
Range: <BASE>...<HEAD sha>
Mode: full | delta since <PREV sha>
Date: <YYYY-MM-DD>

## In short

<At most 3 "- " bullets of at most 25 words each, for the owner: the verdict in plain words, what the owner does next, and anything worth a look. No criterion IDs and no backticks.>

## Acceptance criteria

| AC | Red commit | Test checks the AC | Note |
|---|---|---|---|
| US-1.AC1 | <sha> | yes | |
| US-1.AC2 | missing | | |

## Full suite

<One plain sentence saying whether the full suite passed, in both lanes. Only for a lane that fails, then copy its LANE header and indented body.>

## Out of Scope

<Each Out of Scope line built anyway, with the file. "none" if none.>

## Structure

`wf size`: <its lines, or "none">
<At most 5: file:line, the problem, the smaller structure that removes it, and the F<nn> fix line or `declined`. "none" if none.>

## Security

<Findings scored 8+, in the finder's format. "none" if none.>

Safe because: <the one fact>. Proof: `<command>` -> <output, or "unproven">.

## Behaviour

<One "- " bullet each: file:line, the state, "Kind: <kind>", what the user gets, money, "Common: yes|no (measured: <n> of <m> <what>)", the probe command and its output. "none" if none.>

### Notes

<One "- " line each: file:line, the state, "Kind: <kind>", "Common: yes|no (measured: <n> of <m> <what>)", ending "older than this branch" or "caused by this branch"; a copied note then ends "carried from <sha>". "none" if none.>

## Verify

<"not run: no verify skill", the "not run: verify skill missing: ..." line `wf verify-skill` printed (it also goes under OPEN), or one row per AC: `<AC id>: pass | fail | unreachable | not run | not observable`, then the reason or the skill's evidence block. Last line: minutes the step took.>

## Check warnings

<`- ` and each line of check-warnings.log, then `real: <reason> (F<nn>)`, `real: <reason> (fixed in F<nn>)` (a fix line the index records done) or `false alarm: <reason>`. "none" if the log is missing or empty.>

## Fix lines

<One fix line each: F01 <title>: fixes <AC id or finding>. "none" if PASS.>

## OPEN

<Findings that cannot become a testable fix line (design-level), for the user. "none" if none.>
