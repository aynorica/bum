---
name: genome-ops
description: "Use when: reading or validating .bum/ genome files (DNA, RNA, epi-genome, DELTA); checking guard conditions (mode, lifecycle, file existence); inferring controlled file type from header fields; computing SHA256 hashes; understanding capability entry shape. Reference this skill instead of re-explaining genome schemas."
---

# genome-ops

Centralized reference for all `.bum/` genome file schemas, guard patterns, and utilities. Load this skill whenever you need to read genome state, validate preconditions, infer file types, or compute hashes.

## When to Use

- About to read `.bum/epi-genome.json`, `.bum/DNA.json`, or `.bum/RNA.json`
- About to read or write `.bum/DELTA.json`
- Implementing a "Step 0: Guard Conditions" block
- Inferring the `.github/` path for a controlled file from its header
- Computing SHA256 of a brain model file
- Understanding the shape of a capability entry in `RNA.capabilities`

## How to Use This Skill

At any step where you need genome data or guard logic, reference this skill instead of re-deriving schemas:

1. **To check guard conditions** — see [Guard Condition Patterns](#guard-condition-patterns) below
2. **To infer a file's type/path from header** — see [Controlled File Type Inference](#controlled-file-type-inference) or run `scripts/infer-type.sh`
3. **To compute SHA256** — run `scripts/compute-hash.sh <filepath>`
4. **To understand any genome schema** — see [references/schema.md](./references/schema.md)

---

## Guard Condition Patterns

These patterns are reused across agents. Implement them in Step 0 of any agent that needs them.

### Check RNA Mode
```bash
mode=$(jq -r '.mode' .bum/RNA.json)
if [ "$mode" != "development" ]; then
  echo "ERROR: This agent only runs in development mode. Current mode: $mode"
  exit 1
fi
```

### Check Lifecycle
```bash
lifecycle=$(jq -r '.lifecycle' .bum/RNA.json)
if [ "$lifecycle" != "active" ]; then
  echo "ERROR: Brain lifecycle is '$lifecycle'. Must be 'active' to proceed."
  exit 1
fi
```

### Check File Existence
```bash
for f in .bum/DNA.json .bum/RNA.json .bum/epi-genome.json; do
  [ -f "$f" ] || { echo "ERROR: Missing required genome file: $f"; exit 1; }
done
# DELTA.json is optional — check before reading
[ -f ".bum/DELTA.json" ] && echo "DELTA: open deviations present" || echo "DELTA: clean"
```

### Standard Step 0 (development agents)
```
1. Read .bum/RNA.json — verify mode = "development"
2. Read .bum/DNA.json — verify target_structure is non-empty
3. Check lifecycle in RNA.json = "active"
4. Check .bum/DELTA.json — if it exists and has entries, note open deviations for production-readiness assessment.
All three checks must pass before proceeding.
```

---

## Controlled File Type Inference

Given a controlled_files entry, infer the `.github/` path using these rules (first match wins):

| Header field present | File type | Target path |
|---------------------|-----------|-------------|
| `tools` | Agent | `.github/agents/<name>.agent.md` |
| `applyTo` | Instructions | `.github/instructions/<name>.instructions.md` |
| `argument-hint` | Prompt | `.github/prompts/<name>.prompt.md` |
| _(none of the above)_ | Skill | `.github/skills/<name>/SKILL.md` |

Run `scripts/infer-type.sh` for automated inference:
```bash
./infer-type.sh '{"name":"brain-architect","description":"...","tools":["read"]}'
# → agent  .github/agents/brain-architect.agent.md
```

---

## Capability Entry Shape

Every entry in `RNA.capabilities.inherited` and `RNA.capabilities.developed` uses this shape:

```json
{
  "header": {
    "name": "rate-limiter",
    "description": "...",
    "tools": ["read", "edit"]
  },
  "path": ".github/agents/rate-limiter.agent.md",
  "sha256": "abc123def456...",
  "created_at": "2026-03-17T00:00:00Z"
}
```

- `inherited` entries: written once at brain initialization, never modified
- `developed` entries: appended during development, pruned after parent absorb; include `created_at`
- `scope` field (on developed entries): `universal` | `domain` | `specialized` — signals absorb eligibility

---

## DELTA.json Schema

`.bum/DELTA.json` tracks structural deviations from `DNA.target_structure` raised by the child during development.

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

**Lifecycle:**
- Created by the child's developer agent when a structural blocker is encountered
- Pruned by the parent after running the `rectify-dna` prompt
- Production-readiness is blocked while any entries remain

**Guard check:**
```bash
if [ -f ".bum/DELTA.json" ]; then
  count=$(jq '.deviations | length' .bum/DELTA.json)
  if [ "$count" -gt 0 ]; then
    echo "BLOCKED: $count open DELTA deviation(s) — run rectify-dna prompt before production"
  fi
fi
```

---

## SHA256 Computation

Run `scripts/compute-hash.sh <filepath>`:
```bash
./compute-hash.sh .github/agents/brain-architect.agent.md
# → 3a7f2c1b...
```

Or inline: `sha256sum <file> | cut -d' ' -f1`

---

## Full Schema Reference

See [references/schema.md](./references/schema.md) for the complete field-by-field schema of all genome files (DNA, RNA, epi-genome, DELTA). Note: `references/schema.md` should also be updated to include the DELTA.json schema.
