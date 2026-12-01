# <ID> · Implementation plan

Status: draft
Parent: <parent ID, if this is a slice>
Acceptance criteria in scope: <AC1, AC2>

## Closest existing example
<real path of the feature or module this should look like>

## Architecture decision
Design: <link to design.md if F2 ran, else "not needed">
- **Choice:** fit the current layout | move to the target architecture
- **Why:** <reason; for a move, which agreed criterion applies>
- **Cost and coexistence:** <what changes, how old and new live side by side>

## Make testable (if needed)
<smallest mechanical change so tests can inject dependencies, or "not needed">

## Files
| File | New / change | Why |
|------|--------------|-----|
| <path> | change | <reason> |

## Test list (plain English, approved at F4)
AC1 · <name>
- Given <state>, when <action>, then <result> — `test_<behaviour>`
- …

AC2 · <name>
- …

Characterization (rewrites only, written first)
- Today, <current behaviour> — `test_current_<behaviour>`

Not unit-testable, and how it's checked instead
- <layout of screen X → preview / simulator / device check>

## Steps
1. <step>
2. <step>

## Risks
- <risk> → <mitigation>

## Feature flag
<name and default, or "none">

## Out of scope
- <deferred item>
