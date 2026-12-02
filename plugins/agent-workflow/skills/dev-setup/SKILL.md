---
name: dev-setup
description: Set up a Mac for Claude Code work, step by step, asking before every change. Covers git and GitHub sign-in, Claude Code safety rules, a status line with branch, ticket gate and context usage, a colour theme, writing style, the Xcode connection, the workflow skills, a sound when Claude needs you, and the Option key. Use when the user says "dev-setup", "set up my machine", "set up Claude Code", or "fix my setup".
---

# Developer setup

Sets up one person's Mac. **Personal only:** everything goes in the user's home folder (`~/.claude/`, global git
config); nothing is written into repositories.

## Ground rules

- **Check first, then ask.** For each step, check what's already set up. Done → show ✅ and move on. Missing →
  explain in one or two plain sentences what the step does, show the exact change, and ask. Skipped → note it.
- **Back up before editing** any existing file: copy it to `<file>.bak-<YYYYMMDD-HHMMSS>` first.
- **Merge, don't overwrite** JSON settings: read the file, change only the keys for this step with `jq`, write it
  back, and check it still parses (`jq . file`).
- **Never read, print or store secrets** (tokens, private keys). Only check whether sign-in works.
- **Steps that need the user:** sign-ins in a browser, typing a passphrase, Xcode settings, and Claude Code's own
  slash commands (`/theme`, `/terminal-setup`) can't be done by you. Give the exact command or click path and
  wait. For shell commands that need the user's input, they can type them in the prompt starting with `!`
  (e.g. `! gh auth login`).
- Run on macOS only. Elsewhere, say so and offer the Claude Code steps (4–9) only.
- Re-running the skill is safe: every step checks first.

Assets are in `assets/` next to this file (`${CLAUDE_SKILL_DIR}/assets/`).

## Steps

### 1. Check the basics
Show versions or "missing" for: macOS, `claude --version`, `git`, `gh`, `jq`, `xcodebuild -version`, and
whether Homebrew is installed. `jq` is needed for the status line; offer `brew install jq gh` if missing.

### 2. Git identity
Check `git config --global user.name` and `user.email`. Missing → ask for them and set them.

### 3. GitHub sign-in
- Check: `ssh -T git@github.com` (success prints "successfully authenticated" and exits 1) and `gh auth status`.
- If neither works, offer:
  - **SSH (recommended):** the user runs `! ssh-keygen -t ed25519 -C "<email>"` (they choose the passphrase),
    then you run `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`, copy the **public** key with
    `pbcopy < ~/.ssh/id_ed25519.pub`, and open `https://github.com/settings/keys` with `open`. The user adds it
    and, if the org uses SSO, authorizes it.
  - **GitHub CLI:** the user runs `! gh auth login`, then you run `gh auth setup-git`.
- `gh` is needed for draft PRs either way; if it's installed but signed out, ask the user to run `! gh auth login`.
- **Submodules:** if the user chose HTTPS only, offer
  `git config --global url."https://github.com/".insteadOf git@github.com:` so `git@github.com:` submodules work.

### 4. Claude Code safety rules
In `~/.claude/settings.json`, merge these into `permissions.deny` (keep existing entries; add only missing ones):
```json
["Bash(git push --force:*)", "Bash(git push -f:*)",
 "Bash(git push origin main:*)", "Bash(git push origin master:*)", "Bash(git push origin develop:*)"]
```
Ask which base branch names the user works with and add those too. Don't add `git push` to `allow`: Claude Code
then also asks at every push, a second safety net behind the do-work gates.

Optional: ask "Turn off Claude Code's built-in `/ship` and `/steward`? They push and reply on PRs without asking,
which bypasses the workflow's gates; `pr-watch` does the same job with approvals." On yes, merge into
`~/.claude/settings.json`:
```json
{"skillOverrides": {"ship-local": "off", "steward": "off"}}
```
(`ship-local` is the skill behind `/ship`.) They can be turned back on by removing those keys.

### 5. Status line
Shows: **model · folder · branch (● = uncommitted changes) · ticket + last gate · context bar** (green under 50%,
amber to 79%, red from 80%). The bar measures against the auto-compact window (step 6) when one is set. Example: `Opus · my-app · feature/ABC-123 ● · ABC-123 F4 approved · ▓▓▓░░░░░░░ 31%`.
1. Check for an existing `statusLine` in `~/.claude/settings.json`. If one exists, show it and ask before replacing.
2. Copy `assets/statusline.sh` to `~/.claude/statusline.sh` and `chmod +x` it.
3. Merge `{"statusLine": {"type": "command", "command": "~/.claude/statusline.sh", "refreshInterval": 5}}`.
   The 5-second refresh keeps the branch and gate current while background work runs.
