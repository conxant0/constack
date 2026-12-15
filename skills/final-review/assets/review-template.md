# <Feature title>: final review

Verdict: PASS | FAIL
Spec: <spec path | none>
Range: <BASE>...<HEAD sha>
Mode: full | delta since <PREV sha>
Date: <YYYY-MM-DD>

## In short

<At most 3 "- " bullets of at most 25 words each, for the owner: the verdict in plain words, what the owner does next, and anything worth a look. No criterion IDs and no backticks.>

## Missing proof

<Each AC with no test or proof commit, or whose proof failed its re-run, with why. "none" if none.>

## Full suite

<One plain sentence saying whether the suite passed (clean-checkout, and full when clean failed). Only for a lane that fails, then copy its LANE header and indented body.>

## Out of Scope

<Each Out of Scope line built anyway, with the file. "none" if none.>

## Security

<Findings scored 8+, in the finder's format. "none" if none.>

Safe because: <the one fact>. Proof: `<command>` -> <output, or "unproven">.

## Behaviour

<One "- " bullet each: file:line, the state, "Kind: <kind>", what the user gets, money, "Common: yes|no (measured: <n> of <m> <what>)", the probe command and its output. "none" if none.>

### Notes

<One "- " line each: file:line, the state, "Kind: <kind>", "Common: yes|no (measured: <n> of <m> <what>)", ending "older than this branch" or "caused by this branch"; a copied note then ends "carried from <sha>". "none" if none.>

## Verify

<"not run: no verify skill", the "not run: verify skill missing: ..." line `wf verify-skill` printed (it also goes under OPEN), or one row per AC: `<AC id>: pass | fail | unreachable | not run | not observable`, then the reason or the skill's evidence block. Last line: minutes the step took.>

## PR notes

<Things worth a look that do not fail the verdict (a file grown large, a likely duplicate, a naming oddity), one line each. "none" if none.>

## Fix lines

<One fix line each: F01 <title>: fixes <AC id or finding>. "none" if PASS.>

## OPEN

<Findings that cannot become a fix line (design-level), for the user. "none" if none.>
