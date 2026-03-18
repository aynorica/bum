---
description: "Write or update RNA.json — the brain's live runtime state. Use when: initializing RNA.json for a new brain (Mode A); updating lifecycle state or mode (Mode B); updating the working goal (Mode C); updating deployment status (Mode D); syncing capabilities after new .github/ files are created (Mode E); pruning developed capabilities after parent absorb (Mode F)."
name: "update-rna"
argument-hint: "Mode A (init) | B (lifecycle/mode: <value>) | C (goal: <text>) | D (deployment: <status>) | E (capabilities sync: <file-path>) | F (prune: <capability-names>)"
agent: "agent"
model: "Claude Sonnet 4.6"
tools: [read, edit, search, execute]
---

# update-rna

Just as RNA Polymerase binds the DNA template strand and transcribes it into a live RNA signal the cell can act on, this prompt reads `DNA.json` and produces or maintains `RNA.json` — the brain's live runtime state. DNA encodes what the brain _is_; RNA encodes what the brain is _doing right now_. This is the only authorized writer of `RNA.json`.

---

## Skills

| Skill | Load When |
|-------|----------|
| [`genome-ops`](.github/skills/genome-ops/SKILL.md) | All modes — RNA.json and DNA.json schema; capability entry shape |
| [`lifecycle-rules`](.github/skills/lifecycle-rules/SKILL.md) | Mode B — lifecycle/mode transition validation rules |

---

## Mode Selection

Determine the mode from the argument provided. If no argument is given, read `.bum/RNA.json` to infer the current state and ask for clarification.

---

### Mode A — Initial Creation

Called by `init-epi-genome` at birth, or manually when `RNA.json` does not yet exist.