4. Test it: pipe a sample JSON into the script and show the output.
The ticket part reads `tickets/<ID>/notes.md` when the branch is `bug/<ID>` or `feature/<ID>`.

### 6. Auto-compact window
When the conversation gets long, Claude Code **compacts** it: it replaces the conversation with a summary and
carries on. By default that happens near the model's limit, which on 1M-token models is very late.
1. Check `~/.claude/settings.json` for an existing `autoCompactWindow` and show it (or "Claude Code's default").
2. Explain in two sentences, then **ask**: "Change when Claude Code compacts? Options: keep the current setting,
   200K, 300K or 500K tokens. A smaller window keeps sessions faster, cheaper and more focused; this workflow keeps
   its decisions in files, so compacting earlier loses nothing important."
   **Nothing is pre-selected.** Skipped or "keep" → change nothing and move on.
3. Only after the user picks a size: merge `{"autoCompactWindow": <tokens>}` into `~/.claude/settings.json`
   (backup first). Mention `/autocompact` changes it later and `/autocompact auto` returns to Claude Code's default.
4. The status line (step 5) measures its bar against a window when one is set, shown as e.g. `80% of 300K`, so
   red means compaction is close. With none set, it measures against the model's full window.
5. Suggest a **fresh session per ticket** (or `/clear` between tickets): `do-work <ID>` rebuilds everything from the
   ticket folder.

### 7. Colour theme
1. Ask the user to pick a palette (show the table). **Skipped → Ocean.** Questions and approval prompts use
   their own colour so gates stand out.

| Palette | File | Accent | Questions / approvals | Base |
|---|---|---|---|---|
| Ocean (default) | `ocean.json` | blue `#6B8CFF` | amber `#F5A524` | dark |
| Teal | `teal.json` | `#2DD4BF` | amber `#F5A524` | dark |
| Violet | `violet.json` | `#A78BFA` | yellow `#FACC15` | dark |
| Daylight | `daylight.json` | deep blue `#1D4ED8` | deep orange `#C2410C` | light |
| High Contrast | `high-contrast.json` | white | bright yellow `#FFE600` | dark |

   To match a brand, the user can give a hex colour: copy the closest palette under a new name and set `claude`
   and `promptBorder` to it (on a dark base, lighten very dark colours so text stays readable).

2. Copy the chosen file (or all five, if the user wants to try them) from `assets/themes/` to `~/.claude/themes/`.
3. Tell the user to run **`/theme`** and select it. Claude Code reloads theme files live; if `~/.claude/themes/`
   didn't exist when Claude Code started, they need to restart it once.
4. Mention they can fine-tune colours live in `/theme` (Ctrl+E on a custom theme).
Claude Code doesn't change Terminal's own colours; that's in Terminal > Settings > Profiles.

### 8. Writing style
Append `assets/writing-style.md` to `~/.claude/CLAUDE.md` (create it if missing). It applies in every project.
If the `dev-setup:writing-style` markers already exist, replace the text between them instead of adding a copy.
Show the text and ask before writing; let the user edit it first.

### 9. Sound when Claude needs you
Ask: "Play a sound when Claude finishes or waits for your approval?" Offer Glass (default), Ping, Hero, Submarine,
Funk; play a sample with `afplay /System/Library/Sounds/<Name>.aiff`. Then merge into `~/.claude/settings.json`:
```json
{"hooks": {"Notification": [{"hooks": [{"type": "command", "command": "afplay /System/Library/Sounds/Glass.aiff"}]}]}}
```
If a `Notification` hook already exists, show it and ask whether to add alongside or replace.

### 10. Option key
Ask: "Do you type any characters with Option in Terminal, like # or €?"
- **No** → tell the user to run **`/terminal-setup`** in Apple Terminal (not inside tmux). It turns on "Use Option as
  Meta Key", so shortcuts like Option+P (switch model) and Option+Enter (new line) work. It also turns off
  Terminal's bell, which is fine: the sound in step 9 uses a system sound, not the bell.
- **Yes** → skip, and explain they can use Ctrl+J for a new line instead.

### 11. Xcode connection
- Check `claude mcp list` for an `xcode` server.
- Missing → run `claude mcp add --scope user --transport stdio xcode -- xcrun mcpbridge` (available in every
  project), then `claude mcp list`.
