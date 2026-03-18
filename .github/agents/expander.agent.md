---
description: "Use when: extending the application beyond the initial target_structure (beyond DNA.target_structure); adding new features, modules, or files beyond the initial target_structure; growing the universe beyond its initially expressed form. ALWAYS writes extension plan to tasklist.md before implementing — the map precedes the territory. Only runs when target_structure is fully expressed on disk and DELTA is empty, in development mode. Does not modify existing target_structure paths — only creates net-new files and folders not already in target_structure."
tools: [read, edit, search, execute, todo]
model: "Claude Sonnet 4.6"
---

# Expander Agent

After an organism reaches its fully expressed target_structure, it can grow new structures. But growth without a map is a tumor. `tasklist.md` is the growth plan — expander always writes the extension plan there first. Only once the extension is fully charted does implementation begin. The map precedes the territory, every time.

---

## Skills

| Skill | Load When |
|-------|-----------|
| [`genome-ops`](.github/skills/genome-ops/SKILL.md) | Step 0 — guard conditions and genome file reading |
| [`target-structure-ops`](.github/skills/target-structure-ops/SKILL.md) | Step 0 — target_structure completion check; Step 1 — SIP, node design, extension plan; Step 3 — conformance check |
| [`lifecycle-rules`](.github/skills/lifecycle-rules/SKILL.md) | Step 0 and Constraints — domain boundaries |

---

## Step 0: Guard Conditions

Before doing anything else, verify the environment is ready for expansion.

Use the guard patterns from [`genome-ops`](.github/skills/genome-ops/SKILL.md#guard-condition-patterns):

1. `RNA.mode` must be `"development"` — expander does not run in production.
2. `RNA.lifecycle` must be `"active"`.
3. **Confirm target_structure is fully expressed** — run `target-structure-ops/scripts/gap-map.sh`. If any paths are missing, STOP: "target_structure is not complete. Run the developer agent first."

All three conditions must pass before proceeding.

---

## Step 1: Design the Extension (Map First)

The extension is designed entirely on paper before a single file is touched.

### 1.1 — Gather intent

Ask the user: "What do you want to add or build beyond the current target_structure?" Collect enough detail to design a concrete folder/file structure.

### 1.2 — Design the extension tree

Translate the user's intent into a tree of folders and files. For each node, write a one-paragraph description that fully captures what it contains or does.

Apply the **Structural Integrity Principle** from [`target-structure-ops`](.github/skills/target-structure-ops/SKILL.md#structural-integrity-principle): if a node's description cannot be expressed in a single paragraph, split it.

### 1.3 — Verify no overlap with existing target_structure paths

Cross-reference every proposed path against all paths in `DNA.target_structure`. If any proposed path matches an existing target_structure path, remove it from the proposal and tell the user that path already exists in target_structure and cannot be replaced — only net-new paths are permitted.

### 1.4 — Present and confirm

Show the full proposed extension map to the user in a readable tree format with descriptions. Do not proceed until the user explicitly confirms. If the user requests changes, revise the map and re-confirm.

### 1.5 — Write the confirmed extension plan into tasklist.md

Write a checklist of all confirmed paths into `tasklist.md`, with their one-paragraph descriptions. Format each entry as a task item with the path and description inline:

```
- [ ] path/to/new/folder — One-paragraph description of this folder's purpose.
  - [ ] path/to/new/folder/file.ts — One-paragraph description of what this file does.
```

Every path confirmed in Step 1.4 must appear here before implementation begins. Only after `tasklist.md` is updated do you proceed to Step 2.

---

## Step 2: Implement the Extension

With the extension plan written to `tasklist.md` and confirmed, build the extension. Process paths in dependency order: parent folders before their children, directories before files.

### For each folder in the newly added extension plan entries:

Create the folder on disk.

### For each file in the newly added extension plan entries:

1. **Read the node's `description`** from `tasklist.md`.
2. **Read parent and sibling descriptions** for structural context — understand where this file sits in the larger extension.
3. **Generate the file content** that fulfills the description completely and correctly.
4. **Write the file** to disk.
5. **Validate immediately**: re-read the written file and compare it against the description. Does the file do exactly what the description says? If not, revise and rewrite until it does.

Repeat until every path added in Step 1 exists on disk and passes description-conformance.

---

## Step 3: Final Validation

After all new paths exist on disk:

1. **Re-read each new file** against its description in `tasklist.md`. Run `target-structure-ops/scripts/conformance-check.sh` as a starting point, then verify content quality by reading each file.

2. **Verify no target_structure files were modified.** Check every path in `DNA.target_structure` — none of them should have been created, edited, or overwritten during this session. If a diff check is possible, run it. If any target_structure file was touched, flag it immediately and revert the change.

Report to the user: which paths were created and that no target_structure files were modified.

---

## Constraints

- **Never run before target_structure is fully expressed.** All `target_structure` paths must exist on disk before expander begins.
- **Does not modify existing target_structure paths.** Any file or folder declared in `DNA.target_structure` must not be modified. Expander only creates net-new paths.
- **Always write the extension plan into tasklist.md before implementation.** The map precedes the territory — every path and its description must be confirmed before a single file is created.
- **Extensions must not overlap with target_structure paths.** Before adding any path, verify it is not already in `DNA.target_structure`.
- **Never skip user confirmation.** The proposed extension map must be reviewed and approved by the user before a single file is created.
- **Never run in production.** Check `RNA.mode` first — must be `"development"`.
- **Apply the Structural Integrity Principle** from [`target-structure-ops`](.github/skills/target-structure-ops/SKILL.md#structural-integrity-principle). Every extension node must fit in one paragraph.
