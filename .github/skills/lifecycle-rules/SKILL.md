---
name: lifecycle-rules
description: "Use when: validating lifecycle state transitions; checking mode transition authorization; understanding which agent owns which files/paths; enforcing domain boundaries. Reference this skill instead of re-explaining lifecycle tables."
---

# lifecycle-rules

Centralized rules for brain lifecycle states, mode transitions, and domain ownership (which agent is authorized to write which parts of the filesystem). Load this skill when you need to validate a lifecycle operation or enforce domain boundaries.

## When to Use

- Validating a lifecycle transition (e.g., can this brain enter `apoptosis`?)
- Checking who is authorized to trigger a mode transition
- Enforcing domain boundaries (which agent writes `.bum/` vs `.github/` vs application code)
- Implementing guard conditions that depend on brain type

## How to Use This Skill

1. **Need to validate a lifecycle state or transition?** → See [Lifecycle State Machine](#lifecycle-state-machine)
2. **Need to check mode transition authorization?** → See [Mode Transition Rules](#mode-transition-rules)
3. **Need to know what this agent is/isn't allowed to write?** → See [Domain Boundaries](#domain-boundaries) or [references/domain-boundaries.md](./references/domain-boundaries.md)
4. **Full state machine diagrams?** → See [references/lifecycle-states.md](./references/lifecycle-states.md)

---

## Lifecycle State Machine

### Service Brains (`type: "service"`)

Valid lifecycle states and transitions:

```
active ⇄ dormant → retired
```

| State | Meaning |
|-------|---------|
| `active` | Operating normally |
| `dormant` | Paused — maintenance window, cost-saving, or suspended by parent |
| `retired` | Service being shut down — triggers decommission, not merge |

**Forbidden for service brains:** `apoptosis` — refuse with explanation: "Service brains cannot enter apoptosis. Use `retired` to shut down a service brain."

### Task Brains (`type: "task"`)

Valid lifecycle states and transitions:

```
active → dormant → apoptosis
```

| State | Meaning |
|-------|---------|
| `active` | Working on its bounded goal |
| `dormant` | Temporarily paused |
| `apoptosis` | Goal complete — self-nominated for merge and deletion by parent |

**Forbidden for task brains:** `retired` — refuse with explanation: "Task brains cannot be retired. Enter `apoptosis` when the goal is complete, then the parent runs merge."

### Quick Lookup

| Brain type | Can enter `apoptosis`? | Can enter `retired`? | Can merge? |
|------------|------------------------|---------------------|------------|
| `service` | ❌ Never | ✅ Yes | ❌ Never |
| `task` | ✅ Yes | ❌ Never | ✅ Only when `apoptosis` |

---

## Mode Transition Rules

| Brain type | `development` → `production` | `production` → `development` |
|------------|------------------------------|-------------------------------|
| `service` | Human only — require explicit user confirmation before writing | Human only |
| `task` | Parent-controlled — require parent invocation context | Parent-controlled |

**For service brains:** Before applying any mode transition, surface the current and target state to the user and require explicit confirmation. Never apply silently.

**For task brains:** Require verifiable parent invocation context. If invoked directly by a user without parent context, refuse: "Task brain mode transitions are parent-controlled. This must be invoked by a parent agent."

---

## Domain Boundaries

Clear ownership rules — every agent must respect these:

| Domain | Owner | Path(s) | Rule |
|--------|-------|---------|------|
| Genome layer | `polymerase` only | `.bum/RNA.json` | No other agent writes RNA directly |
| Genome layer | Immutable | `.bum/DNA.json` | Never write after `morphogen` has run |
| Genome layer | `epi-genome-architect` / `propagator` | `.bum/epi-genome.json` | Only semantic path/sha256 fields writable by `surgeon`; propagation commits only |
| Brain model | `surgeon` only | `.github/` (all files) | No other agent creates or edits brain model files |
| Application code | `developer` / `expander` | Everything under `target_structure` paths | Developer fills gap; expander adds beyond target_structure |
| Planning files | brain-architect / parent | `plan.md`, `tasklist.md` | Freely writable by orchestrator |
| Child repos | propagator / pusher | `Repositories/<child>/` | Read freely; write via git operations only |

**Coded as constraints for every agent:**
- `developer` and `expander`: Never modify `.bum/` or `.github/` — use polymerase/surgeon
- `brain-architect`: Never write to `.bum/` or `.github/` — dispatch polymerase/surgeon
- `surgeon`: Never write to `.bum/RNA.json` or `.bum/DNA.json` directly — use polymerase
- `polymerase`: Never touch `.github/` files — that is surgeon's domain
- All agents: Never write to `.bum/DNA.json` after morphogen has run (enforced by PreToolUse hook)
- All agents: Never write to `.bum/epi-genome.json` outside `[epi-propagation]` commits (enforced by PreToolUse hook)

See [references/domain-boundaries.md](./references/domain-boundaries.md) for the full decision tree.