- The user must turn it on in Xcode: **Xcode > Settings > Intelligence**, under Model Context Protocol set
  "Allow External Agents to Use Xcode Tools" to Always or While Xcode is Open. Also: turn on Claude under
  Intelligence if they want it inside Xcode. Remind them to open the project in Xcode before prompting Claude Code.

### 12. Workflow skills
Recommend installing the `agent-workflow` plugin (see the README). Otherwise ask where the unzipped `agent-workflow`
folder is and copy each folder from `plugins/agent-workflow/skills/` (`do-work`, `ticket-workflow`,
`tdd`, `self-review`, `wrap`, `eod`, `write-agents-md`, `side-session`, `pr-watch`, `dev-setup`) into
`~/.claude/skills/`. If the user installed the `agent-workflow` plugin instead, check it's listed in `/plugin`
and skip copying.
An existing folder with the same name → show what differs and ask before replacing (back it up first).

### 13. Specialist skills (optional)
Optional add-ons; the workflow runs fine without them. Skipped → move on.

**13a. Architecture skill (Swift / iOS projects).** Ask: "Install an architecture skill from the curated Swift list?
It helps the design step and code review pick and apply patterns (MVVM, Coordinator, TCA and others)." On yes:
1. **Read the list now** (it changes over time): clone `https://github.com/twostraws/swift-agent-skills` with
   `--depth 1` into a temporary folder and read the **"Architecture Skills"** section of its `README.md`. Show each
   entry: name, author, repository link. (At the time of writing it has one: *Swift Architecture Skill* by Lasha
   Efremidze, `efremidze/swift-architecture-skill`.) More than one → ask which; suggest **one**.
2. **Already installed?** Look for a folder with that skill's name in `~/.claude/skills/` and for it in
   `claude plugin list`. Found → show the version and offer to update instead.
3. **Review before installing:** clone the chosen repository into a temporary folder and show:
   - the **licence** (the list only accepts permissive licences such as MIT, Apache 2, BSD, ISC, Unlicense; anything
     else → flag it and ask);
   - the author and last update (`git log -1 --format=%ad`);
   - a short summary of what its `SKILL.md` tells the agent to do;
   - anything unexpected (downloading, installing or running things, instructions unrelated to architecture).
4. **Ask how to install** and wait for a yes:
   - **Copy the folder (default):** find the folder that contains `SKILL.md` (for this skill:
     `swift-architecture-skill/swift-architecture-skill/`, with its `references/`; not the repo's test tooling) and
     copy it into `~/.claude/skills/`. Back up an existing copy first.
   - **Plugin** (only if the repo has `.claude-plugin/marketplace.json`): give the two commands for the user to
     run, e.g. `/plugin marketplace add efremidze/swift-architecture-skill` and
     `/plugin install swift-architecture-skill@swift-architecture-skill`.
5. **Verify:** `ls ~/.claude/skills/<name>/SKILL.md` (or `claude plugin list`). Tell the user it's picked up in
   the next session, that `do-work`'s design step and `self-review` use it automatically, and how to update it later
   (`git pull` in the clone and copy again, or update through `/plugin`).

**13b. Other topics.** Ask: "Any other topics? (e.g. UI framework, concurrency, testing, accessibility, security,
simulator)". For each, use the matching section of the same list (or a source the user names), suggest **one skill
per topic**, and follow steps 2–5 above.

**13c. Retro skill (recommended).** Ask: "Install Matt Pocock's `/retro`? At the end of a session it suggests
improvements to your setup and to these skills. You type `/retro` to run it; nothing runs on its own." On yes:
1. Clone `https://github.com/mattpocock/skills` with `--depth 1` into a temporary folder.
2. Review as in step 3 above: licence (MIT at the time of writing), last update, and a summary of
   `skills/engineering/retro/SKILL.md`. It needs his `writing-for-agents` skill
   (`skills/productivity/writing-for-agents/`), so review that too.
3. Copy **only these two folders** into `~/.claude/skills/`: `retro` and `writing-for-agents`. Don't install his whole
   plugin by default: it includes skills with the same names as this workflow's (for example `tdd`), which would
   compete. If the user wants his full set anyway, give them the plugin commands from his README and point out the
   overlap.
4. Verify both `SKILL.md` files are in place. Updating later: `git pull` in the clone and copy the two folders again.

Rules for all three:
- Install **only after the user approves that specific skill**.
- Never overwrite one of this workflow's skills; on a name clash, ask for a different folder name.
- Tell the user they're optional: removing one later breaks nothing.

### 14. Report
A table with one line per step: ✅ done · ⏭️ skipped · ❌ needs the user (with the exact command or click path).
End with: restart Claude Code if the theme folder or skills were new, then run `/theme` to pick the theme.
