---
name: tdd
description: Implement an approved plan or bug fix test-first, by writing simple readable tests from the approved test list, validating they fail for the right reason, then writing code until they pass, with baseline and regression checks and local checkpoint commits. Used by do-work; also use when the user says "implement", "tdd", "write the failing test", or asks to fix a bug or rewrite a module test-first.
---

# Test-driven implementation

Flow: **tests (from the approved list) → validate red → code → validate green → refactor → checks.**
This skill commits locally at checkpoints. It **never pushes, never writes `notes.md`** and never changes an
approved plan; `do-work` handles gates.

## Settings

From **Workflow settings** in the nearest `AGENTS.md`: fast single-test command, full test command, lint, base
branch. No fast test command → ask; if none exists, say TDD will be slow and propose adding one.

## Before starting

- Feature: `impl.md` must be `Status: approved` (gate F4). Bug: expected behaviour approved (gate B1).
  Otherwise stop and hand back to `do-work`.
- On the ticket's branch (created by `do-work`). Implement only what the approved plan or bug covers.

## Specialist skills

If a testing, UI-framework, concurrency or persistence skill is installed, use it for syntax and idioms. The
project's existing tests and `AGENTS.md` come first; the approved test list is never changed to fit a skill.
Not installed → carry on without it.

## Writing simple tests

Tests should read like the approved test list:
- **The name is the behaviour:** `test_expiredPlan_showsRenewButton`.
- **Given / When / Then** blocks with a blank line or comment between them.
- **One behaviour per test;** no `if`, loops or shared mutable state in tests.
- **Test what a user or caller observes** through the public boundary (ViewModel, service), not private details.
- **Fixtures for data** (`.fixture(expiry: .yesterday)`), so setup is one or two lines.
- **Around 15 lines.** Longer usually means the code under test does too much; mention it.
- Use the project's existing mocks and fixtures; add new ones in the same style.

## Feature flow

1. **Baseline:** run the related tests (and lint) before changing anything. Record failures that already exist;
   don't fix or blame them.
2. **Make testable** (only if the plan has this step): the smallest mechanical change, no behaviour change. Run
   the baseline again. Commit: `chore(<ID>): make <X> testable`.
3. **Write the tests** from the approved list, plus empty placeholder types or methods (protocols, stubs) so they
   compile.
4. **Validate red:** run them. Every new test must **compile and fail for the expected reason** (an assertion
   about the missing behaviour), not a compile error, crash in setup or typo. Show a one-line reason per test.
   Fix any test that fails for the wrong reason. Commit: `test(<ID>): failing tests for <ACs>`.
5. **Code:** write the least code that makes the tests pass, one test at a time where practical.
6. **Validate green:** the new tests and the related suite pass; baseline failures unchanged.
   Commit: `feat(<ID>): <what>`.
7. **Refactor** with tests green (names, duplication, structure). Commit: `refactor(<ID>): <what>` if anything changed.
8. **Checks:** full relevant suite, lint, app build (through the Xcode tools if available). Note anything not
   unit-testable from the plan and how it was checked (preview, simulator, device).

## Bug flow

1. **Baseline** as above.
2. **Reproduce in a test:** write the test that shows the bug. **Validate red:** it fails *because of the bug*.
   Commit: `test(<ID>): reproduce <bug>`.
   If no test can reproduce it (UI timing, third-party SDK), say why, propose a seam one layer lower, or write the
   manual reproduction steps; never claim a fix without some reproduction.
3. **Fix** with the smallest change. **Validate green** plus the related suite. Commit: `fix(<ID>): <what>`.
4. **Checks:** suite, lint, app build; the original reproduction steps on a device if the bug is in the UI.
5. Record the root cause in one line for the review packet.

## Rewrites onto new APIs

1. **Characterization tests first:** pin today's behaviour through the public interface, odd cases included, and
   get them **green on the old code**. Commit.
2. Swap the implementation behind the same interface; the same tests pass unchanged. Commit.
3. Intended behaviour changes (listed in the approved plan): change their tests one at a time, red then green.
4. Delete the old code only after parity, in the slice the plan names.

## Rules

- No production logic without a failing test first, except what the approved plan names as not unit-testable.
- Never weaken, skip or delete a test to get green. If a test is wrong, say why and ask.
- Changes requested in review are handled the same way: a failing test (or an updated one, with the reason)
  first, then the fix, then a local commit.
- Scope grows beyond the plan → stop and tell `do-work` / the user.
- Can't build or run tests here (e.g. a macOS-only toolchain in a Linux container) → still write tests first,
  say plainly that nothing ran, list the exact commands, and mark the checks "not run". Never report unverified
  work as verified.
- Commits: never the ticket folder, secrets or unrelated files; never amend or rewrite pushed commits.
