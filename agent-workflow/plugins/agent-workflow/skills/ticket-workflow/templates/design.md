# <ID> · System design

Status: draft
Why a design: <which trigger: new module / new API or SDK / data model change / shared contract / rewrite / security / performance>

## Context and constraints
- Today: <what exists, with real paths>
- Must not change: <contracts, data, behaviour>

## Options
| Option | Pros | Cons | Rough cost |
|---|---|---|---|
| A. <fit the current layout> | | | |
| B. <alternative> | | | |
| C. <alternative> | | | |

## Chosen design
<Option and why, tied to the constraints.>

## Diagram
```
[Component] → [Component] → (External system)
                  ↓
             [Component]
```

## Data model, contracts and APIs
- <types, fields, endpoints, events; what other apps or the backend rely on>

## Errors
- <failure → what the user sees, what is logged, retry or not>

## Concurrency and threading
- <what runs where; main-thread rules; cancellation>

## Testing strategy
- <what is unit-tested at which boundary; what needs integration or manual checks>

## Migration and rollout
- <data migration, feature flag, backwards compatibility, rollback>

## Risks
- <risk> → <mitigation>
