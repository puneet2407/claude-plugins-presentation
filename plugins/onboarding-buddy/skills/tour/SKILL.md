---
name: tour
description: Give a new joiner a guided tour of this repository
disable-model-invocation: true
---

Use the `onboarding-buddy:codebase-guide` agent to produce a tour of this repository for a new team member.

If the user named an area (for example "the payments module"), pass that to the agent so it focuses the end-to-end trace there: $ARGUMENTS

When the agent returns, present its tour as is, then add a short "Questions to ask your team" list of 3 items based on anything the agent marked as unclear.
