# Genome File Schemas

Complete field reference for all `.bum/` genome files.

---

## epi-genome.json

**Location:** `.bum/epi-genome.json`  
**Mutability:** Immutable locally — only the root brain can modify via `[epi-propagation]` commits.

```json
{
  "schema_version": 1,
  "propagated_at": "2026-03-17T00:00:00Z",
  "controlled_files": [
    {
      "header": {
        "name": "brain-architect",
        "description": "...",
        "tools": ["read", "edit"]
      },
      "path": ".github/agents/brain-architect.agent.md",
      "sha256": "abc123"
    },
    {
      "header": {
        "name": "safety-rails",
        "description": "Blocks writes to .bum/epi-genome.json and .bum/DNA.json",
        "applyTo": "**"
      },
      "path": null,
      "sha256": null
    }
  ],
  "children": [
    {
      "name": "child-a",
      "local_path": "Repositories/child-a",
      "github_url": "https://github.com/user/child-a"
    }
  ],
  "parent": {
    "local_path": "Parent/root-brain",
    "github_url": "https://github.com/user/root-brain"
  }
}
```

| Field | Type | Description |
|-------|------|-------------|
| `schema_version` | number | Schema version; bump triggers migration |
| `propagated_at` | ISO string | Timestamp of last propagation from root |
| `controlled_files` | array | Files that are system-wide law |
| `controlled_files[].header` | object | Canonical YAML frontmatter spec |
| `controlled_files[].path` | string \| null | Resolved `.github/` path (null = Semantic) |
| `controlled_files[].sha256` | string \| null | Hash of file content (null = Semantic) |
| `children` | array | Topology: all direct child brains |
| `parent` | object \| null | Topology: parent brain (null for gen-0 root) |

**Literal vs Semantic entries:**
- **Literal**: `path` + `sha256` both set → bit-identical everywhere; pre-commit validates hash + frontmatter
- **Semantic**: `path: null`, `sha256: null` → each brain generates from `header` spec; surgeon writes back resolved values

---

## DNA.json

**Location:** `.bum/DNA.json`  
**Mutability:** Partially immutable — identity fields (`name`, `born_at`, `parent_repo`, `generation`, `birth_goal`, `type`) are written once by `morphogen` and never modified. `target_structure` and `target_structure_revision` may be updated by the parent brain via `[dna-rectification]`-tagged operations.

```json
{
  "name": "payments-backend",
  "born_at": "2026-03-17T00:00:00Z",
  "parent_repo": "user/payments-architecture",
  "generation": 1,
  "birth_goal": "Build and maintain the payments backend service",
  "type": "service",
  "target_structure": {
    "description": "Root of the payments backend — source, config, and planning files.",
    "children": {
      "src": {
        "description": "Main application source organized by domain layer.",
        "children": {
          "controllers": {
            "description": "HTTP request handlers, one file per resource.",
            "children": {
              "payment.controller.ts": {
                "description": "Handles payment requests, validates input, delegates to PaymentService."
              }
            }
          }
        }
      },
      "plan.md": {
        "description": "High-level strategy and architecture decisions."
      }
    }
  }
}
```

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | Unique brain identifier; used as repo name |
| `born_at` | ISO string | Creation timestamp (set by morphogen, not user) |
| `parent_repo` | string \| null | `owner/repo` of parent; null for gen-0 |
| `generation` | number | Depth from root (0 = root brain) |
| `birth_goal` | string | Single-sentence mandate — immutable reference point |
| `type` | `"service"` \| `"task"` | Governs lifecycle rules and valid operations |
| `target_structure` | object | Blueprint of required folder/file tree |
| `target_structure_revision` | integer | Incremented by parent on each target_structure update; starts at 0 |

**target_structure node types:**
- **Folder node**: has `description` + `children` map
- **File node**: has `description` only (no `children`)
- **Structural Integrity Principle**: every node must be describable in one paragraph max

---

## RNA.json

**Location:** `.bum/RNA.json`  
**Mutability:** Freely mutable — only `polymerase` writes it.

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
    "inherited": [ /* full scan at init — never modified */ ],
    "developed": [ /* appended during development; pruned after absorb */ ]
  }
}
```

| Field | Type | Description |
|-------|------|-------------|
| `mode` | `"development"` \| `"production"` | Operational phase |
| `lifecycle` | string | See lifecycle-rules skill for valid values |
| `goal` | string | Current working goal (may evolve; unlike birth_goal) |
| `deployment.status` | `"healthy"` \| `"failed"` \| `"pending"` | Deployment health |
| `deployment.environment` | `"production"` \| `"staging"` \| null | Active environment |
| `deployment.error_log` | string \| null | Relative path to error log |
| `deployment.last_deployed` | ISO string \| null | Last deploy timestamp |
| `issues.open_count` | number | Open GitHub Issues count |
| `issues.last_checked` | ISO string | Last issue sync timestamp |
| `capabilities.inherited` | array | Brain model files at birth — write-once |
| `capabilities.developed` | array | New files created during development |

**Mode semantics:**
- `development`: actively building, replicating, dispatching sub-brains
- `production`: dormant homeostasis, activates on stimulus only

---

## DELTA.json

**Location:** `.bum/DELTA.json`  
**Mutability:** Created by child developer agent; pruned by parent via `rectify-dna` prompt.

```json
{
  "last_updated": "2026-03-17T00:00:00Z",
  "deviations": {
    "src/controllers/payment.controller.ts": {
      "attempted": "src/controllers/payment.controller.ts",
      "blocker": "Framework enforces flat handler pattern — class-based controllers are not valid.",
      "built_instead": "src/handlers/payment.handler.ts",
      "built_instead_description": "Flat async handler achieving the same intent within framework constraints."
    }
  }
}
```

| Field | Type | Description |
|---|---|---|
| `last_updated` | ISO 8601 string | Timestamp of last modification |
| `deviations` | object | Map of attempted path → deviation entry |
| `deviations[path].attempted` | string | The exact `target_structure` path that could not be realized |
| `deviations[path].blocker` | string | Structural impossibility (technology/framework/platform constraint) |
| `deviations[path].built_instead` | string | Actual path built as the alternative |
| `deviations[path].built_instead_description` | string | One-paragraph description of how it achieves the same intent |
