# <Feature title>

Status: draft
Branch: <current branch>
Base: <upstream, e.g. origin/main>
Date: <YYYY-MM-DD>
Trim: pending

## Problem

<Who has the problem, what it costs them, why now. 2-4 sentences.>

## User stories

### US-1 <short title>

As a <role>, I want <capability>, so that <outcome>.

- US-1.AC1: Given <starting state>, when <action>, then <observable, measurable result>.
- US-1.AC2: Given ..., when ..., then ...

### US-2 <short title>

...

## Changes without a test

- removal: <a thing that goes, with no behaviour a user or caller would notice>
- wording: <what a prompt, skill or doc now says>

## Decisions

- Data: <shapes and fields, where they are stored. No file paths.>
- Boundaries: <behaviour at the edges: empty input, errors, permission denied, limits.>
- Testing seams: <the public surface each AC is checked through: an endpoint, a UI action, a function's inputs and outputs.>
- <Other decision>: <the choice> (because <reason>).

## Out of Scope

- <Thing deliberately not built> (<why, or "later">).

## Manual check

1. <A step the user runs to accept the feature, and the expected result.>
