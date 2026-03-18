# Lifecycle States — Full Reference

## State Machine Diagrams

### Service Brain

```
          ┌─────────────────────────────┐
          │          active             │
          │  (operating normally)       │
          └──────┬─────────────┬────────┘
                 │             │
          suspend │             │ reactivate
                 ▼             ▲
          ┌─────────────────────────────┐
          │          dormant            │
          │  (paused / maintenance)     │
          └──────┬──────────────────────┘
                 │
          retire │
                 ▼
          ┌─────────────────────────────┐
          │          retired            │
          │  (decommissioning)          │
          └─────────────────────────────┘
```

### Task Brain

```
          ┌─────────────────────────────┐
          │          active             │
          │  (working on goal)          │
          └──────┬─────────────┬────────┘
                 │             │
          pause  │             │ resume
                 ▼             ▲
          ┌─────────────────────────────┐
          │          dormant            │
          │  (temporarily paused)       │
          └──────┬──────────────────────┘
                 │
          goal   │
        complete │
                 ▼
          ┌─────────────────────────────┐
          │         apoptosis           │
          │  (ready for merge/delete)   │
          └─────────────────────────────┘
```

## Transition Authorization Matrix

| Transition | Service brain | Task brain |
|------------|---------------|------------|
| active → dormant | Human or parent | Human or parent |
| dormant → active | Human or parent | Human or parent |
| dormant → retired | Human only | ❌ Forbidden |
| active → apoptosis | ❌ Forbidden | Brain itself (goal complete) |
| dormant → apoptosis | ❌ Forbidden | Brain itself |
| development → production | Human only | Parent only |
| production → development | Human only | Parent only |

## What Happens at Each State

| State | Development behavior | Production behavior |
|-------|---------------------|---------------------|
| `active` | Building, dispatching sub-agents, consuming LLM | Wakes on stimulus; responds; returns to homeostasis |
| `dormant` | Paused; no outbound ops | Paused; won't wake on stimulus |
| `retired` | N/A (service only) | Service shutting down; final cleanup |
| `apoptosis` | N/A (task only) | Task done; waiting for parent to merge |

## Reading Lifecycle from RNA.json

```bash
brain_type=$(jq -r '.type' .bum/DNA.json)
lifecycle=$(jq -r '.lifecycle' .bum/RNA.json)
mode=$(jq -r '.mode' .bum/RNA.json)

echo "Brain type: $brain_type"
echo "Lifecycle: $lifecycle"
echo "Mode: $mode"
```
