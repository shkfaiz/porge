---
name: self-review
description: Prepare a review packet for the user before a branch is pushed, checking the local diff against the AGENTS.md review checklist and the approved plan, running lint and tests, and getting an independent review from a fresh subagent. Used by do-work before the push-for-review gate; also use when the user says "self-review", "check my changes" or "am I ready to push".
---

# Self-review

Finds problems in the branch before anyone else sees it, and produces a short **review packet** for the user.
It never pushes, never writes `notes.md` and never posts reviews.

## Steps

1. **Gather:** `git log <base>..HEAD`, `git diff <base>...HEAD`, uncommitted changes (`git status`), the
   **Review checklist** and hard rules in the nearest `AGENTS.md`, and the ticket folder (approved `impl.md` or
   bug expected behaviour, `slices.md`).
2. **Check, with evidence** (file:line or command output):
   - every item in the AGENTS.md review checklist;
   - the approved architecture decision was followed; no module half-converted;
   - every line of the approved test list has a test, and the test was seen failing first (a `test(…)` commit
     before the `feat`/`fix` commit);
   - tests are simple: named as behaviours, Given/When/Then, one behaviour each;
   - sliced work: this branch is one slice, flag in place if the feature is incomplete;
   - rewrites: characterization tests pass unchanged, or each change is in the approved plan;
   - no secrets, credentials, personal data, debug prints, commented-out code, unrelated changes, hand-edited
     generated files; the ticket folder is not committed.
   - **Extra lenses, if installed:** run the checks of any installed specialist skill that matches the diff (UI
     framework, concurrency, accessibility, performance, security, code audit). Report their findings as
     suggestions; the project's `AGENTS.md` wins on conflicts. None installed → skip silently.
3. **Run** lint and the relevant tests. Can't run here → say so and list the commands.
4. **Independent review:** if you can start a subagent, give it only the diff, the approved plan and the AGENTS.md
   checklist (not this conversation) and ask for problems ranked by severity. Otherwise re-read the diff as a
   strict outside reviewer would.
5. **Fix** what's clearly wrong and inside the approved scope (test-first via `tdd`, local commit). Anything else → list it.
6. **Write the packet in chat:**

```
Review packet · <ID> · <branch> (<n> commits, <files> files, +<add>/-<del>)

Commits
- test(<ID>): …   - feat(<ID>): …   - refactor(<ID>): …

Files
| File | Why |
|------|-----|

Tests (approved list)
- [x] <plain-English line> — test_name — passing
- [ ] <line> — not unit-testable → checked by <how>

Checks: lint pass | baseline failures unchanged (<n>) | suite pass | app build pass   (or "not run: <why>")
Independent review: <top findings, or "no issues found">
Risks / for your attention: <items>

Ready to push for review: yes | no (<blocking items>)
```

7. Return to `do-work`, which asks the user for the push-for-review gate.
