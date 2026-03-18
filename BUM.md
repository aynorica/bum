# BUM — Biological Universe Makers

## Core Concept

A self-replicating AI agent ecosystem where each "brain" is a git repository with a `.github/` folder containing a full agent brain model (agents, skills, instructions, prompts, hooks). Brains develop applications autonomously in development mode, then maintain them indefinitely in production mode.

Each brain makes and maintains exactly one universe (repo + its deployed application). The ecosystem of brains is the multiverse. The epi-genome defines the physical constants shared across all universes — you can't violate them from inside any universe.

Brains replicate by forking, evolve by mutation, and communicate through local filesystem access via cloned repositories.

---

## Biological Metaphor Mapping

| Biology   | Brain Model       | Mutability                       | Scope                                                        |
| --------- | ----------------- | -------------------------------- | ------------------------------------------------------------ |
| Morphogen | `morphogen` agent | Runs once at patterning          | Encodes the target universe blueprint into DNA before birth  |
| Epigenome | `epi-genome.json` | Immutable (only root can write)  | Inherited from root, propagates downstream                   |
| RNA       | `RNA.json`        | Freely mutable                   | Live runtime state — local to each brain                     |
| DNA       | `DNA.json`        | `target_structure` mutable by parent only (identity fields frozen); gen-0 is self-sovereign | Target blueprint + identity — what must this universe become |

---

## Repo Root Structure

```
any-brain/
├── .github/                    ← brain model
│   ├── copilot-instructions.md
│   ├── agents/
│   ├── skills/
│   ├── prompts/
│   ├── instructions/
│   └── hooks/
├── .bum/                       ← genome files
│   ├── epi-genome.json         ← immutable locally, root-controlled
│   ├── DNA.json                ← target blueprint + identity; target_structure mutable by parent only
│   ├── RNA.json                ← mutable runtime state
│   └── DELTA.json              ← deviations from DNA.target_structure raised by the child during development
├── Repositories/               ← gitignored, cloned child repos
│   ├── child-a/
│   │   ├── .github/            ← child's brain (readable as plain files)
│   │   └── ...
│   └── child-b/
├── Parent/                     ← gitignored, cloned parent repo (null for root)
├── plan.md                     ← high-level strategy, writable by brain/parent
└── tasklist.md                 ← granular tasks + progress, writable by brain/parent
```

Key rules:

- `Repositories/` and `Parent/` are **always gitignored** — they exist only on the local machine
- The filesystem **is** the message bus — no external orchestration needed
- Git push/pull **is** the transport layer

---

## `epi-genome.json` — Manifest + Topology

Lives in `.bum/epi-genome.json`. Immutable locally — only the root brain can modify it via a propagation event.

```json
{
	"schema_version": 1,
	"propagated_at": "2026-03-17T00:00:00Z",
	"controlled_files": [
		{
			"header": {
				"name": "brain-architect",
				"description": "Brain model architect and self-reflection specialist",
				"tools": ["read_file", "create_file", "run_in_terminal"]
			},
			"path": ".github/agents/brain-architect.agent.md",
			"sha256": "abc123"
		},
		{
			"header": {
				"name": "safety-rails",
				"description": "Blocks the agent from writing to epi-genome.json or DNA.json outside of propagation events",
				"applyTo": "**"
			},
			"path": null,
			"sha256": null
		},
		{
			"header": {
				"name": "pre-commit",
				"description": "Pre-commit hook that verifies all controlled files match their sha256 and frontmatter"
			},
			"path": ".github/hooks/pre-commit.json",
			"sha256": "ghi789"
		}
	],
	"children": [
		{
			"name": "child-a",
			"local_path": "../child-a",
			"github_url": "https://github.com/user/child-a"
		},
		{ "name": "child-b", "local_path": "../child-b", "github_url": null }
	],
	"parent": {
		"local_path": "../root-brain",
		"github_url": "https://github.com/user/root-brain"
	}
}
```

### Controlled Files

