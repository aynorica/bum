---
name: target-structure-ops
description: "Use when: designing or validating a target_structure blueprint; building a gap map of missing paths; running description-conformance checks; applying the Structural Integrity Principle. Reference this skill instead of re-explaining schemas and algorithms."
---

# target-structure-ops

Centralized procedures for `target_structure` design (morphogen), gap-filling (developer), and extension mapping (expander). Load this skill whenever working with the blueprint layer of a BUM brain.

## When to Use

- Designing `target_structure` in morphogen (Step 2A/2B/3)
- Building a gap map of missing paths (developer Step 1)
- Running description-conformance checks (developer Step 3, expander Step 3)
- Checking production-ready status (expander Step 0, developer Step 3)

## How to Use This Skill

1. **Designing or reviewing a target_structure node?** → Apply [Structural Integrity Principle](#structural-integrity-principle)
2. **Building a gap map?** → Run `scripts/gap-map.sh` or follow the [Gap Map Algorithm](#gap-map-algorithm)
3. **Checking conformance?** → Run `scripts/conformance-check.sh` or follow [Description-Conformance Check](#description-conformance-check)
4. **Full schema reference?** → See [references/schema.md](./references/schema.md)

---

## Structural Integrity Principle

**Rule:** Every node in `target_structure` must be describable in **one paragraph (3–5 sentences max)** without losing meaningful richness. If it cannot — the node has too much responsibility and must be split.

This is an **architectural constraint**, not a style preference. A node requiring two paragraphs conflates two distinct concerns.

### Violation Examples

❌ **Too broad (split required):**
> "Contains all source code including controllers, services, domain models, utility functions, database migration scripts, background job processors, and test fixtures."

✅ **Correctly scoped:**
> "HTTP request handlers for the payments API, one file per resource. Each controller validates input and delegates to the corresponding service layer."

### Applying the Principle

When designing a node:
1. Write the description in one paragraph
2. If you need a second paragraph to capture the full responsibility — STOP and split
3. Propose sibling nodes or demote one concern to a child node
4. Never silently compress a complex node into a vague summary

---

## Gap Map Algorithm

A gap map is the list of all `target_structure` paths that do not yet exist on disk.

### Traversal Rules

- A node with a `children` key is a **folder**
- A node without `children` is a **file**
- Paths are constructed by concatenating parent keys with `/`

### Algorithm (pseudocode)

```
function buildGapMap(node, currentPath):
  fullPath = currentPath + "/" + nodeName
  if node has "children":
    if fullPath not exists on disk: add to gapList (type: folder)
    for each child in node.children:
      buildGapMap(child, fullPath)
  else:
    if fullPath not exists on disk: add to gapList (type: file)
  return gapList

# Sort: parent folders always before their children (dependency order)
sort gapList so folderA appears before folderA/fileB
```

### Using the Script

```bash
# From repo root — reads DNA.json, checks disk, outputs missing paths
./gap-map.sh
# Output format: "<type>  <path>"
# folder  src/controllers
# file    src/controllers/payment.controller.ts
```

Run `scripts/gap-map.sh` — no arguments needed; reads `.bum/DNA.json` automatically.

---

## Description-Conformance Check

A file "conforms" when its on-disk content actually implements what its `target_structure` description promises.

### Procedure

For each file node in `target_structure`:
1. Read the file's current content from disk
2. Read its `description` from `target_structure`
3. Ask: does this file do what the description requires?
4. If not — fix the file, then re-check

### Using the Script

```bash
# Checks all target_structure files; outputs pass/fail per file
./conformance-check.sh
# Output format: "[PASS|FAIL]  <path>  <description-excerpt>"
# PASS  src/controllers/payment.controller.ts  "Handles payment requests..."
# FAIL  src/services/payment.service.ts  "Delegates to repository..."
```

### Production-Readiness Check

The target_structure is fully expressed when:
1. `scripts/gap-map.sh` outputs nothing (all paths exist on disk)
2. `scripts/conformance-check.sh` shows all `PASS` (all files conform)

Both conditions must hold simultaneously.

