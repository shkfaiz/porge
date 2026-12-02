---
name: write-agents-md
description: Create or extend a short, project-specific AGENTS.md (plus a one-line CLAUDE.md import) for any stack, new or existing, with a Workflow settings block that the generic do-work, ticket-workflow, tdd, self-review, wrap and eod skills read. Use when asked to write, generate, bootstrap, slim down or update AGENTS.md or AI coding rules for a repo.
---

# Write AGENTS.md

Produce a **short** canonical rules file for a project or monorepo component: `AGENTS.md` (read natively by
Cursor, Codex and other agents) plus `CLAUDE.md` containing only `@AGENTS.md`.

`AGENTS.md` is loaded into every session, so it holds only what is **always true and specific to this project**.
Procedures live in skills, loaded only when needed:

| Where | What |
|---|---|
| `AGENTS.md` (aim for 80–150 lines) | Identity, layout, commands, architecture defaults, hard rules, test essentials, pointers, **Workflow settings**, review checklist |
| Generic workflow skills (shared, same in every repo) | `do-work` (the coordinator: gates, git, decision log), `ticket-workflow`, `tdd`, `self-review`, `wrap`, `eod` |
| Project-specific skills (only where earned) | Deep areas such as routing, a design system, payments: long reference, pitfalls, rejected designs |
| `docs/` | Design decisions and long explanations; AGENTS.md points to them |

## The one rule

**The file never claims something exists when it doesn't.** Every rule is one of:

- **Observed**: the code already does it. Goes in directly, with a real example path.
- **Proposed**: a new standard for an existing codebase. Listed to the user for approval first.
- **Intended**: a decision for code not yet written (new projects), phrased as an instruction ("new features go in …").

## Modes

- **Existing project:** survey, then ask about proposals (steps below).
- **New project** (empty or scaffold only): interview in small batches: product, stack, architecture and layout,
  state/data, DI, testing and the fast test command, lint/format, branching/PR/changelog, ticket system, feature
  flags, design source. Write a lean file; commands are "TBD once set up" until they exist. Add the upkeep rule:
  *the first time a convention is implemented, point to it as the example to copy.*

## Inputs

- `$ARGUMENTS`: the project or component folder; empty → current directory. Monorepo → ask which component
  (one AGENTS.md per component next to its README; root only for repo-wide rules).
- Existing guidance: AGENTS.md, CLAUDE.md, .cursorrules, .cursor/rules, .github/copilot-instructions.md, README,
  CONTRIBUTING, docs/. An existing AGENTS.md is **kept verbatim** and extended; changing its lines needs approval.
  Long procedural sections already in it may be **proposed** for moving into a skill.
- A sibling project's AGENTS.md: ideas and shared contracts only; verify before reusing any rule.

## Steps (existing project)

1. **Inventory existing guidance**; note stale items (missing paths, another agent's tool names, skills or commands that don't exist).
2. **Identify the project type** (mobile, web, backend, library, CLI, infra, monorepo).
3. **Survey:** CI and build files for exact commands, including a **fast single-test command**; layout; competing
   architecture patterns (**count** them) and one recent feature end to end; DI, navigation, state, errors;
   generated code; tests, mocks, fixtures; UI tokens and components, or API schemas and migrations; shared
   contracts; branch pattern, PR template, changelog path and exact line format, ticket system, feature-flag mechanism.
4. **Classify** each rule as observed or proposed; give numbers where code is split.
5. **Decide placement:** always-true rules → AGENTS.md; procedures → the generic skills; a deep area with lots of
   reference or known pitfalls → propose a project-specific skill (name, description, what it would hold).
6. **Ask the user** (one message): proposed rules; target architecture and when to move to it; too-big
   thresholds; ticket folder location; proposed project skills; anything ambiguous. User absent → observed rules
   only, proposals listed in the report.
7. **Write** `AGENTS.md` from the skeleton and `CLAUDE.md` as `@AGENTS.md`. Add the ticket folder (default `tickets/`) to
   `.gitignore`.
8. **Check the workflow skills:** look for `do-work`, `ticket-workflow`, `tdd`, `self-review`, `wrap`, `eod` in the
   project's `.claude/skills/`, the user's skills, or installed plugins. Missing → say which, and that the
   triggers in AGENTS.md won't work until they're installed.
9. **Verify:** `test -e` every path, grep every symbol and command; fix or remove what doesn't resolve. Over ~150
   lines → move detail to `docs/` or a project skill and leave a pointer.
10. **Report:** what was added, proposals needing sign-off, stale items, missing skills. Don't commit or open a PR unless asked.

## Skeleton

Headings in this order; omit any without evidence. Placeholders in angle brackets. Prefer one-line bullets.

