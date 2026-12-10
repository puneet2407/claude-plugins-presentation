---
name: pick-up-ticket
description: Pick up a ticket from the team board and plan the work
disable-model-invocation: true
---

Help me pick up a ticket.

1. If I gave a ticket id ($ARGUMENTS), fetch it with the team-tickets `get_ticket` tool. Otherwise call `list_tickets` with status "To do" and suggest the highest-priority unassigned one.
2. Read the ticket's description and acceptance criteria.
3. Search this repository for the code the ticket touches.
4. Reply with: a one-line summary, the files you expect to change, a step-by-step plan, and the tests that would prove each acceptance criterion.
5. Suggest a branch name in the form `<ticket-id>-<short-slug>`. Do not start coding until I say go.