1. Check that `.bum/DNA.json` exists. If it does not, **refuse** — tell the caller to run `morphogen` first to initialize the genome layer.
2. Read `.bum/DNA.json`. Extract: `birth_goal`, `type` (`service` | `task`), `name`.
3. Scan **all** files under `.github/` recursively. For each file:
    - Parse its YAML frontmatter.
    - Record `header` (all frontmatter fields as-is), `path` (relative from repo root), and `sha256` (hash of full file contents using `genome-ops/scripts/compute-hash.sh`).
    - See the capability entry shape in [`genome-ops`](.github/skills/genome-ops/SKILL.md#capability-entry-shape).
4. Write `.bum/RNA.json` with the following structure:
    ```json
    {
        "mode": "development",
        "lifecycle": "active",
        "goal": "<DNA.birth_goal>",
        "deployment": {
            "status": "pending",
            "environment": null,
            "error_log": null,
            "last_deployed": null
        },
        "issues": {
            "open_count": 0,
            "last_checked": "<current ISO timestamp>"
        },
        "capabilities": {
            "inherited": [
                /* full scan results */
            ],
            "developed": []
        }
    }
    ```

---

### Mode B — Lifecycle / Mode Transition

Called by the caller directly or by a parent/replicate-brain/merge-brain during lifecycle transitions.

1. Read `.bum/RNA.json` (current state).
2. Read `.bum/DNA.json` to determine `type` (`service` | `task`).
3. Identify the requested change (lifecycle value or mode value).
4. **Validate** against the rules below before applying anything.
5. Apply the validated change and write `.bum/RNA.json` back.

**Lifecycle transition rules:**

| Brain type | Valid lifecycle values             | Notes                                                  |
| ---------- | ---------------------------------- | ------------------------------------------------------ |
| `service`  | `active` ↔ `dormant` → `retired`   | `apoptosis` is **forbidden** — refuse with explanation |
| `task`     | `active` → `dormant` → `apoptosis` | `retired` is **forbidden** — refuse with explanation   |

**Mode transition rules:**

| Brain type | Who may trigger                                                                                                  |
| ---------- | ---------------------------------------------------------------------------------------------------------------- |
| `service`  | Human only — require explicit user confirmation before writing                                                   |
| `task`     | Parent agent only — require parent invocation context; refuse if invoked directly by user without parent context |

Both directions (`development` → `production` and `production` → `development`) follow these same rules.

---

### Mode C — Goal Update

Called when the working goal has evolved. Unlike `DNA.birth_goal` (immutable), `RNA.goal` may change freely over time.

1. Read `.bum/RNA.json`.
2. Update the `goal` field with the provided value.
3. Write `.bum/RNA.json` back.

No lifecycle or mode validation is required for this mode.

---

### Mode D — Deployment Status Update

Called after a deployment event (success, failure, or rollback).

1. Read `.bum/RNA.json`.
2. Update one or more of the following fields as appropriate:
    - `deployment.status`: `healthy` | `failed` | `pending`
    - `deployment.last_deployed`: ISO timestamp, or `null`
    - `deployment.error_log`: relative path to log file, or `null`
    - `deployment.environment`: `production` | `staging` | `null`
3. Write `.bum/RNA.json` back.

---

### Mode E — Capabilities Sync (Append to Developed)

Called after a new `.github/` file has been created during development.

1. Read `.bum/RNA.json`.
2. For the specified new file:
    - Parse its YAML frontmatter → `header`.
    - Record `path` (relative from repo root).
    - Compute `sha256` of full file contents.
    - Set `created_at` to current ISO timestamp.
3. Append the new entry to `capabilities.developed`.
4. Write `.bum/RNA.json` back.

**Do not touch `capabilities.inherited`** — it is written once at initialization and never modified.

---

### Mode F — Prune Developed (Post-Parent Absorb)

Called by `harvest-child` or `merge-brain` after capabilities have been absorbed upward.

1. Read `.bum/RNA.json`.
2. Receive the list of absorbed entry names from the calling agent.
3. Remove all entries from `capabilities.developed` whose `header.name` matches an absorbed name.
4. Write `.bum/RNA.json` back.

---

## Validation Rules Summary

> Full lifecycle state machine and mode transition authorization rules are in [`lifecycle-rules`](.github/skills/lifecycle-rules/SKILL.md). The table below summarizes enforcement points specific to this prompt.

| Rule                             | Enforcement                                                                 |
| -------------------------------- | --------------------------------------------------------------------------- |
| `apoptosis` lifecycle            | Only valid for `task` brains. Refuse for `service` brains with explanation. |
| `retired` lifecycle              | Only valid for `service` brains. Refuse for `task` brains with explanation. |
| Mode transitions — service brain | Require explicit human confirmation before writing.                         |
| Mode transitions — task brain    | Require parent invocation context. Refuse if no parent context is present.  |
| `capabilities.inherited`         | Written once at Mode A. Never modified in any subsequent mode.              |
| RNA.json creation                | Requires `DNA.json` to exist. Refuse and redirect to `morphogen` if absent. |

---

## Constraints

> Domain write authority (who may call this prompt, who may not write RNA directly) is defined in [`lifecycle-rules`](.github/skills/lifecycle-rules/SKILL.md#domain-boundaries).

- **NEVER** write `RNA.json` without first reading `DNA.json` — the `type` field is required for all lifecycle and mode validation.
- **NEVER** set `lifecycle` to `apoptosis` on a `service` brain — refuse with a clear explanation.
- **NEVER** set `lifecycle` to `retired` on a `task` brain — refuse with a clear explanation.
- **NEVER** modify `capabilities.inherited` after initial creation — it is a write-once record of the brain's birth-state capabilities.
- **NEVER** apply a mode transition for a `service` brain without explicit user confirmation.
- **NEVER** apply a mode transition for a `task` brain without verifiable parent invocation context.
- **NEVER** create `RNA.json` if `DNA.json` does not exist — `morphogen` must run first to establish the genome layer.
- **ALWAYS** preserve all existing fields not targeted by the current update when writing back `RNA.json`.
