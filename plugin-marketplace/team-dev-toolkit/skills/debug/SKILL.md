---
name: debug
description: Diagnose a failing test or bug. Finds the root cause, explains it in two sentences, and proposes a fix. Use when a test fails, an error appears, or the user asks why something is broken.
---

Debug the reported failure.

## Steps

1. Reproduce it. Run the failing test or command the user names, or the
   narrowest command that shows the failure:

   ```bash
   npm test
   # or a single file:
   npx vitest run test/<file>.test.ts
   ```

   Capture the exact error and stack trace.

2. Trace the failure to its source. Read the failing test, then follow the
   stack trace into the implementation. Check `git log` and `git diff` on the
   touched files if the failure appeared after a change.

3. Before proposing a fix, decide whether the test is wrong:

   - If the test encodes the intended behavior and the code is wrong, fix the
     code.
   - If the test itself is wrong (wrong expectation, bad setup), say so
     explicitly and propose the corrected test instead.

4. Report in this format:

   - **Root cause**: two sentences maximum. What is wrong and why it produces
     this failure.
   - **Evidence**: the file and line responsible, plus the relevant code.
   - **Proposed fix**: the smallest change that fixes it, as a diff or a clear
     description.
   - **Test change**: only if the test is wrong — otherwise write "none".

## Rules

- Do not edit any files until the user approves the proposed fix.
- Do not modify a test unless you have determined the test is wrong; if you
  do change a test, explain exactly which assertion was incorrect and why.
- Prefer the smallest fix that addresses the root cause over workarounds.
