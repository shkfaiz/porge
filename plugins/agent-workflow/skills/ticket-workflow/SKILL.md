---
name: ticket-workflow
description: Produce the planning documents for a bug or feature before any code is written, covering sizing, PRD with testable acceptance criteria, grill-me Q&A, vertical slices and an implementation plan with a plain-English test list, saved as drafts in the ticket folder for approval. Used by do-work; also use directly when the user says "prd", "grill me", "slice", "plan" or asks to scope or break down a ticket.
---

# Ticket workflow (planning)

Writes the drafts that the `do-work` gates approve. **This skill never writes `notes.md`, never approves its own
drafts, never creates branches and never touches Jira**; `do-work` does those.

## Settings

From **Workflow settings** in the nearest `AGENTS.md`: ticket folder, too-big thresholds, feature flags, target
architecture. Missing → ask once. Defaults: `tickets/`; too big = more than 4 acceptance criteria, more than ~400
changed lines, more than 3 days, or several screens/endpoints/modules.

## Files

All in `<ticket folder>/<ID>/`, created from `templates/` next to this file (`${CLAUDE_SKILL_DIR}/templates/`).
Every draft starts with `Status: draft`. Only `do-work` changes it to `approved`, after the user approves.
Never overwrite an approved file; if it must change, `do-work` re-opens its gate.
Never write secrets, credentials or customer personal data into these files.

## History check (part of F1 and B1)

When the work changes existing code, find out why it is the way it is **before** writing the PRD or the expected
behaviour. Code written months ago carries decisions that aren't visible in the code itself.

1. **Find the files** the change will touch (read the code path).
2. **Find earlier work on them:**
   - `git log --format='%h %ad %s' --date=short -- <files>` and `git log --grep '<ID>'` (commits carry ticket IDs,
     e.g. `feat(ABC-123): …`); `git blame` on the specific lines when it matters;
   - the pull requests for those commits (`gh pr list --search <commit sha>` or `gh pr view`), including review
     comments that explain choices;
   - **decision notes** in the Decisions folder from Workflow settings (default `docs/decisions/`) that mention
     these files, the module or the earlier ticket IDs;
   - the earlier ticket folders (`<ticket folder>/<old ID>/`), if they exist on this machine;
   - the changelog lines for those tickets.
