# brain-template — Session Context

## Brain Identity

- **Name:** brain-template
- **Type:** service | **Generation:** 0 (root / genesis)
- **Goal:** Be the genesis brain — provide the complete BUM system spec, operational agent roster, and Extensions guidelines that all child brains inherit from.
- **Current state:** mode `development` · lifecycle `active`

---

## BUM Two-Phase Lifecycle

BUM brains progress through two phases:

| Phase | Mode | Lifecycle States |
|-------|------|-----------------|
| Design | `design` | `dormant` → `active` |
| Runtime | `development` | `dormant` → `active` → `apoptosis` |

- **design** — morphogen writes DNA.json; no code exists yet
- **development** — developer/expander build toward `target_structure`; surgeon repairs brain model
- **apoptosis** — task complete; brain is ready to be merged and deleted

---

## Genome Files

| File | Role | Mutability |
|------|------|------------|
| `.bum/DNA.json` | Immutable identity: `brain_name`, `birth_goal`, `type`, `target_structure` blueprint | Written once by morphogen — never modified after |
| `.bum/RNA.json` | Mutable runtime state: `mode`, `lifecycle`, `goal`, `deployment`, `capabilities` | Updated only via `update-rna` prompt |
| `.bum/epi-genome.json` | Inherited controlled-files manifest: header specs + sha256 hashes | Only modified via `[epi-propagation]`-tagged operations |
| `.bum/DELTA.json` | Structural deviations raised by child during development: paths that could not be built as DNA specified | Created by developer when blocker found; pruned by parent via `rectify-dna` |

---

## Immutability Rules

- **DNA.json** is permanent after morphogen writes it. Never edit it.
- **epi-genome.json** may only be touched by `[epi-propagation]` operations (propagator agent or surgeon resolving semantic entries).
- Both rules are enforced by the PreToolUse hook at `.github/hooks/pre-tool-use.json`.

---

## Agent Roster

| Agent | File | Invoke when |
|-------|------|-------------|
| **brain-architect** | `agents/brain-architect.agent.md` | Default entry point for any brain model operation — audits state, routes to the right specialist |
| **developer** | `agents/developer.agent.md` | Building toward `target_structure` in development mode |
| **expander** | `agents/expander.agent.md` | Adding files/features beyond the initial `target_structure` |
| **morphogen** | `agents/morphogen.agent.md` | Writing DNA.json for a new brain (runs once per brain) |
| **surgeon** | `agents/surgeon.agent.md` | Repairing brain model files to match epi-genome spec |

---

## Prompts (7)

| Prompt | Purpose |
|--------|-------|
| `update-rna` | Update RNA.json lifecycle state, mode, goal, or deployment |
| `replicate-brain` | Spawn a new child brain (fork + init DNA) |
| `merge-brain` | Merge a completed task brain back into this parent |
| `harvest-child` | Pull developed capabilities from a child up to parent |
| `propagate-epi-genome` | Push controlled-file updates to all child brains |
| `init-epi-genome` | Initialize epi-genome.json for a new root brain |
| `rectify-dna` | Parent reviews child's DELTA.json, ratifies genuine deviations into child's DNA, rejects achievable ones back to tasklist |

---

## Skills (6)

| Skill | Use when |
|-------|---------|
| `brain-generation` | Creating or updating any `.github/` brain model file |
| `brain-audit` | Diagnosing gaps or defects in the brain model |
| `genome-ops` | Reading/validating genome files; computing sha256; type inference |
| `lifecycle-rules` | Validating mode/lifecycle transitions; domain boundary checks |
| `target-structure-ops` | Designing target_structure blueprints; gap-map analysis |
| `cross-brain-ops` | Reading/writing child or parent brain repos via git |

---

## Planning Convention

- **`tasklist.md`** at repo root is the working task list — check it before starting any multi-step task.

---

## Key Paths

```
.bum/DNA.json              # Brain identity (immutable)
.bum/RNA.json              # Runtime state (update-rna prompt)
.bum/epi-genome.json       # Controlled files manifest ([epi-propagation] only)
.bum/DELTA.json              # Structural deviations (child creates, parent prunes via rectify-dna)
.github/agents/            # 5 custom agents
.github/prompts/           # 7 entry-point prompts
.github/skills/            # 6 domain skills
.github/hooks/             # Lifecycle hooks (session-start, pre-tool-use)
BUM.md                     # Complete BUM system specification
README.md                  # User-facing manual
```
