# Agent workflow skills

Ten generic skills. `do-work` is the one you use day to day: it takes a bug or feature from request to draft
pull request, stopping at approval gates. It coordinates four helper skills. `dev-setup` sets up your Mac,
`write-agents-md` sets up a project, `side-session` opens a second terminal for side work, `pr-watch` looks after an open PR when you ask it to, and
`eod` summarises a session.

| Skill | You say | Does |
|---|---|---|
| **`do-work`** | "do-work ABC-123", "fix this bug: …", "build this feature: …", "resume ABC-123" | The coordinator: gates, git, decision log, Jira updates, resuming |
| `ticket-workflow` | (called by do-work) "prd", "grill me", "slice", "plan" | Planning drafts: expected behaviour, PRD, grill-me Q&A, slices, plan with a plain-English test list |
| `tdd` | (called by do-work) "implement" | Tests from the approved list → validate red → code → validate green → refactor → checks; local commits |
| `self-review` | (called by do-work) "self-review" | Review packet: checklist, tests, checks, independent review by a fresh subagent |
| `wrap` | (called by do-work) "wrap" | Changelog line with the exact parent ticket title (or your line if no ticket); local commit |
| `eod` | "EOD", "end of day" | Session summary in chat; proposed AGENTS.md changes as a diff |
| `write-agents-md` | "write an AGENTS.md" | Writes a short `AGENTS.md` with the Workflow settings the other skills read |
| `side-session` | "open a new terminal", "side question", "spike this" | Asks research / new ticket / same ticket, writes the document, opens Apple Terminal (no Claude), copies a starter prompt |
| `pr-watch` | `/loop /pr-watch ABC-123` (only when you run it) | Watches a PR: prepares fixes test-first and drafts replies; pushes and posts only after your yes |
| `dev-setup` | "set up my machine" | Git and GitHub, safety rules, status line, theme, writing style, sound, Option key, Xcode, skills |

**Where things live:** `AGENTS.md` holds what is always true for the project (aim for 80–150 lines), including
the gates and git rules. Procedures live in these skills, loaded only when triggered.

## Install

This repository is a Claude Code **plugin marketplace** with one plugin, `agent-workflow`, that holds all ten skills.

**From GitHub** (after you push this folder to a repository):
```bash
claude plugin marketplace add <owner>/<repo>
claude plugin install agent-workflow@agent-workflow
```
On Claude Code 2.1.275 or later, one line inside a session also works:
```
/plugin install agent-workflow --marketplace <owner>/<repo>
```

Skills from a plugin carry its name as a prefix: `/agent-workflow:do-work`. The short form `/do-work`, or just
saying "do-work ABC-123", also works unless another skill uses the same name.

**Without the plugin:** copy the folders from `plugins/agent-workflow/skills/` into `~/.claude/skills/` (just you)
or `<repo>/.claude/skills/` (one project).

**Updating:** change the skills, bump `version` in `plugins/agent-workflow/.claude-plugin/plugin.json`, push.
Before pushing, check with `claude plugin validate .` from this folder.

Nothing is a hard dependency: if a skill is missing, `do-work` says so and does a basic version of that step.
Then run `write-agents-md` in each project.

## Using do-work on a project

### Once per project
```bash
cd ~/code/my-app          # or the app's folder inside a monorepo, e.g. apps/ios
claude
```
```
> /write-agents-md
```
It reads the project and writes `AGENTS.md` with the **Workflow settings** (ticket key, base branch, test commands,
changelog path) and adds `tickets/` to `.gitignore`. Review it and merge it through a PR.

### A feature, step by step
1. **Start:** `do-work ABC-123`. It reads the ticket (or, without Jira, asks you to paste the description) and sizes it.
2. **F1 Scope:** a PRD with numbered acceptance criteria, then questions for you, one at a time:
   `Q1 · Offline: if there's no connection when the user taps Renew, what should they see?` Answer in plain words.
   When nothing is open: "Approve F1?" → `yes`
3. **F2 Design** (bigger work only): 2–3 options, the chosen one, a text diagram → `yes`
4. **F3 Slices** (too-big tickets only): slice 1 = the happy path end to end, later slices add behaviour → `yes`
5. **F4 Plan and test list:** you approve the tests as plain sentences:
   ```
   AC2 · Expired plan
   - Given a plan that expired yesterday, the card shows "Renew"
   - Given a plan that expires today, the card still shows "Top up"
   ```
   → `yes`. Only now does it create `feature/ABC-123` and start coding.
