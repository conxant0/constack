---
name: align
description: Agree on what to build before any code. Reads the code, proposes the smallest version, lists the calls that could surprise the user, asks what only the user can decide, then waits for a yes. Use when a request leaves open something people would see, or that gets saved, shown or charged, or when the user says "align".
---

# /align

Agree on the outcome before writing any code. Read the code this touches and what else uses it first. Look up anything you can instead of asking me.

Reply with one short message in plain words:

1. **Goal:** what changes for the person using it, in one or two lines.
2. **Smallest version:** what you will build from what already exists, and what you will not build.
3. **Calls I made:** numbered, so I can overrule one by number. List the ones that could surprise me, and check these places first, because that is where features break: nobody or nothing matches; old data, open screens and saved items from before the change; doing it twice or in a different order; other screens and tools that read the same data; size limits and failures; anything that charges, saves or shows data to someone new.
4. **Questions:** as many as the request needs, and none if nothing is open. Ask when I could reasonably pick differently and the answer changes what gets built, saved, shown or charged. Put the one that changes the most first, and give your recommendation with each. If an answer opens a new question, ask that too before you build.

If your version stores, charges for or exposes something new, say so and name the cheaper version that does not.

Then stop and wait for my yes.

After the yes, the goal, the smallest version and the agreed calls are **the brief**. Build from it in this session, give it to the reviewers in `/final-review`, and put it in the PR. Do not write a spec file. If the plan changes while building, tell me what changed and update the brief.
