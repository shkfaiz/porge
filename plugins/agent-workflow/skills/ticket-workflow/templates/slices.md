# <ID> · Slices

Status: draft
Parent: <ID> <exact ticket title>
Feature flag: <flag name, or "none" if every slice is user-ready>

## Why it's split
- <which "too big" thresholds apply, with numbers: 7 acceptance criteria, 3 screens>

## Slices (in order)

| # | Slice | ID / branch | Acceptance criteria | Ships |
|---|-------|-------------|---------------------|-------|
| 1 | Walking skeleton: <happy path, end to end> | <ID> | AC1 | behind flag |
| 2 | <next behaviour> | <ID> | AC2, AC3 | behind flag |
| 3 | <error / empty / offline states> | <ID> | AC4 | behind flag |
| 4 | <last behaviour>; remove flag | <ID> | AC5 | to users |

Progress per slice is in that slice's notes.md (gate approvals), not here.

## Slice details

### 1 · Walking skeleton
- **User can:** <one sentence a tester can check>
- **Layers touched:** <UI / logic / data / API>
- **Out of scope:** <deferred to slice N>
- **Depends on:** none

### 2 · <name>
- **User can:**
- **Layers touched:**
- **Out of scope:**
- **Depends on:** slice 1

## Coverage check
Every acceptance criterion in prd.md appears in exactly one slice:
AC1 → 1 · AC2 → 2 · AC3 → 2 · AC4 → 3 · AC5 → 4

## Rewrite only: parity
- Characterization tests: <file>
- Old code removed in slice: <n>
