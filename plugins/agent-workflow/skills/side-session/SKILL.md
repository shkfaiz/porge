---
name: side-session
description: Open a new Apple Terminal window for side work without starting Claude, after asking what it's for (research spike, new ticket, or a side question on the current ticket), creating the matching document in the ticket folder and copying a starter prompt to the clipboard. New tickets get their own git worktree folder. Use when the user says "side-session", "open a new terminal", "new session", "side question", "spike this" or "start another ticket in parallel".
---

# Side session

Opens a second Terminal window next to the main session, with the right document ready. **Claude is not started**
in the new window; the user decides whether to run it.

## Settings

From **Workflow settings** in the nearest `AGENTS.md`: ticket folder (default `tickets/`), base branch, branch
patterns. The ticket folder lives in the **main checkout** (next to the `AGENTS.md` that defines it), never inside
a worktree.

## Steps

1. **Find the context.** Current folder, git root, current branch. Ticket ID from `bug/<ID>` or `feature/<ID>`
   (none if on another branch).
2. **Ask what it's for** (one question, three choices), then a **one-line topic**:
   - **Research (spike):** look something up or try something out, without changing the ticket.
   - **New ticket:** start separate work in parallel.
   - **Same ticket: side question (aside):** something about the current ticket that shouldn't derail the main flow.
   No current ticket and "same ticket" chosen → ask which ticket.
3. **Create the document** from `templates/` next to this file (`${CLAUDE_SKILL_DIR}/templates/`). Name:
   `<YYYY-MM-DD>-<topic-in-kebab-case>.md`. Never overwrite; add `-2` if the name exists.

| Choice | File | Template |
|---|---|---|
| Research, on a ticket branch | `<tickets>/<ID>/spikes/<date>-<topic>.md` | `spike.md` |
| Research, no ticket | `<tickets>/research/<date>-<topic>.md` | `spike.md` |
| New ticket | `<tickets>/<new ID or name>/intake.md` | `intake.md` |
| Side question | `<tickets>/<ID>/asides/<date>-<topic>.md` | `aside.md` |

   Fill in what's known (topic, ticket, current gate from the last line of `notes.md`, current file or failing test
   if relevant, "spotted while working on <ID>" for intakes). Leave the rest as placeholders.
4. **New ticket only: separate folder.** Ask for the Jira ID (or propose a short name) and bug or feature. Then
   **ask before** running:
   ```bash
   git fetch origin <base>
   git worktree add "../<repo-folder>-<ID>" -b <bug|feature>/<ID> "origin/<base>"
   ```
   The new window opens in the same sub-folder inside the worktree (e.g. `apps/mobile`). The intake document stays
   in the main checkout's ticket folder. If the branch or folder already exists, stop and ask.
5. **Starter prompt:** the first message for Claude in the new window, so that session starts with the right
   context. Copy it with `pbcopy` and show it in chat:
   - Spike: `Read <path to spike>. Help me research this; write findings and a conclusion into that file. Don't change code.`
   - Intake: `Read <absolute path to intake.md>, then start do-work for this ticket.`
   - Aside: `Read <path to aside> and the ticket's approved plan, then help me answer this side question. Write the answer into the aside; don't change the plan.`
6. **Open Apple Terminal** at the folder: `open -a Terminal "<folder>"`. Don't run `claude` or any other command in it.
7. **Tell the user** in two or three lines: the window is open at `<folder>`, the document is at `<path>`, and the
   starter prompt is on the clipboard (type `claude`, then paste with ⌘V, if they want Claude there).

## Rules

- **Never write to `notes.md`.** Spikes, asides and intakes are working notes, not decisions. If one changes the
  plan, `do-work` raises it at the next gate and only the user's approval records it.
- Never commit the ticket folder; never push; the worktree branch stays local until `do-work` gates.
- macOS with Apple Terminal only. Elsewhere (or inside a container without access to the Mac), create the
  document, show the `cd` command and the starter prompt, and say the window couldn't be opened.
- Removing a finished worktree is the user's call: suggest `git worktree remove ../<folder>` only after the
  ticket's branch is merged, and only when asked.
