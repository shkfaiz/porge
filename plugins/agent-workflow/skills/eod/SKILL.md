---
name: eod
description: End-of-day summary in chat of the session's work per ticket, with each ticket's last approved gate and next step, plus proposed AGENTS.md additions as a diff. Writes nothing to ticket folders. Use when the user says "EOD", "end of day", "summarize the session" or "what did we do today".
---

# End of day

Everything goes in the **chat reply**. This skill **never writes to ticket folders** (`notes.md` only changes at
gates) and **never edits `AGENTS.md`**.

1. **Per ticket touched this session:** last approved gate (from `notes.md`), what was done since (from
   `git log` and the conversation), current state (in progress, waiting at a gate, blocked and why), and the next step.
2. **Waiting on the user:** any gate awaiting approval, with what to look at.
3. **Unpushed work:** branches with local commits not yet pushed, so nothing is forgotten.
4. **Learnings:** new patterns, conventions or corrections the user repeated.
5. **AGENTS.md proposals:** if a learning should become a project rule, show it as a diff with one line of
   reason. Skip when nothing new came up.
6. **Jira:** if useful, offer a short status comment per ticket. Jira connected → ask before posting; not
   connected → say so and give the text to paste.

7. **Retro, last:** if no retro ran this session (or the user said "maybe later"), ask: "Run a retro on today's
   session? `yes` → type `/retro` · `maybe later` · `no`". Not installed → mention `dev-setup` step 13 can add it.
   Improvements to this workflow's skills go to the `agent-workflow` repository as an issue or PR.

Keep it short enough to paste into a stand-up note.
