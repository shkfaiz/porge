---
name: wrap
description: Add the changelog entry for a reviewed ticket using the exact parent ticket title, or a line the user provides when there is no ticket, and commit it locally before the draft PR. Used by do-work after the review gate; also use when the user says "wrap" or "add the changelog entry".
---

# Wrap

Runs after the code review is approved (B3/F6), before the draft PR. Commits locally; **never pushes, never
creates the PR, never writes `notes.md`**.

## Settings

From **Workflow settings** in the nearest `AGENTS.md`: changelog path and exact line format, branch patterns,
ticket system, lint and test commands. No changelog configured → say so and skip.

## Steps

1. **Final run:** lint and the relevant tests. Any failure → stop and report.
2. **Ticket ID** from the branch (`bug/ABC-1234` or `feature/ABC-1234` → `ABC-1234`).
3. **Parent:** if this is a subtask or slice (check `slices.md`, or ask), use the **parent** ticket.
4. **Exact title, word for word:**
   - Jira connected → fetch the title. Don't reword or summarise it: changelog lines are matched to tickets by
     exact title.
   - No Jira, or no ticket (branch named by a short name) → say so and **ask the user for the exact changelog
     line**.
5. **Insert** the line in the configured format directly under the topmost version header. If the parent is already
   listed under that version (e.g. an earlier slice), don't add a duplicate. Show the line.
6. **Commit locally:** `docs(<ID>): changelog`.
7. Return to `do-work`, which asks about the draft PR.