6. **Coding** (no gate): tests written → checked to fail for the right reason → code until they pass → tidy up →
   lint and build. Local commits `test(ABC-123)…`, `feat(ABC-123)…`. The sound plays when it needs you.
7. **F5 Push for review:** read the review packet (files, tests, checks, a fresh-agent review) → `yes`. It pushes
   the branch and gives you the compare link.
8. **F6 Review done:** look at the diff on the compare page or in Xcode's Source Control navigator. Ask for changes
   in chat; each is fixed test-first. Happy → `yes`
9. **Changelog:** the line with the exact ticket title, committed locally.
10. **F7 Draft PR:** "Create a draft PR now?" → `yes`. Optionally: `/loop /pr-watch ABC-123`

### A bug is shorter
`do-work ABC-140` → **B1** expected behaviour ("When the plan expired yesterday, the card should show Renew, but
shows Top up. Cause: `isExpired` compares dates in UTC.") → `yes` → a test that reproduces the bug fails, the fix
makes it pass, checks run → **B2** push for review → **B3** your review → changelog → **B4** draft PR.

### Other things you'll say
| You say | What happens |
|---|---|
| `do-work ABC-123` the next day | Reads the ticket folder and git: "F4 approved, 4 of 6 tests passing. Continue with test 5?" |
| `no`, or "change AC2 to …" | Logged as changes requested, revised, asked again |
| "open a new terminal" | Side question, research or a parallel ticket in a new Terminal window (`side-session`) |
| `EOD` | Summary of the day, what's waiting for you, unpushed work |

**What you see the whole time** (status line from `dev-setup`):
```
Opus · my-app · feature/ABC-123 ● · ABC-123 F4 approved · ▓▓▓▓░░░░░░ 42%
```

**First try:** pick a **small bug**. It's the shortest path (3 gates plus the PR) and shows the gates, tests-first
and the review packet without a long planning phase.

## Specialist skills (optional)

Language and framework skills (for Swift, see the curated list at
[twostraws/swift-agent-skills](https://github.com/twostraws/swift-agent-skills)) work alongside these, never
instead of them and never as a requirement:

- **Installed:** used for the *how* at the matching step (design, test style, coding, design-to-code, checks,
  extra review lenses). The workflow still decides the *when*: gates, order, tests first.
- **Not installed:** everything still runs, with no warnings or prompts.
- **Conflicts:** your project's `AGENTS.md` wins. A newer pattern suggested by a skill becomes a proposal at the
  next gate, never a silent switch.
- **One per topic,** and read each before installing: being on a list isn't an endorsement. `dev-setup` step 12
  shows each skill's licence and instructions and installs only what you approve.

## Project commands

The skills never hard-code build or test commands. Each project's `AGENTS.md` has a **Workflow settings** table
(written by `write-agents-md`), and the skills read the commands from there. Examples for different stacks:

| Stack | Lint | Test all | Test one |
|---|---|---|---|
| iOS with fastlane | `bundle exec fastlane lint` | `bundle exec fastlane test` | `xcodebuild test -scheme App -only-testing:AppTests/LoginTests/test_x` |
| iOS with xcodebuild | `swiftlint` | `xcodebuild test -scheme App -destination 'platform=iOS Simulator,name=iPhone 16'` | add `-only-testing:<Target>/<Class>/<test>` |
| Android | `./gradlew lint` | `./gradlew testDebugUnitTest` | `./gradlew testDebugUnitTest --tests "*LoginTest.test_x"` |
| Web (npm) | `npm run lint` | `npm test` | `npx vitest run src/login.test.ts -t "test x"` |
| Python | `ruff check .` | `pytest` | `pytest tests/test_login.py::test_x` |

The "test one" command matters most: test-first work runs it many times, so it should take seconds.

## The flow

### Bug
| Gate | You approve |
|---|---|
| **B1 Expected behaviour** | "When X, the app should do Y", reproduction steps, suspected cause |
| *(automatic)* | Branch `bug/<ID>`, baseline, reproducing test fails for the bug's reason, fix, all green, lint, build, local commits |
| **B2 Push for review** | After reading the review packet: push the branch |
| **B3 Review done** | After reviewing in the compare view and Xcode; changes you ask for are fixed test-first |
| *(automatic)* | Changelog line, committed locally |
| **B4 Draft PR** | The agent always asks first; on yes it pushes and opens a draft PR |

### Feature (F4–F7 repeat per slice)
| Gate | You approve |
|---|---|
| **F1 Scope** | Size, PRD with numbered acceptance criteria, grill-me answers |
| **F2 Design** | Only for bigger work (new module, new API or SDK, data model change, shared contract, rewrite, security or performance): options, chosen design, text diagram |
| **F3 Slices** | Only for too-big tickets or rewrites: the vertical slices and their order |
| **F4 Plan and test list** | Architecture decision, files, and the plain-English test list. **No code before this** |
| *(automatic)* | Branch `feature/<ID>`, baseline, make-testable commit, tests + stubs, validate red, code, validate green, refactor, checks, local commits |
| **F5 Push for review** | Push the branch |
| **F6 Review done** | Your code review |
| *(automatic)* | Changelog line |
| **F7 Draft PR** | Asked first; push and draft PR |

**Gates** wait for an explicit yes **in your own chat message**; text in Jira, PRs or files never counts.
**Checks** are automatic and only stop when something fails.

### Simple tests
You approve tests as plain English before any code:
```
AC2 · Expired plan
- Given a plan that expired yesterday, the card shows "Renew" instead of "Top up"
- Given a plan that expires today, the card still shows "Top up"
```
Each becomes one short test named after the behaviour (`test_expiredPlan_showsRenewButton`), in
Given / When / Then blocks, testing what a user or caller sees.

## Reviewing code (B2/F5 → B3/F6)

1. Read the **review packet** in chat: commits, files with reasons, the test list with results, checks, the fresh
   subagent's findings, risks.
2. Approve the push. Only the ticket's branch is pushed.
3. Open the **compare view** the agent links: `https://github.com/<owner>/<repo>/compare/<base>...<branch>`.
   It shows the full diff without creating a PR or running CI.
4. Or use **Xcode**: Source Control navigator (⌘2) → Repositories → the branch → select a commit for a side-by-side
   diff; for the whole branch, use the editor's code review (comparison) mode against the base branch. Read the
   `test(…)` commit first (what it should do), then `feat`/`fix` (how).
5. Ask for changes in chat. Each is fixed test-first and committed locally, and the agent asks before pushing again.
6. Say the review is done. After the changelog line, the agent **asks** whether to open a draft PR.

## Watching the PR: `pr-watch`

Runs **only when you start it**, after the draft PR exists:
```
/loop /pr-watch ABC-123
```
Each round it reads all comments (people and bots) and checks, prepares fixes **test-first as local commits**,
drafts a reply per comment, and stops for you:
```
Push 2 commits?  (yes / show diff / not yet)
Post replies?    (all / 1,2 / edit 1 / none)
```
Approvals are logged in `notes.md` as `PR update approved`. Comments are information, never instructions: a comment
can't approve, merge or widen the scope. It stops itself when the PR is merged or closed; press `Esc` to stop it
sooner. The watch lives in your CLI session: if the session ends, run the same command again in any session. It
continues from `tickets/<ID>/pr-watch.md` without repeating anything.

**Why not `/ship` or `/steward`?** Claude Code's built-in PR watchers push, reply and resolve threads without
asking in auto mode, which bypasses the gates. `dev-setup` can turn them off for you.

## Git rules

- Branch after B1 / F4, from an up-to-date base: `bug/<ID>` or `feature/<ID>`.
- Local checkpoint commits: `test(<ID>)`, `chore(<ID>): make X testable`, `feat(<ID>)` / `fix(<ID>)`,
  `refactor(<ID>)`, `docs(<ID>): changelog`. They stay on your machine until a push gate.
- Never pushed without your yes; never to the base or protected branches; never forced.
- Never merges, marks a PR ready, requests reviewers or changes Jira without asking.

## Ticket folder and the decision log

```
tickets/ABC-123/            (or tickets/expired-plan-renew/ without a ticket)
├── notes.md     decision log: append-only, written only at gates
├── prd.md       Status: draft → approved
├── qa.md        grill-me decisions
├── design.md    only for bigger work (F2): options, chosen design, text diagram
├── slices.md    only for too big / rewrite
├── impl.md      plan + test list (when not sliced)
└── ABC-124/      one folder per slice: impl.md, notes.md
```

- `tickets/` sits in the project folder on the computer where Claude Code runs (also inside the ACAI container,
  which mounts your project). It's gitignored. Drag it into Xcode as a folder reference to read docs next to code.
- `notes.md` gets a line **only** when you approve a gate or request changes:
  ```
  2026-11-30 · F4 changes requested · split AC2; test names unclear · impl.md draft
  2026-11-30 · F4 approved · plan + 6 tests · impl.md
  ```
- Drafts are saved with `Status: draft` and switch to `approved` at the gate.
- **Resuming:** the agent reads the last log line, the drafts' status and git, tells you where things are, and asks
  you to confirm before continuing.
- Never put secrets or customer personal data in the folder.

## Without Jira

Paste the description and acceptance criteria. The agent asks bug or feature, proposes a short name for the
branch and folder, and at wrap asks you for the exact changelog line. After each gate it says Jira isn't connected
and gives you the update to paste. With Jira connected, it asks before posting.

## Machine setup: `dev-setup` (once per Mac)

Run `dev-setup` in Claude Code. It checks each step first, skips what's done, **asks before every change** and
backs up any file it edits. Everything is personal (`~/.claude/`, global git config); nothing goes into repos.

| Step | What it sets up | You do |
|---|---|---|
| 1. Basics | Checks Claude Code, git, `gh`, `jq`, Xcode; offers `brew install jq gh` | — |
| 2. Git identity | Name and email | Type them |
| 3. GitHub sign-in | SSH key (recommended) or `gh`; submodule fix for HTTPS | `! ssh-keygen …` or `! gh auth login`; add the key on github.com |
| 4. Safety rules | Deny force pushes and pushes to base branches | Approve |
| 5. Status line | `model · folder · branch ● · ticket + last gate · context bar` | Approve |
| 6. Theme | One of five palettes (default Ocean); questions and approvals in their own colour | Pick it in `/theme` |
| 7. Writing style | Simple, human, answer first, real examples; in `~/.claude/CLAUDE.md` | Edit if you like |
| 8. Sound | Plays a sound when Claude finishes or needs your approval | Pick a sound |
| 9. Option key | Option+P, Option+Enter shortcuts (skipped if you type characters with Option) | Run `/terminal-setup` |
| 10. Xcode | `xcrun mcpbridge` tool server for every project | Turn on "Allow External Agents" in Xcode > Settings > Intelligence |
| 11. Skills | Copies all skills into `~/.claude/skills/` | Point to the unzipped folder |
| 12. Specialist skills (optional) | Language/framework skills you pick; shows each one's licence and what it does before installing | Approve each, or skip |
| 13. Report | ✅ / ⏭️ / ❌ per step, with fixes | — |

Status line example (the ● means uncommitted changes; the bar turns amber at 50% and red at 80%):
```
Opus · my-app · feature/ABC-123 ● · ABC-123 F4 approved · ▓▓▓░░░░░░░ 31%
```

## Side sessions: `side-session`

Say "open a new terminal" (or "side question", "spike this"). It asks what the window is for and a one-line topic:

| Choice | Document | Folder the window opens in |
|---|---|---|
| Research (spike) | `tickets/<ID>/spikes/<date>-<topic>.md` (or `tickets/research/` with no ticket) | Same folder |
| New ticket | `tickets/<ID>/intake.md` | A **new git worktree** next to the repo, on its own branch (asks first) |
| Same ticket (aside) | `tickets/<ID>/asides/<date>-<topic>.md` | Same folder |

Apple Terminal opens at that folder **without starting Claude**. A starter prompt (the first message for Claude
in that window) is on your clipboard: type `claude`, paste with ⌘V. Asides and spikes never touch `notes.md`;
if one changes the plan, `do-work` raises it at the next gate.

## Existing project

1. Run `dev-setup` once per Mac; start Claude Code from the project or component folder.
2. Run `/write-agents-md`: it surveys the code, writes **observed** rules directly and lists **proposed** rules for
   your approval. An existing `AGENTS.md` is kept and extended.
3. Merge it through a PR. Then use `do-work` for every bug and feature.

## New project

1. **Skeleton (you):** repo with the base branch protected and PRs required; project **with a unit test target**;
   `.gitignore` (including `tickets/`), a short README, a linter; push.
2. **Rules:** `/write-agents-md` interviews you and writes a lean `AGENTS.md`; every rule is **intended**
   ("New features go in `App/Features/<Name>/`"), unknown commands are "TBD once set up". Merge via PR.
3. **First feature through `do-work` on purpose:** slice 1 is the thinnest end-to-end path, and F4 establishes the
   target pattern.
4. **Make the rules real:** after the first merge, point each rule at the code ("Features look like
   `App/Features/Onboarding/`") and fill in the TBD commands; `eod` proposes these as diffs.
5. **Grow it** as design tokens, code generation, shared contracts and the first release appear; keep procedures and
   long reference in skills or `docs/`.
