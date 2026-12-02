<div align="center">

# 🧭 iOS-agent-workflow

**A gated, test-first ticket workflow for Claude Code.**<br>
Claude plans, tests and codes. You approve every step that matters.

![Claude Code plugin](https://img.shields.io/badge/Claude_Code-plugin-D97757)
![Skills](https://img.shields.io/badge/skills-10-6B8CFF)
![Version](https://img.shields.io/badge/version-1.0.0-2DD4BF)
![Stack](https://img.shields.io/badge/stack-any-A78BFA)
![Also works with](https://img.shields.io/badge/also_works_with-GitHub_Copilot-24292F)

[Quick start](#quick-start) · [How it works](#how-it-works) · [Skills](#skills) · [A day with do-work](#a-day) · [Reviewing](#reviewing) · [Setup](#setup) · [FAQ](#faq) · [Credits](#credits)

</div>

---

## ✨ Why

| | |
|---|---|
| 🚦 **You stay in control** | Work stops at clear gates (scope, design, plan, push, review, PR) and waits for your yes. |
| 🧪 **Tests come first** | You approve the tests as plain sentences before any code is written. |
| 🔒 **Nothing leaves your Mac without a yes** | Commits stay local; every push, PR, reply and Jira update is asked first. |
| 📒 **Decisions are written down** | Each ticket keeps an append-only log of what you approved and when. |
| 🗂️ **Remembers why** | Changing code months later starts with its history: earlier tickets, PRs, tests and decision notes. |
| ♻️ **Picks up where you left off** | A new session reads the ticket folder and git, then tells you where things stand. |
| 🧩 **Works with any stack** | Commands come from each project's `AGENTS.md`: Swift, Kotlin, web, Python. |

---

<a id="quick-start"></a>

## 🚀 Quick start

```bash
# 1. Install the plugin (once per Mac)
claude plugin marketplace add shkfaiz/porge
claude plugin install agent-workflow@agent-workflow
```
```text
# 2. Set up your Mac (once): git, safety rules, status line, theme, sound, Xcode
> dev-setup

# 3. Set up a project (once per project), then merge the AGENTS.md it writes
> /write-agents-md

# 4. Work a ticket
> do-work ABC-123
```

> [!TIP]
> **First try:** pick a **small bug**. It's the shortest path (three gates and the PR) and shows the gates, the
> tests-first step and the review packet without a long planning phase.

---

<a id="how-it-works"></a>

## 🗺️ How it works

### Feature

```mermaid
flowchart LR
    start(["do-work ABC-123"]) --> F1{{"F1 Scope"}}
    F1 -->|bigger work| F2{{"F2 Design"}}
    F1 --> big{"Too big?"}
    F2 --> big
    big -->|yes| F3{{"F3 Slices"}}
    big -->|no| F4{{"F4 Plan + test list"}}
    F3 --> F4
    F4 --> code["Tests → code → checks"]
    code --> F5{{"F5 Push for review"}}
    F5 --> F6{{"F6 Review done"}}
    F6 --> log["Changelog"]
    log --> F7{{"F7 Draft PR"}}
    F7 -.->|optional| watch["/loop /pr-watch"]

    classDef gate fill:#FFF4E0,stroke:#F5A524,color:#111
    classDef auto fill:#EEF2FF,stroke:#6B8CFF,color:#111
    class F1,F2,F3,F4,F5,F6,F7 gate
    class code,log,watch auto
```

### Bug

```mermaid
flowchart LR
    start(["do-work ABC-140"]) --> B1{{"B1 Expected behaviour"}}
    B1 --> fix["Reproduce in a test → fix → checks"]
    fix --> B2{{"B2 Push for review"}}
    B2 --> B3{{"B3 Review done"}}
    B3 --> log["Changelog"]
    log --> B4{{"B4 Draft PR"}}

    classDef gate fill:#FFF4E0,stroke:#F5A524,color:#111
    classDef auto fill:#EEF2FF,stroke:#6B8CFF,color:#111
    class B1,B2,B3,B4 gate
    class fix,log auto
```

🟧 **Gates** wait for your approval. 🟦 **Checks and steps** run on their own and only stop when something fails.

<details>
<summary><b>What you approve at each gate</b></summary>

**Bug**

| Gate | You approve |
|---|---|
| **B1 Expected behaviour** | "When X, the app should do Y", reproduction steps, suspected cause |
| *(automatic)* | Branch `bug/<ID>`, baseline, a test that fails because of the bug, fix, all green, lint, build, local commits |
| **B2 Push for review** | After reading the review packet: push the branch |
| **B3 Review done** | After reviewing in the compare view and Xcode; changes you ask for are fixed test-first |
| *(automatic)* | Changelog line, committed locally |
| **B4 Draft PR** | Always asked first; on yes it pushes and opens a draft PR |

**Feature** (F4–F7 repeat per slice)

| Gate | You approve |
|---|---|
| **F1 Scope** | Size, PRD with numbered acceptance criteria, grill-me answers |
| **F2 Design** | Only for bigger work (new module, new API or SDK, data model change, shared contract, rewrite, security or performance): options, chosen design, text diagram |
| **F3 Slices** | Only for too-big tickets or rewrites: vertical slices and their order |
| **F4 Plan and test list** | Architecture decision, files, the plain-English test list. **No code before this** |
| *(automatic)* | Branch `feature/<ID>`, baseline, make-testable commit, tests + stubs, check they fail, code, check they pass, refactor, checks, local commits |
| **F5 Push for review** | Push the branch |
| **F6 Review done** | Your code review |
| *(automatic)* | Changelog line |
| **F7 Draft PR** | Asked first; push and draft PR |

</details>

> [!IMPORTANT]
> A gate is approved **only by an explicit yes in your own chat message**. Text in Jira, PR comments or files
> never counts, whatever it says.

---

<a id="skills"></a>

## 🧰 The skills

**Everyday**

| Skill | You say | What it does |
|---|---|---|
| 🧭 **`do-work`** | `do-work ABC-123`, "fix this bug: …", "build this feature: …" | The coordinator: gates, git, decision log, Jira updates, resuming |
| 👀 `pr-watch` | `/loop /pr-watch ABC-123` *(only when you run it)* | Watches the PR: prepares fixes test-first, drafts replies, pushes and posts only after your yes |
| 🪟 `side-session` | "open a new terminal", "side question", "spike this" | A second Terminal window for research, a parallel ticket or a side question, with its document ready |
| 🌙 `eod` | `EOD` | Day summary, what's waiting for you, unpushed work, proposed `AGENTS.md` changes |

**Helpers** (run by `do-work`, also callable on their own)

| Skill | What it does |
|---|---|
| 📝 `ticket-workflow` | Expected behaviour, PRD, grill-me Q&A, system design, slices, plan with a plain-English test list |
| 🧪 `tdd` | Tests from the approved list → check they fail → code → check they pass → refactor → checks |
| 🔍 `self-review` | Review packet: checklist, tests, checks, and an independent review by a fresh subagent |
| 📦 `wrap` | Changelog line with the exact (parent) ticket title |

**Setup**

| Skill | What it does |
|---|---|
| 🛠️ `dev-setup` | Sets up your Mac: git and GitHub, safety rules, status line, theme, writing style, sound, Xcode, skills |
| 📐 `write-agents-md` | Writes a short `AGENTS.md` for a project, with the Workflow settings the other skills read |

**Optional add-on:** 🔁 `/retro` from [Matt Pocock's skills](https://github.com/mattpocock/skills) looks back at a
session and suggests improvements to your setup and these skills. It's offered at the very end (after the draft PR
or at `EOD`) with a *maybe later* option; you run it by typing `/retro`. `dev-setup` step 13 can install it.

> [!NOTE]
> **Nothing is a hard dependency.** If a helper skill is missing, `do-work` says so once and does a basic version
> of that step.

---

<a id="a-day"></a>

## 📅 A day with do-work

### A feature, step by step

1. **Start:** `do-work ABC-123`. It reads the ticket (or, without Jira, asks you to paste it) and sizes the work.
2. **F1 Scope:** when it changes existing code, a **history check** first (earlier tickets, PRs, decision notes, the
   tests that define today's behaviour). Then a PRD with numbered acceptance criteria, and questions, one at a time:
   ```text
   Q1 · Offline: if there's no connection when the user taps Renew, what should they see?
   ```
   Answer in plain words. When nothing is open: *"Approve F1?"* → `yes`
3. **F2 Design** *(bigger work only)*: 2–3 options, the chosen one, a text diagram → `yes`
4. **F3 Slices** *(too-big tickets only)*: slice 1 is the happy path end to end; later slices add behaviour → `yes`
5. **F4 Plan and test list:** the step that matters most. You approve the tests as sentences:
   ```text
   AC2 · Expired plan
   - Given a plan that expired yesterday, the card shows "Renew"
   - Given a plan that expires today, the card still shows "Top up"
   ```
   → `yes`. Only now does it create `feature/ABC-123` and start coding.
6. **Coding** *(no gate)*: tests written → checked to fail for the right reason → code until they pass → tidy up
   → lint and build. Local commits `test(ABC-123)…`, `feat(ABC-123)…`. A sound plays when it needs you.
7. **F5 Push for review:** read the review packet → `yes`. It pushes the branch and gives you the compare link.
8. **F6 Review done:** read the diff, ask for changes in chat (each fixed test-first). Happy → `yes`
9. **Changelog:** the line with the exact ticket title, committed locally.
10. **F7 Draft PR:** *"Create a draft PR now?"* → `yes`. Optionally: `/loop /pr-watch ABC-123`
11. **Retro** *(optional, last)*: *"Run a retro on this session?"* → `yes` (type `/retro`), `maybe later` (asked
    again at EOD) or `no`.

### A bug is shorter

`do-work ABC-140` → **B1** *"When the plan expired yesterday, the card should show Renew, but shows Top up. Cause:
`isExpired` compares dates in UTC."* → `yes` → a test reproduces the bug, the fix makes it pass, checks run →
**B2** push → **B3** your review → changelog → **B4** draft PR.

### Other things you'll say

| You say | What happens |
|---|---|
| `do-work ABC-123` the next day | *"F4 approved, 4 of 6 tests passing. Continue with test 5?"* |
| `no`, or "change AC2 to …" | Logged as changes requested, revised, asked again |
| "open a new terminal" | Research, a parallel ticket or a side question in a new window |
| `EOD` | Summary of the day and what's waiting for you |

### What you see the whole time

```text
Opus · my-app · feature/ABC-123 ● · ABC-123 F4 approved · ▓▓▓▓░░░░░░ 42%
```
Model · folder · branch (● = uncommitted changes) · ticket and last approved gate · how close the conversation
is to being compacted (green, amber from 50%, red from 80%). With an auto-compact window set, it reads e.g.
`80% of 300K`.

### Simple tests

Every approved sentence becomes one short test named after the behaviour (`test_expiredPlan_showsRenewButton`), in
Given / When / Then blocks, testing what a user or caller sees: no loops, no `if`s, about 15 lines.

---

<a id="reviewing"></a>

## 🔍 Reviewing and the PR

### Reviewing code (B2/F5 → B3/F6)

1. Read the **review packet** in chat: commits, files with reasons, test results, checks, the fresh subagent's
   findings, risks.
2. Approve the push. Only the ticket's branch is pushed.
3. Open the **compare view** it links (`github.com/<owner>/<repo>/compare/<base>...<branch>`): the full diff, no PR,
   no CI.
4. Or use **Xcode**: Source Control navigator (⌘2) → Repositories → the branch → a commit, side by side. Read the
   `test(…)` commit first (*what* it should do), then `feat`/`fix` (*how*).
5. Ask for changes in chat; each is fixed test-first, and it asks before pushing again.
6. Say the review is done. After the changelog line, it **asks** whether to open a draft PR.

### Watching the PR: `pr-watch`

Runs **only when you start it**, after the draft PR exists:
```text
> /loop /pr-watch ABC-123
```
Each round it reads all comments (people and bots) and checks, prepares fixes **test-first as local commits**,
drafts a reply per comment, and stops for you:
```text
pr-watch · ABC-123 · PR #57 · round 3
  💬 1. @sam (LoginViewModel.swift:42): "Handle the expired token case"   → fix prepared
  ❌ 2. CI: unit tests failed                                               → fix prepared

Push 2 commits?  (yes / show diff / not yet)
Post replies?    (all / 1,2 / edit 1 / none)
```
Approvals are logged as `PR update approved`. It stops when the PR is merged or closed; `Esc` stops it sooner. If
the session ends, run the same command again: it continues from `tickets/<ID>/pr-watch.md` without repeating anything.

> [!WARNING]
> **Not `/ship` or `/steward`.** Claude Code's built-in PR watchers push, reply and resolve threads without asking
> in auto mode, which bypasses the gates. `dev-setup` can turn them off.

---

## 🗂️ Changing code months later

Start a **new ticket** as usual (`do-work ABC-310`). Before planning, the **history check** looks back:

| Source | Found with | Tells you |
|---|---|---|
| Earlier commits | `git log`, `git blame` (commits carry ticket IDs: `feat(ABC-123)…`) | Which tickets shaped this code |
| Their PRs | `gh` | Review discussion and why things changed |
| **Decision notes** | `docs/decisions/` | Lasting choices and the options that were rejected |
| **Tests** | the test files | Today's approved behaviour: the current spec |
| Old ticket folders | `tickets/<old ID>/`, if on this Mac | PRD, grill-me answers, design |

It summarises what it found and asks about each decision the change would touch: *"In ABC-123 offline shows a retry
banner. Keep or change?"* Tests that change on purpose are listed in the plan; everything else must keep passing.

### Decision notes

Ticket folders are gitignored, so their reasoning would disappear. When an approved design, plan or bug fix sets
something later work must respect (a module boundary, a new dependency, a shared contract, a "we don't do X here"),
`do-work` asks **"Save this as a decision note in the repo?"** On yes it writes a short note and commits it with the
ticket, so it's reviewed in the same PR:

```text
docs/decisions/0007-wrap-payment-sdk-in-service.md
  Context · Decision · Alternatives rejected (and why) · Consequences · Ticket ABC-123
```
If the decision implies a project rule, the `AGENTS.md` change is shown separately for your approval.

---

## 📏 Rules at a glance

**Git**
- Branch after B1 / F4, from an up-to-date base: `bug/<ID>` or `feature/<ID>`.
- Local checkpoint commits: `test(<ID>)`, `chore(<ID>): make X testable`, `feat(<ID>)` / `fix(<ID>)`,
  `refactor(<ID>)`, `docs(<ID>): changelog`. They stay on your Mac until a push gate.
- Never pushed without your yes; never to the base or a protected branch; never forced.
- Never merges, marks a PR ready, requests reviewers or changes Jira without asking.

**Ticket folder and decision log**
```text
tickets/ABC-123/            (or tickets/expired-plan-renew/ without a ticket)
├── notes.md      decision log: append-only, written only at gates
├── prd.md        Status: draft → approved
├── qa.md         grill-me decisions
├── design.md     bigger work only (F2): options, chosen design, text diagram
├── slices.md     too big / rewrite only
├── impl.md       plan + test list
├── pr-watch.md   pr-watch's working state
├── asides/ spikes/   side-session notes (never decisions)
└── ABC-124/      one folder per slice: impl.md, notes.md
```
- `notes.md` gets a line **only** when you approve a gate or request changes:
  ```text
  2026-11-30 · F4 changes requested · split AC2; test names unclear · impl.md draft
  2026-11-30 · F4 approved · plan + 6 tests · impl.md
  ```
- Lasting decisions go to `docs/decisions/` in the repo (committed, reviewed), not the ticket folder.
- `tickets/` lives in the project folder and is gitignored. Drag it into Xcode as a folder reference to read the
  docs next to the code. Never put secrets or customer personal data in it.

**Without Jira:** paste the description. It asks bug or feature, proposes a short name for the branch and folder,
and at wrap asks you for the changelog line. After each gate it says Jira isn't connected and gives you the update
to paste. With Jira connected, it asks before posting.

---

<a id="setup"></a>

## ⚙️ Setup

### Install

This repository is a Claude Code **plugin marketplace** with one plugin, `agent-workflow`, holding all ten skills.

```bash
claude plugin marketplace add <owner>/<repo>
claude plugin install agent-workflow@agent-workflow
```
On Claude Code 2.1.275 or later, one line inside a session also works:
```text
/plugin install agent-workflow --marketplace <owner>/<repo>
```
Plugin skills carry the plugin name as a prefix (`/agent-workflow:do-work`). The short `/do-work`, or just saying
"do-work ABC-123", also works unless another skill has the same name.

**Without the plugin:** copy the folders from `plugins/agent-workflow/skills/` into `~/.claude/skills/` (just you)
or `<repo>/.claude/skills/` (one project).

<details>
<summary><b>🤖 Using with GitHub Copilot</b></summary>

<br>

The skills are plain `SKILL.md` folders, the same open format GitHub Copilot uses, and Copilot reads the project's
`AGENTS.md` too. So the core workflow runs in Copilot as well. Claude Code-specific extras don't.

**Where Copilot supports skills:** the Copilot CLI, agent mode in VS Code, Copilot cloud agent and Visual Studio
([GitHub docs](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-skills)). For
**Copilot for Xcode**, check its current docs: it has agent mode and custom instructions, but skill support may
differ.

**Install for Copilot** (pick one):

| Scope | Copy the folders from `plugins/agent-workflow/skills/` into |
|---|---|
| Just you, every project | `~/.copilot/skills/` or `~/.agents/skills/` |
| One project, whole team | `.github/skills/`, `.claude/skills/` or `.agents/skills/` in the repo |

> [!TIP]
> Committing the skills to a repo's **`.claude/skills/`** makes them available to **both** Claude Code and Copilot
> from one copy.

**Per project:** keep `AGENTS.md` at the project root (written by `write-agents-md`). Copilot reads it for the
Workflow settings, gates and rules, like Claude Code does.

**What works in Copilot**

| Skill | In Copilot | Notes |
|---|---|---|
| `do-work`, `ticket-workflow`, `tdd`, `wrap`, `eod`, `write-agents-md` | ✅ | Plain instructions; same gates, tests-first and ticket folder |
| `self-review` | ✅ | Uses a fresh subagent where Copilot offers one; otherwise a strict re-read of the diff |
| `side-session` | ⚠️ | Opens Apple Terminal; start your Copilot CLI there instead of `claude` and paste the starter prompt |
| `pr-watch` | ⚠️ | No `/loop` in Copilot: run it once each time you want a check |
| `dev-setup` | ❌ | Claude Code settings (safety rules, status line, theme, sound). Its git and GitHub steps still help; do them by hand |

> [!WARNING]
> In Copilot, the gates rely on the agent following the skills. Claude Code's extra safety net (`dev-setup`'s deny
> rules for force pushes and base-branch pushes) doesn't apply there, so use **branch protection** on GitHub and
> Copilot's own approval settings for terminal commands.

</details>

<details>
<summary><b>🛠️ Machine setup with <code>dev-setup</code> (once per Mac)</b></summary>

<br>

Checks each step first, skips what's done, **asks before every change** and backs up any file it edits. Everything
is personal (`~/.claude/`, global git config); nothing goes into repos.

| Step | What it sets up | You do |
|---|---|---|
| 1. Basics | Checks Claude Code, git, `gh`, `jq`, Xcode; offers `brew install jq gh` | — |
| 2. Git identity | Name and email | Type them |
| 3. GitHub sign-in | SSH key (recommended) or `gh`; submodule fix for HTTPS | `! ssh-keygen …` or `! gh auth login`; add the key on github.com |
| 4. Safety rules | Deny force pushes and pushes to base branches; optionally turn off `/ship` and `/steward` | Approve |
| 5. Status line | `model · folder · branch ● · ticket + gate · context bar` (measured against the auto-compact window) | Approve |
| 6. Auto-compact window | **Asks** whether to change when the conversation is compacted (e.g. 300K tokens instead of near 1M). Skip = no change | Choose, or skip |
| 7. Theme | Ocean, Teal, Violet, Daylight or High Contrast (default Ocean); approvals in their own colour | Pick it in `/theme` |
| 8. Writing style | Simple, human, answer first, real examples; in `~/.claude/CLAUDE.md` | Edit if you like |
| 9. Sound | Plays when Claude finishes or needs your approval | Pick a sound |
| 10. Option key | Option+P, Option+Enter shortcuts (skipped if you type characters with Option) | Run `/terminal-setup` |
| 11. Xcode | `xcrun mcpbridge` tool server for every project | Turn on "Allow External Agents" in Xcode › Settings › Intelligence |
| 12. Skills | Checks the plugin is installed, or copies the skills | — |
| 13. Specialist skills *(optional)* | **Architecture skill** from the [Swift list's Architecture section](https://github.com/twostraws/swift-agent-skills#architecture-skills) (read at install time), **`/retro`** (+ `writing-for-agents`) from Matt Pocock's skills, then any other topics; each shown with its licence and instructions first | Approve each, or skip |
| 14. Report | ✅ / ⏭️ / ❌ per step, with fixes | — |

</details>

<details>
<summary><b>📐 Existing project</b></summary>

<br>

1. Start Claude Code from the project or component folder.
2. Run `/write-agents-md`: it surveys the code, writes **observed** rules directly and lists **proposed** rules for
   your approval. An existing `AGENTS.md` is kept and extended.
3. Merge it through a PR. Then use `do-work` for every bug and feature.

</details>

<details>
<summary><b>🌱 New project</b></summary>

<br>

1. **Skeleton (you):** repo with the base branch protected and PRs required; the project **with a unit test
   target**; `.gitignore` (including `tickets/`), a short README, a linter. Push it.
2. **Rules:** `/write-agents-md` interviews you and writes a lean `AGENTS.md`. Every rule is **intended**
   ("New features go in `App/Features/<Name>/`"); unknown commands are "TBD once set up". Merge via PR.
3. **First feature through `do-work`, on purpose:** slice 1 is the thinnest end-to-end path, and F4 sets the
   pattern everything else copies.
4. **Make the rules real:** after the first merge, point each rule at real code ("Features look like
   `App/Features/Onboarding/`") and fill in the TBD commands. `eod` proposes these as diffs.
5. **Grow it** as design tokens, code generation, shared contracts and the first release appear. Keep procedures
   and long reference in skills or `docs/`.

</details>

<details>
<summary><b>🧮 Project commands</b></summary>

<br>

The skills never hard-code build or test commands; they read them from the **Workflow settings** in each project's
`AGENTS.md`. Examples:

| Stack | Lint | Test all | Test one |
|---|---|---|---|
| iOS with fastlane | `bundle exec fastlane lint` | `bundle exec fastlane test` | `xcodebuild test -scheme App -only-testing:AppTests/LoginTests/test_x` |
| iOS with xcodebuild | `swiftlint` | `xcodebuild test -scheme App -destination 'platform=iOS Simulator,name=iPhone 16'` | add `-only-testing:<Target>/<Class>/<test>` |
| Android | `./gradlew lint` | `./gradlew testDebugUnitTest` | `./gradlew testDebugUnitTest --tests "*LoginTest.test_x"` |
| Web (npm) | `npm run lint` | `npm test` | `npx vitest run src/login.test.ts -t "test x"` |
| Python | `ruff check .` | `pytest` | `pytest tests/test_login.py::test_x` |

**"Test one" matters most:** test-first work runs it many times, so it should take seconds.

</details>

<details>
<summary><b>🪟 Side sessions</b></summary>

<br>

Say "open a new terminal" (or "side question", "spike this"). It asks what the window is for and a one-line topic:

| Choice | Document | Window opens in |
|---|---|---|
| 🔍 Research (spike) | `tickets/<ID>/spikes/<date>-<topic>.md` (or `tickets/research/`) | Same folder |
| 🎫 New ticket | `tickets/<ID>/intake.md` | A **new git worktree** next to the repo, on its own branch (asks first) |
| 💬 Same ticket (aside) | `tickets/<ID>/asides/<date>-<topic>.md` | Same folder |

Apple Terminal opens **without starting Claude**. A starter prompt is on your clipboard: type `claude`, paste with
⌘V. Asides and spikes never touch `notes.md`; if one changes the plan, `do-work` raises it at the next gate.

</details>

<details>
<summary><b>🧩 Specialist skills (optional)</b></summary>

<br>

Language and framework skills (for Swift, see the curated list at
[twostraws/swift-agent-skills](https://github.com/twostraws/swift-agent-skills)) work alongside these, never instead
of them and never as a requirement:

- **Installed:** used for the *how* at the matching step: design, test style, coding, design-to-code, checks, extra
  review lenses. The workflow still decides the *when*.
- **Not installed:** everything still runs, with no warnings or prompts.
- **Conflicts:** your project's `AGENTS.md` wins. A newer pattern a skill suggests becomes a proposal at the next
  gate, never a silent switch.
- **One per topic,** and read each before installing. `dev-setup` step 13 shows each one's licence and instructions
  and installs only what you approve.

</details>

---

<a id="faq"></a>

## ❓ FAQ

<details>
<summary><b>Where is system design?</b></summary>

<br>

It's the **F2 Design** step inside `ticket-workflow`, run by `do-work` only for bigger work (or when you ask). It
writes `tickets/<ID>/design.md` from `ticket-workflow/templates/design.md`.

</details>

<details>
<summary><b>Is there a SwiftUI skill?</b></summary>

<br>

Not bundled; the workflow is stack-agnostic. Install one as a **specialist skill** through `dev-setup` step 13, and
`tdd`, `self-review` and the design step will use it.

</details>

<details>
<summary><b>What if my session closes or crashes?</b></summary>

<br>

Nothing is lost: drafts, the decision log and local commits stay on your Mac. Run `do-work <ID>` (or
`/loop /pr-watch <ID>`) in a new session; it reads the ticket folder and git and asks you to confirm before going on.

</details>

<details>
<summary><b>Can I skip a gate?</b></summary>

<br>

Gates scale with the work instead: a trivial fix goes straight to a failing test, a small feature skips design and
slicing. The gates that remain always wait for you, and you can say "no" or "change X" at any of them.

</details>

<details>
<summary><b>Does it work without Jira?</b></summary>

<br>

Yes. Paste the description; branches and folders get a short name instead of a ticket key, and you give the
changelog line at wrap. Gate updates are shown for you to paste wherever you track work.

</details>

<details>
<summary><b>How do I change code that was built months ago?</b></summary>

<br>

Start a new ticket with `do-work`. The history check finds the earlier tickets, PRs, decision notes and tests first,
and asks which past decisions still hold. See **Changing code months later** above.

</details>

<details>
<summary><b>What does /retro do, and do I need it?</b></summary>

<br>

It's optional. At the end of a session it reviews what happened and suggests improvements: missing automated
checks, unclear rules, expensive tool use, `AGENTS.md` lines that don't help. Suggestions for this workflow's skills
go to the `agent-workflow` repository as an issue or PR. `dev-setup` step 13 installs it; type `/retro` to run it.

</details>

<details>
<summary><b>What is auto-compact, and what window should I use?</b></summary>

<br>

When a session gets long, Claude Code **compacts** it: the conversation is replaced by a summary (your requests,
decisions, files changed, pending work) and long tool outputs are dropped. `CLAUDE.md`, memory and the skills you
used are reloaded.

**A window worth considering: 300K tokens.** `dev-setup` step 6 asks you, and changes nothing unless you pick a
size (or set it yourself with `/autocompact 300k`). By default, 1M-token models compact
very late, so sessions get slow, expensive and cluttered with old detail. Compacting earlier is safe here because
the workflow keeps decisions in files (`notes.md`, `impl.md`, `pr-watch.md`) and work in git commits. After a
compaction, `do-work` and `pr-watch` re-check those files before doing anything.

Even better: a **fresh session per ticket** (or `/clear` between tickets). `do-work <ID>` picks up from the ticket
folder.

</details>

<details>
<summary><b>Does it work with GitHub Copilot?</b></summary>

<br>

Mostly. Copilot reads the same `SKILL.md` format and `AGENTS.md`, so `do-work` and its helpers run there. `pr-watch`
runs one check at a time (no `/loop`), and `dev-setup` is Claude Code only. See **Using with GitHub Copilot** under
Setup.

</details>

<details>
<summary><b>Will it push or open PRs by itself?</b></summary>

<br>

No. Every push, PR, reviewer reply and Jira change waits for your yes. With `dev-setup`'s safety rules, Claude Code
also asks at every `git push` and refuses force pushes and pushes to base branches.

</details>

---

## 🔄 Updating this plugin

1. Change the skills under `plugins/agent-workflow/skills/`.
2. Bump `version` in `plugins/agent-workflow/.claude-plugin/plugin.json`.
3. Check with `claude plugin validate .` from the repository root, then push.

---

<a id="credits"></a>

## 📚 Sources and credits

These skills were written for this repository. They build on other people's work, listed here so you can read the
originals.

### Skills used or offered (optional, installed separately)

| Skill | Author | Licence | Used for |
|---|---|---|---|
| [`retro`](https://github.com/mattpocock/skills/tree/main/skills/engineering/retro) and [`writing-for-agents`](https://github.com/mattpocock/skills/tree/main/skills/productivity/writing-for-agents) | Matt Pocock, [mattpocock/skills](https://github.com/mattpocock/skills) | MIT | The optional end-of-session retro |
| [Swift Architecture Skill](https://github.com/efremidze/swift-architecture-skill) | Lasha Efremidze | MIT | Optional architecture guidance in design and review |
| [Swift Agent Skills](https://github.com/twostraws/swift-agent-skills) (curated list) | Paul Hudson | MIT (the list; each linked skill has its own licence) | Where `dev-setup` finds Swift specialist skills |

Being listed here or on those lists isn't an endorsement: read a skill before installing it. `dev-setup` shows each
one's licence and instructions first.

### Ideas and practices

| Idea | Where it comes from |
|---|---|
| "Grill me": the agent questions you until the plan is clear | Matt Pocock's [`grill-me`](https://github.com/mattpocock/skills) skill |
| Test-driven development (red, green, refactor) | Kent Beck, *Test-Driven Development: By Example* (2002) |
| Given / When / Then tests | Dan North, [Introducing BDD](https://dannorth.net/introducing-bdd/) (2006) |
| Characterization tests before a rewrite | Michael Feathers, *Working Effectively with Legacy Code* (2004) |
| Walking skeleton as the first slice | Alistair Cockburn, *Crystal Clear* (2004) |
| Decision notes (architecture decision records) | Michael Nygard, [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions) (2011) |
| Commit prefixes `test(…)`, `feat(…)`, `fix(…)` | [Conventional Commits](https://www.conventionalcommits.org/) |
| One rules file for every agent | [AGENTS.md](https://agents.md/) |

### Documentation

- Claude Code: [skills](https://code.claude.com/docs/en/skills), [plugin marketplaces](https://code.claude.com/docs/en/plugin-marketplaces),
  [status line](https://code.claude.com/docs/en/statusline), [themes and terminal setup](https://code.claude.com/docs/en/terminal-config),
  [`/loop` and scheduled prompts](https://code.claude.com/docs/en/scheduled-tasks), [`/ship` and `/steward`](https://code.claude.com/docs/en/ship-command),
  [auto-compact](https://code.claude.com/docs/en/model-config), [context window](https://code.claude.com/docs/en/context-window)
- Apple: [Giving external agents access to Xcode](https://developer.apple.com/documentation/xcode/giving-external-agents-access-to-xcode)
- GitHub Copilot: [Adding agent skills](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-skills),
  [custom instructions support](https://docs.github.com/en/copilot/reference/custom-instructions-support)

<div align="center">
<sub>Built for Claude Code · Commands come from each project's <code>AGENTS.md</code> · Nothing leaves your Mac without a yes</sub>
</div>