```markdown
# <Project name>: agent guide

<One line: what it is, language(s), main frameworks.> Human docs: `README.md`.
Canonical AI rules; Claude Code loads this via `CLAUDE.md`. <Related projects' AGENTS.md, if any.>

## Layout
- Run commands from `<folder>` (<why>).
- <folder> — <what it holds> (one line each; docs folder: "read before changing that area")

## Commands
- Build `<cmd>` · Lint `<cmd>` · Test all `<cmd>` · Test one `<cmd>`
- <environment or toolchain trap, one line each>
- Can't build or run here → say so and list the commands; never report unverified work as verified.

## Never hand-edit   (if any)
- `<generated path>` — from `<source/tool>`

## Architecture
- Features look like `<real example folder>`: <anatomy in one line>.
- <pattern in use, with counts if split>; new code uses <default>; changes match the surrounding code.
- <state / navigation / DI / errors: one line each, with the real type or file>
- **Before coding a feature, decide and record in the plan:** fit the current layout (default), or move to
  <target> only when <criteria>. Never half-convert a module as a side effect.

## Hard rules
- Never <rule> — <reason>.   (5–10 bullets: the project's non-negotiables)

## Testing
- <framework>; tests in `<path>` mirroring sources; mocks via <mechanism>; fixtures via <helper>.
- New logic is written test-first (`tdd` skill). Contract tests in `<file>` are never deleted.

## Read before changing
- <area> → `<docs path>` or the `<project-skill>` skill   (critical areas, design system, contracts)
- Lasting decisions → `<docs/decisions/>`: read the notes for an area before changing it

## Workflow settings
| Key | Value |
|---|---|
| Ticket system | <Jira, keys like ABC-123; or "none"> |
| Base branch | <develop> |
| Branches | `feature/<ID>`, `bug/<ID>` (ID = ticket key, or a short name when there's no ticket) |
| Ticket folder | <tickets/ (gitignored)> |
| Changelog | <path>; line `<exact format>` under the topmost version header |
| Lint / Test all / Test one | <cmd> / <cmd> / <cmd> |
| Feature flags | <mechanism> |
| Too big | > <4> ACs · > <400> changed lines · > <3> days · several screens/endpoints/modules |
| Target architecture | <pattern>, when <criteria>; otherwise fit the current layout |
| Decisions | <docs/decisions/> (lasting decision notes, committed) |

## Workflow
Start any bug or feature with `do-work` (ticket ID, or paste the description). It runs `ticket-workflow`,
`tdd`, `self-review` and `wrap`; `eod` summarises a session. After a draft PR, the user may run
`/loop /pr-watch <ID>`; never `/ship` or `/steward`.
- **Gates need an explicit yes from the user in chat:** bug B1 expected behaviour, B2 push for review, B3 review
  done, B4 draft PR; feature F1 scope, F2 design, F3 slices, F4 plan and test list, F5 push for review, F6 review done, F7 draft PR.
- **No code before F4 (or B1).** Never push, open a PR or change Jira without the user's yes; never push to
  `<base>` or force-push.
- `<ticket folder>/<ID>/notes.md` is an append-only decision log, written only at gates.

## Review checklist
- [ ] <project-specific checks: the rules most often broken here>
- [ ] Architecture decision followed; one slice per PR; flag in place if incomplete
- [ ] Every acceptance criterion in scope has a test; lint and tests pass (or stated not run)
```

The lines that must stay in AGENTS.md even with skills installed: the **gates and git rules** in Workflow
and the **hard rules**, because skills load only when triggered and other tools may not read them.

## Rules

- **Never invent** a path, symbol, command or value; grep first.
- **Never mention tools, skills or commands that don't exist** in this repo, this agent, or the skills checked in step 8.
- **No procedures in AGENTS.md.** Step-by-step workflows belong in skills; AGENTS.md names the trigger.
- **Describe the codebase honestly;** set the rule for new code where conventions are split.
- **Real examples** over descriptions; **a reason** for any non-obvious rule.
- **Rules for agents, not onboarding for humans;** account setup and secrets stay in the README.
- **No secrets** in AGENTS.md.
- **Self-edits go through review;** the `eod` skill proposes diffs, never edits.

## Traps

- **Copying a sibling project's rules:** translate the intent into this codebase's mechanism and verify it.
- **Overwriting an existing AGENTS.md:** extend it; propose moves into skills rather than deleting.
- **A rule nobody follows:** 2 of 200 files is a proposal.
- **Length creep:** every new section must pass "is this always true, and needed in most sessions?"; if not, it's a pointer.
- **Monorepo placement:** Claude Code only loads a nested CLAUDE.md when working in that folder; start the agent from the component folder.
- **Generic filler:** "write clean code" adds nothing.