3. **The existing tests are the current spec.** List the tests that cover this code and what behaviour they pin.
4. **Summarise in a short "History" note** at the top of `prd.md` (or the bug's expected behaviour): earlier
   tickets, decisions that still apply, tests that define today's behaviour, and anything that looks deliberate.
   Ask about each decision that the change would affect: "In ABC-123 offline shows a retry banner. Keep or change?"
5. Nothing found (new code, or history too thin) → say so in one line and move on. Don't invent reasons.

The plan (F4) then lists which existing tests must keep passing and which change on purpose, and why.

## Sizing (part of F1)

| Size | Means | Path |
|---|---|---|
| Bug / trivial | one defect or obvious fix | bug path: expected behaviour (B1), then `tdd` |
| Small | one behaviour, clear scope | short PRD, light grilling, plan |
| Feature | several behaviours or open questions | PRD, grill me, (design), plan |
| Too big | meets any threshold | PRD, grill me, (design), **slices**, plan per slice |
| Rewrite | replaces a module's implementation | PRD, grill me, design, slices by entry point, plan per slice |

(design) = only when a design trigger applies (see System design).

## Bug: expected behaviour (for B1)

Not a PRD. Present in chat (and save to `prd.md` as a short draft):
- **Expected:** "When X, the app should do Y." **Actual:** what happens now.
- **Reproduction steps** and environment (device, OS, app version, account state) if known.
- **Suspected root cause** with the file and function, from reading the code. Say how confident you are.
- **Can it be reproduced by a test?** At which layer (ViewModel, service). If not, why, and how it will be checked.

If the report is unclear or the bug can't be reproduced, ask; don't guess.

## PRD (for F1)

`prd.md`: problem, users, goals, non-goals, **numbered, testable acceptance criteria (AC1, AC2, …)** written as
Given / When / Then, constraints, open questions. Facts come from the ticket and the user; anything assumed is an
open question.

## Grill me (for F1)

Interrogate the user before any design:
- One focused question at a time (or 2–3 closely related), hardest and most ambiguous first.
- Cover: edge cases; empty, error, loading and offline states; permissions; existing users and data migration;
  analytics; accessibility; localisation; rollout, flags and rollback; performance; explicitly out of scope.
- Challenge contradictions with the PRD and with the existing code.
- Record each exchange in `qa.md` as question → answer → decision; update `prd.md` when an answer changes it.
- Done when no acceptance criterion is untestable and no question is open, or the user ends it (open items stay listed).

## System design (for F2: only when a trigger applies)

Run it when any of these apply, or the user asks: a new module or app; a new external API or SDK; a data model
change or migration; a contract shared with other apps or the backend; a rewrite; security- or performance-sensitive
work. Otherwise skip it; the plan's one-paragraph architecture decision is enough.

Write `design.md` from the template:
- **Context and constraints:** what exists today (real paths), what must not change.
- **Options:** 2–3 real alternatives, each with pros, cons and rough cost. Include "fit the current layout" when it's viable.
- **Chosen design and why,** tied to the constraints.
- **Diagram as plain text** (boxes and arrows drawn with characters), readable in any editor or diff:
  ```
  [LoginView] → [LoginViewModel] → [AuthService] → (Auth API)
                       ↓
                [SessionStore]
  ```
- Data model, contracts and APIs; errors; concurrency and threading; testing strategy (what's unit-tested at which
  boundary); migration and rollout; risks.

If architecture, persistence, concurrency or security skills are installed, use them to sharpen the options;
they are optional.

Present the options and the chosen design in chat, then stop for F2. The design feeds the slices (slice 1 proves
it end to end) and every plan's architecture decision.

## Slices (for F3: too big or rewrite only)

Vertical slices, each crossing every layer it needs for one narrow behaviour:
1. Slice 1 = walking skeleton: the thinnest happy path, end to end.
2. Each later slice adds behaviour: an error state, an edge case, the next acceptance criterion.
3. Each slice is independently testable and shippable, hidden behind the feature flag while incomplete; the last
   slice removes the flag. No flag mechanism → ask how unfinished work stays hidden.
4. Every acceptance criterion lands in exactly one slice (coverage check).
5. Rewrites slice by entry point (one public method, screen or endpoint).
6. Never by layer ("slice 1: data layer"). If a slice can't be checked by a user or a test at its boundary, re-cut it.

Write `slices.md` and one sub-folder per slice.

## Plan and test list (for F4)

`impl.md` (in the slice's folder when sliced):

1. **Closest existing example:** the feature or module in the codebase this should look like (real path).
2. **Architecture decision:** fit the current layout (default) or move to the target architecture only when the
   settings' criteria apply; cost; how old and new coexist. Never half-convert a module as a side effect.
3. **Make testable (if needed):** the smallest mechanical change that lets tests inject dependencies (e.g. move a
   dependency lookup into an initializer parameter with a default). Its own step and commit.
4. **Files** to add or change; verify existing paths, mark new ones.
5. **Test list in plain English**, one line per behaviour, mapped to acceptance criteria. This is what the user
   approves, so it must read like the spec:
   ```
   AC2 · Expired plan
   - Given a plan that expired yesterday, the card shows "Renew" instead of "Top up"
   - Given a plan that expires today, the card still shows "Top up"
   ```
   Add the planned test name next to each line (`test_expiredPlan_showsRenewButton`). For rewrites, list the
   characterization tests first. Name anything that can't be unit-tested and how it will be checked instead.
6. **Steps**, risks, feature flag, out of scope.

Present the plan in chat with the test list first, then stop for F4.