Each entry in `controlled_files` carries a `header` (the file's canonical YAML frontmatter spec), and optionally a `path` and `sha256`. This creates two entry types:

| Type         | `path`     | `sha256`   | Behavior                                                                                                |
| ------------ | ---------- | ---------- | ------------------------------------------------------------------------------------------------------- |
| **Literal**  | ✅ present | ✅ present | Bit-identical across all brains — pre-commit validates hash and frontmatter                             |
| **Semantic** | `null`     | `null`     | Agent generates the file at init from the header spec; afterward writes back resolved `path` + `sha256` |

- Files live in their natural `.github/` subfolder location — inferrable from header fields (`tools` → `.agent.md`, `applyTo` → `.instructions.md`, `argument-hint` → `.prompt.md`, neither → `SKILL.md`)
- VS Code/Copilot picks them up naturally — no custom loading logic needed
- **`header` is canonical** — the frontmatter in the file on disk must match the header spec in `epi-genome.json`

### Integrity Enforcement

- The pre-commit hook (itself a controlled file) validates every literal entry in `controlled_files`: hashes the file and compares against `sha256`, and parses the file's YAML frontmatter and compares against `header`
- Either mismatch causes the commit to be rejected
- Commits tagged `[epi-propagation]` are whitelisted — this is the only way controlled files can be overwritten
- `[epi-propagation]` commits always bypass mode/lifecycle state — even production and dormant brains must accept them
- `epi-genome.json` itself is implicitly always protected (not listed in its own `controlled_files`)
- Semantic entries (path null) are validated for existence only — a file with matching frontmatter must exist somewhere in `.github/`

### Topology Map

- `children` and topology are embedded in `epi-genome.json` — no separate `brain-registry.json`
- `local_path` is the primary key — GitHub is optional
- `github_url` enables disaster recovery (re-clone if `Repositories/child/` is deleted) and environment portability (bootstrap entire tree on a new machine)

### Propagation (v1 — Agent-Driven)

1. Root updates a controlled file's `header` and/or body, recomputes its `sha256` in `epi-genome.json`
2. Propagation agent iterates all entries in `children`:
    - For **literal** entries → overwrites the file at `local_path`, overwrites `.bum/epi-genome.json`
    - For **semantic** entries → if root updated the `header`, child regenerates its file from the new spec and writes back resolved `path` + `sha256`
3. Commits with `[epi-propagation]` tag and pushes each child
4. v2 upgrade: GitHub Actions workflow triggered on root push, propagates via GitHub API — no local clones required

---

## `DNA.json` — Target Blueprint + Immutable Identity

Lives in `.bum/DNA.json`.

**Immutable fields** (written once by morphogen — never modified):
`name`, `born_at`, `parent_repo`, `generation`, `birth_goal`, `type`

**Mutable field** (parent-writable only via `[dna-rectification]`-tagged operation):
`target_structure` — the parent may update this field to ratify child deviations or assign new structure. Each update increments `target_structure_revision`. Gen-0 brains are self-sovereign — their `target_structure` is never modified externally.

When the parent updates a child's `target_structure`, it must also set `RNA.mode = "development"` in the same atomic operation so the child resumes building.

```json
{
	"name": "payments-backend",
	"born_at": "2026-03-17T00:00:00Z",
	"parent_repo": "user/payments-architecture",
	"generation": 1,
	"birth_goal": "Build and maintain the payments backend service",
	"type": "service",
	"target_structure_revision": 0,
	"target_structure": {
		"description": "Root of the payments backend service — application source, config, and planning files.",
		"children": {
			"src": {
				"description": "Main application source organized by domain layer — controllers, services, and data access.",
				"children": {
					"controllers": {
						"description": "HTTP request handlers for the payments API, one file per resource.",
						"children": {
							"payment.controller.ts": {
								"description": "Handles incoming payment requests, validates input, and delegates to PaymentService."
							}
						}
					}
				}
			},
			"plan.md": {
				"description": "High-level strategy and architecture decisions for this brain's universe."
			}
		}
	}
}
```

| Field              | Purpose                                                                          |
| ------------------ | -------------------------------------------------------------------------------- |
| `name`             | Brain's unique identifier                                                        |
| `born_at`          | Timestamp of creation                                                            |
| `parent_repo`      | Where it was forked from — lineage anchor                                        |
| `generation`       | Depth from root (0 = root brain)                                                 |
| `birth_goal`       | The original mandate — immutable reference point, never drifts                   |
| `type`             | `service` or `task` — governs lifecycle rules and valid operations               |
| `target_structure` | The target universe blueprint — folder and file tree the brain must build toward |
| `target_structure_revision` | Incremented by parent each time `target_structure` is modified; starts at 0 |

`type` is the critical field. It determines which lifecycle states are valid, whether `merge` is permitted, and whether mode transitions require human approval.

### `target_structure` Rules

- Each folder node has a `description` (max one paragraph) and a `children` map
- Each file node has a `description` (max one paragraph)
- **One paragraph or split** — if a folder or file cannot be described in one paragraph without losing meaning, it must be split into two. This is an architectural constraint, not just a documentation rule: a node too complex to describe in one paragraph is a node doing too much
- Excluded from `target_structure`: folders starting with `.`, `Repositories/`, `Parent/`
- The brain model (`.github/`) is tracked separately in `RNA.capabilities.inherited` — not in `target_structure`

---

## `DELTA.json` — Structural Deviation Log

Lives in `.bum/DELTA.json`. Created by the child's developer agent when a `target_structure` path is structurally unachievable. Each entry documents a deviation: what the DNA asked for, why it cannot be built as specified, and what was built instead.

```json
{
  "last_updated": "2026-03-17T00:00:00Z",
  "deviations": {
    "src/controllers/payment.controller.ts": {
      "attempted": "src/controllers/payment.controller.ts",
      "blocker": "The framework enforces a flat handler registration pattern — nested class-based controllers are not a valid structure in this runtime.",
      "built_instead": "src/handlers/payment.handler.ts",
      "built_instead_description": "Flat async handler function registered directly on the router — achieves the same request-handling intent within framework constraints."
    }
  }
}
```

### Validity bar

A deviation entry is only valid when the child provides structural evidence across all three fields:

1. **`attempted`** — the exact `target_structure` path that could not be realized
2. **`blocker`** — a technology, framework, or platform constraint that makes the DNA path impossible (not merely difficult)
3. **`built_instead`** — the actual path built, with a description of how it achieves the same intent

If the child cannot supply all three, it must keep trying. DELTA is a last resort, not a shortcut.

### Lifecycle

- Child creates DELTA entries during development when a structural blocker is encountered
- Open DELTA entries block the child from being considered production-ready
- Parent reads DELTA (when invoked by user or agent), judges each entry:
  - **Genuine deviation** — parent updates `target_structure` in child's `DNA.json` to match what was built, prunes the entry from DELTA, increments `target_structure_revision`
  - **Achievable** — parent writes retry instructions into child's `tasklist.md`, leaves the DELTA entry intact; child retries
  - **Partial** — parent splits: ratifies genuine entries (DNA update + prune), rejects achievable entries (tasklist retry task)
- DELTA is empty when the child is production-ready and all deviations are resolved

---

## `RNA.json` — Runtime State Signal

Lives in `.bum/RNA.json`. Freely mutable by the brain itself or a parent brain.

```json
{
	"mode": "development",
	"lifecycle": "active",
	"goal": "Build and maintain the payments backend service",
	"deployment": {
		"status": "healthy",
		"environment": "production",
		"error_log": null,
		"last_deployed": "2026-03-17T00:00:00Z"
	},
	"issues": {
		"open_count": 0,
		"last_checked": "2026-03-17T00:00:00Z"
	},
	"capabilities": {
		"inherited": [
			{
				"header": {
					"name": "brain-architect",
					"description": "...",
					"tools": ["read_file"]
				},
				"path": ".github/agents/brain-architect.agent.md",
				"sha256": "abc123"
			}
		],
		"developed": [
			{
				"header": {
					"name": "rate-limiter",
					"description": "Throttles outbound API calls",
					"scope": "domain"
				},
				"path": ".github/skills/rate-limiter/SKILL.md",
				"sha256": "def456",
				"created_at": "2026-03-17T00:00:00Z"
			}
		]
	}
}
```

### Mode

| Value         | Behavior                                                                             |
| ------------- | ------------------------------------------------------------------------------------ |
| `development` | Progressive — builds, replicates, dispatches sub-brains, accepts updates from parent |
| `production`  | Conservative — focuses only on its workspace, dormant until stimulated               |

### Lifecycle

Lifecycle rules differ by brain type:

**Service brains:**

| State     | Meaning                                                          |
| --------- | ---------------------------------------------------------------- |
| `active`  | Operating normally                                               |
| `dormant` | Paused — maintenance window, cost-saving, or suspended by parent |
| `retired` | Service is being shut down — triggers decommission, not merge    |

**Task brains:**

| State       | Meaning                                                         |
| ----------- | --------------------------------------------------------------- |
| `active`    | Working on its bounded goal                                     |
| `dormant`   | Temporarily paused                                              |
| `apoptosis` | Goal complete — self-nominated for merge and deletion by parent |

`apoptosis` is only valid for task brains. `merge` refuses to run unless target lifecycle is `apoptosis`.

### Mode Transition Rules

| Brain type | `development` → `production` | `production` → `development` |
| ---------- | ---------------------------- | ---------------------------- |
| `service`  | Human only                   | Human only                   |
| `task`     | Parent-controlled            | Parent-controlled            |

### Capability Inventory

`capabilities` is split into two partitions:

| Partition   | Written                                              | Pruned                                  | Parent reads for absorb? |
| ----------- | ---------------------------------------------------- | --------------------------------------- | ------------------------ |
| `inherited` | Once at init — full scan of `.github/` frontmatter   | Never                                   | No                       |
| `developed` | Appended during development as new files are created | After absorb — absorbed entries removed | Yes                      |

Each entry carries the same shape as a `controlled_files` entry: `header` (canonical frontmatter spec), `path`, `sha256`, plus a `created_at` timestamp on `developed` entries.

**`evolved` flag is derived** — `developed.length > 0` means the brain has pending capabilities for parent review. No manual flag needed.

A parent reads `developed` after verifying a child's work. If non-empty, it runs absorb. After absorb completes, the parent writes back to the child's `RNA.json` pruning all absorbed entries from `developed`.

### Other Fields

| Field                  | Purpose                                                                       |
| ---------------------- | ----------------------------------------------------------------------------- |
| `goal`                 | Current working goal — can evolve over time, unlike DNA's `birth_goal`        |
| `deployment.status`    | `healthy`, `failed`, `pending`                                                |
| `deployment.error_log` | Relative path to log file, or `null`                                          |
| `issues.open_count`    | Number of open GitHub Issues — signals parent that intervention may be needed |
| `issues.last_checked`  | Timestamp of last issue sync                                                  |

`capabilities.inherited` gives any parent a complete inventory of what a child was born with. `capabilities.developed` is the pending-review delta — bounded by absorb cycles, never accumulates unboundedly.

---

## Two Brain Archetypes

| Archetype | Example                        | Mode transition   | Valid lifecycle states             |
| --------- | ------------------------------ | ----------------- | ---------------------------------- |
| `service` | payments-backend, auth-service | Human only        | `active` ⇄ `dormant` → `retired`   |
| `task`    | "add crypto payments"          | Parent-controlled | `active` → `dormant` → `apoptosis` |

Service brains run indefinitely. Task brains are finite — born, work, merge back, die.

**Example hierarchy:**

```
payments-architecture  (service, generation 0)
├── frontend           (service, generation 1)
│   ├── web-app        (service, generation 2)
│   └── mobile-app     (service, generation 2)
└── backend            (service, generation 1)
    ├── auth-service   (service, generation 2)
    └── billing        (service, generation 2)
        └── add-crypto-payments  (task, generation 3)  ← temporary, merges back when done
```

---

## Structural Integrity Principle

Every node in `target_structure` must be describable in one paragraph or fewer. If a folder or file requires more than one paragraph to describe without losing meaningful richness, it must be split into two separate folders or files. This rule applies to both documentation and architecture: a node too complex to summarize in one paragraph is a node with too much responsibility.

This constraint is enforced by the `morphogen` agent during patterning. It is a quality gate, not a style preference.

---

## Two-Phase Organism

### Phase 1 — Embryogenesis (development mode)

The brain grows itself toward the blueprint encoded in `DNA.target_structure`. It writes code, builds skills, improves its own `.github/`. The LLM is the metabolism — actively consuming, building, mutating. Development has a defined completion criterion: the child is production-ready when every path in `target_structure` exists on disk, passes its description check, and `DELTA.json` is empty (or does not exist). The brain becomes eligible for production. Output is both a running application **and** a more capable brain.

### Phase 2 — Mature Organism (production mode)

The universe is live. The brain goes dormant — in homeostasis. It only activates on stimulus:

- A GitHub Actions failure auto-creates an Issue
- A hook intercepts a session start and loads the appropriate behavior profile from RNA.json
- A parent agent invokes the child
- A user command

Brain responds, stabilizes, returns dormant. This mirrors the immune system — it doesn't run constantly, it wakes when threatened.

---

## Core Operations

### 0. Pattern

- Entry point for all new brains — runs before everything else
- `morphogen` agent interviews the user or parent agent to understand the universe's purpose
- Designs `DNA.target_structure`: the complete folder and file blueprint the universe must achieve, with one-paragraph descriptions per node
- Enforces the Structural Integrity Principle during design — nodes that can't be summarized in one paragraph are split before DNA is written
- Writes `DNA.json` (identity fields + `target_structure`) and commits it — this is the only time morphogen writes DNA
- Once committed, identity fields are immutable; `target_structure` may be updated by the parent via `[dna-rectification]` — development is an expression of this blueprint
- For replicated brains: parent's `morphogen` agent runs in the child's context, adapting the blueprint to the child's `birth_goal`

### 1. Initialize

- Runs after `pattern` — `DNA.json` already exists
- Dispatches brain-architect to understand the workspace and codebase
- Warns user if prerequisites are not installed (gh CLI, VS Code Copilot)
- Creates a brain model (`.github/` folder) for the repository
- Creates a GitHub repo if none exists
- Processes `epi-genome.json` controlled files:
    - **Literal entries** (path + sha256 present) → copy file from root, verify sha256 and frontmatter match header, reject mismatch
    - **Semantic entries** (path null) → dispatch agent with `header` as the generation spec, agent generates the file body, writes back resolved `path` + `sha256` into the brain's local `epi-genome.json`
- Scans all `.github/` brain model files, extracts frontmatter, populates `RNA.capabilities.inherited`
- Installs pre-commit hook: symlinks/copies `.github/hooks/` → `.git/hooks/`
- Pushes the brain model to the repository

### 2. Replicate

- A goal must be set — this determines the new brain's `type` (`service` or `task`)
- Creates a new repository forked from the current one
- Writes `DNA.json` for the new brain (increments `generation`, records `parent_repo`, sets `birth_goal` and `type`)
- Dispatches brain-architect in the new workspace to mutate the brain model for the new goal
- The new repo is cloned into `Repositories/` on the parent machine
- Parent's `epi-genome.json` `children` is updated with the new child

### 3. Harvest

- Combines brain model integration, capability absorption, and sibling inoculation into a single orchestrated operation via the `harvest-child` prompt
- Triggered by the parent when a child's `RNA.capabilities.developed` is non-empty, or to integrate brain model improvements from any child
- The child continues to exist after harvesting — this is not a merge

The `harvest-child` prompt runs three phases in sequence:

**Phase 1 — Integrate:** Diffs every agent, prompt, skill, instruction, and hook between the child and parent. Tags each difference (`upgrade`, `specialized`, `conflict`). Presents an integration report; applies only approved upgrades to the parent's brain model.

**Phase 2 — Absorb:** Reads the child's `RNA.capabilities.developed` entries; evaluates each against the absorption threshold; writes approved capabilities into parent's `.github/`; prunes absorbed entries from the child's `developed` list.

**Phase 3 — Inoculate:** Identifies sibling children that lack the newly absorbed capabilities and pushes them down. Children that already have the capability are skipped.

**Absorption threshold — a capability must clear all three:**

1. More than one current child needs it (or would benefit from it)
2. A newly replicated child would benefit from having it at birth
3. It falls within the parent's domain — not the child's specialization

**Skill scope taxonomy** (declared in skill frontmatter):

| Scope         | Meaning                                | Absorb candidate?   |
| ------------- | -------------------------------------- | ------------------- |
| `universal`   | Useful to all children in this domain  | Yes                 |
| `domain`      | Useful to most children in this domain | Parent evaluates    |
| `specialized` | Unique to this child's purpose         | No — stays in child |

The originating child tags its own skills during development. Brain-architect reviews the tag during absorb as a signal, not a hard rule.

### 4. Merge

- Valid only for `task` brains with lifecycle `apoptosis`
- Refuses to run on `service` brains
- Prerequisite: child must have no children of its own (checked via `epi-genome.json` children list)
- Executed via the `merge-brain` prompt: runs harvest phases (integrate + absorb) first, then merges the codebase via `git merge`, then deletes the child repository
- Conflicts resolved using `epi-genome.json` as the single source of truth
- Deletes the child repository after successful completion

### 5. Rectify DNA

- Triggered by the parent when a child's `DELTA.json` is non-empty (discovered during harvest, routine check, or explicit user invocation)
- Executed via the `rectify-dna` prompt in the parent's workspace, pointed at `Repositories/<child>/`
- Parent reads the child's `DELTA.json` and evaluates each deviation entry:
  - **Genuine:** updates child's `DNA.target_structure` to ratify the deviation, increments `target_structure_revision`, prunes the entry from DELTA
  - **Achievable:** writes retry task into child's `tasklist.md` — leave DELTA entry intact
- After processing all entries, parent sets child's `RNA.mode = "development"` (if any DNA changes were made)
- Parent commits and pushes all modified child files
- Child resumes on next session — brain-architect detects updated DNA and pending tasks

---

## Knowledge Flow

```
child encounters structural blocker during development
    → creates DELTA entry: attempted path, blocker, built_instead
    → development continues on other tasks; DELTA blocks production-readiness

parent runs rectify-dna prompt (pointed at child):
    → reads DELTA entries
    Genuine deviation:
        → updates child DNA.target_structure to ratify the deviation
        → increments target_structure_revision
        → prunes entry from DELTA
    Achievable:
        → writes retry task into child's tasklist.md
        → DELTA entry left intact; child retries
    → parent sets RNA.mode = "development" if any DNA changes were made
    → parent commits and pushes; child resumes on next session

child develops capability (specialized)
    → appended to RNA.capabilities.developed with scope: specialized
    → stays in child
    → siblings notified via tasklist annotation

child develops capability (domain/universal)
    → appended to RNA.capabilities.developed with scope: domain/universal
    → parent verifies child work
    → parent runs harvest-child prompt:
        Phase 1 (integrate): brain model upgrades applied to parent
        Phase 2 (absorb): capabilities land in parent; child developed list pruned
        Phase 3 (inoculate): capabilities pushed to siblings that are missing them
    → future replicated children are born with it

task brain solves problem → apoptosis → merge-brain prompt:
    → Phase 1 (integrate): brain model improvements absorbed into parent
    → Phase 2 (absorb): capabilities absorbed, child developed list pruned
    → git merge: codebase artifacts brought into parent
    → parent grows permanently more capable
    → child deleted
```

---

## Local-First Architecture & Cross-Brain Communication

Copilot agents are bound to their workspace — they cannot dispatch themselves into a different repository. The solution: every brain clones its children locally. The child's entire brain model is just files on disk at a known path.

- **No external message bus** — the filesystem is the bus
- **No API-based return channel** — the parent reads results directly from disk
- **No GitHub Actions required for v1** — everything is local git operations
- The child's brain is not active when the parent reads it — this is a feature, no conflicting brains

The pattern is symmetric: children clone their parent into `Parent/` and can read upward the same way.

Execution is **synchronous** — when a parent invokes a child, it waits for the child's work to complete, verifies the outcome, then proceeds to the next operation. The parent is the natural knowledge broker — it sees everything sequentially.

---

## Hooks (VS Code Copilot — `.github/hooks/`)

Hooks are `.json` files that intercept events in the VS Code agent session lifecycle. They are **VS Code only** — not git hooks, not CLI hooks, though they execute shell commands as their actions.

| Event              | BUM usage                                                                             |
| ------------------ | ------------------------------------------------------------------------------------- |
| `SessionStart`     | Auto-inject `RNA.json` + `DNA.json` state into every session context                  |
| `UserPromptSubmit` | Validate/enrich/block prompts before the agent sees them                              |
| `PreToolUse`       | Gate dangerous operations — block writes to `.bum/epi-genome.json` or `.bum/DNA.json` |
| `PostToolUse`      | Trigger side effects after a tool runs — e.g. update RNA.json after deploy            |
| `Stop`             | On session end, auto-write summary back to `plan.md` or `tasklist.md`                 |

`PreToolUse` is how genome file protection is enforced at the agent level — before any file write executes, the hook checks the target path:

- Writes to `.bum/DNA.json` are blocked unless tagged `[dna-rectification]`
- Writes to `.bum/epi-genome.json` are blocked unless tagged `[epi-propagation]`

Both tags are whitelisted separately; neither grants access to the other's protected file. The git pre-commit hook is the second line of defense.

---

## Protocol Requirements for Cross-Brain Operations

1. **Always `git pull` before reading** — ensure the local clone is fresh
2. **Always `git push` after writing** — propagate changes back to remote
3. **`epi-genome.json` children list is the topology truth** — don't rely on folder existence alone
4. **`epi-genome.json` is the conflict resolution truth** — all merge conflicts defer to it

---

## What Works with Git/GitHub Alone

| Operation             | Git/GitHub Sufficient?                                   | Notes                                                                     |
| --------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------- |
| **Pattern**           | Yes (`gh` CLI)                                           | morphogen agent interviews user, designs DNA.target_structure             |
| **Initialize**        | Yes (`gh` CLI)                                           | Workspace analysis needs Copilot in the workspace                         |
| **Replicate**         | Yes (fork + clone + mutate)                              | Mutation requires Copilot running in the new workspace                    |
| **Harvest**           | Yes (local filesystem + git)                             | `harvest-child` prompt: integrate brain model, absorb capabilities, inoculate siblings |
| **Merge**             | Yes (git merge + terminal)                               | Conflict resolution via epi-genome.json needs agent logic                 |
| **Epi-genome sync**   | Yes (iterate `Repositories/*/`, overwrite, commit, push) | Agent drives the process                                                  |
| **RNA state changes** | Yes (local file edit)                                    | `.bum/RNA.json` — local write, no push required for parent polling        |
| **Repo deletion**     | Yes (`gh repo delete`)                                   | Requires tree validation via `epi-genome.json` children list              |

---

## Planning Files

Live at the repo root — project artifacts, not brain model files.

| File          | Owner                | Purpose                                                  |
| ------------- | -------------------- | -------------------------------------------------------- |
| `plan.md`     | Brain / parent brain | High-level strategy, architecture decisions, approach    |
| `tasklist.md` | Brain / parent brain | Granular actionable tasks, checkboxes, progress tracking |

A parent brain reads `.bum/RNA.json`, `plan.md`, and `tasklist.md` to fully assess a child's state before running any cross-brain operation — no need to parse code.

---

## Open Items

### Design Decisions Pending

- **Initial controlled set** — which files ship in `epi-genome.json` `controlled_files` out of the box (the initial controlled set defines what is system-wide law)
- **Schema versioning** — when `epi-genome.json` schema_version bumps, how do partially-propagated trees handle mixed versions
- **DELTA validity enforcement** — how does the pre-commit hook or agent verify that a DELTA entry has all three required fields before accepting it?
- **`target_structure_revision` sync** — when a parent updates a child's DNA across a remote clone, how is version drift detected if the child modifies its local DNA independently?

### Architecture Gaps

- **Production brain stimulus model** — full design of what wakes a dormant production brain (GitHub Actions failure → Issue → hook? cron? parent signal?); the hook architecture is doing significant work here that hasn't been fully specified
- **Apoptosis signaling** — how does a parent discover that a child has entered `apoptosis`? Active polling of `Repositories/*/.bum/RNA.json`? A GitHub Issue labeled `[apoptosis]`? A file written to `Parent/` as a notification?

### Future / v2 Concepts

- **Lateral learning (horizontal gene transfer)** — two siblings can independently solve the same problem; a parent-coordinated lateral integrate could share a skill from one sibling to another without a death-and-merge cycle; the topology already physically supports this
- **`push` operation full schema** — detailed design of how parent injects capabilities downward
- **Maximum replication depth** — should there be a cap on `generation` to prevent uncontrolled tree growth?
- **Network-partitioned brains** — how to handle local clones that are out of sync for extended periods
- **v2 epi-genome propagation** — GitHub Actions workflow triggered on root push, propagates via GitHub API with no local clones required
