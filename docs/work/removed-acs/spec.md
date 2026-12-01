# Let a spec mark an AC as removed

Status: approved
Branch: feature/removed-acs
Base: origin/main
Date: 2026-12-01

## Problem

On the ai-agent-pr1 branch, the owner dropped the per-account list, so two built ACs (US-1.AC4, US-8.AC3) no longer apply. The spec check has no way to say so: a `removed` line fails "is not Given / when / then", and deleting the line fails "out of order". Renumbering would break the link between AC ids and their test commits, which the final review reads.

## User stories

### US-1 The spec check accepts a removed AC

As the owner, I want to mark a dropped AC as removed in place, so that its id stays taken and the spec check still passes.

- US-1.AC1: Given a spec whose AC lines are `US-1.AC1` (Given/when/then), `US-1.AC2: removed (the owner, 2026-12-01: no per-account list).` and `US-1.AC3` (Given/when/then), when the spec check runs on it, then it prints nothing and exits 0.
- US-1.AC2: Given a spec whose `US-1.AC2` line is `- US-1.AC2: removed.` (no reason in parentheses), when the spec check runs on it, then it prints `<spec path>:<line>: US-1.AC2 is not Given / when / then` and exits 1.

## Decisions

- Testing seams: the spec check's printed lines and exit code on a throwaway spec file.
- The form is `- US-n.ACm: removed (<who>, <date>: <why>).`: the reason in parentheses is required, so a removal always says who decided it and why.
- A removed line still counts for numbering and duplicate ids, and skips the Given/when/then and model-says rules.

## Out of Scope

- The other readers of AC lines (AC coverage, parts, the final review's gate) still treat a removed AC as an AC. On ai-agent-pr1 both removed ACs were built and tested before removal, so they pass; teaching those readers is later.
- A Fix: text on the existing "is not Given / when / then" line.

## Manual check

1. Run the spec check on the ai-agent-pr1 spec: it prints nothing about US-1.AC4 or US-8.AC3.
