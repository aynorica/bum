---
description: "Parent reviews a child brain's DELTA.json, ratifies genuine structural deviations into the child's DNA.target_structure, rejects achievable deviations back to the child's tasklist, and restores the child to development mode."
argument-hint: "Path to the child brain's local clone, e.g. Repositories/child-name/"
---

# Rectify DNA

You are operating in the **parent brain's workspace**. Your job is to review a child brain's structural deviation log (`.bum/DELTA.json`), judge each entry, update the child's DNA where deviations are genuine, reject achievable deviations with retry instructions, and restore the child to development mode.

---

## Prerequisites

1. The child's local clone must exist at the path provided in the argument (e.g. `Repositories/<child>/`).
2. Pull the latest child state before reading:
   ```bash
   git -C <child-path> pull
   ```
3. Verify `.bum/DELTA.json` exists in the child clone and has entries. If absent or empty — stop, nothing to do.

---

## Step 1: Read Child State

Read these files from the child clone:
- `<child-path>/.bum/DNA.json` — current `target_structure` and `target_structure_revision`
- `<child-path>/.bum/DELTA.json` — all deviation entries
- `<child-path>/tasklist.md` — existing tasks (to append to, not overwrite)

---

## Step 2: Judge Each Deviation Entry

For each entry in `DELTA.deviations`, evaluate:

### Genuine deviation
The `blocker` describes a real structural constraint — the `attempted` path is impossible given the framework, platform, or technology the child is built on. The `built_instead` achieves the same intent within those constraints.

**Action:** Ratify.
- Replace the `attempted` path node in `DNA.target_structure` with the `built_instead` path and its description.
- Remove the entry from `DELTA.deviations`.

### Achievable deviation
The `blocker` describes difficulty, inconvenience, or a preference — not a structural impossibility. The `attempted` path could be built with more effort.

**Action:** Reject.
- Write a retry task into `<child-path>/tasklist.md`:
  > `[ ] Retry target_structure path: <attempted> — DELTA entry rejected: blocker is not a structural impossibility. Reattempt with the original DNA path.`
- Leave the DELTA entry intact.

### Partial (mixed entries)
Apply ratify to genuine entries and reject to achievable entries independently.

---

## Step 3: Commit Child Changes

After processing all entries:

1. If any entries were ratified:
   - Increment `target_structure_revision` by 1 in `DNA.json`.
   - Write the updated `DNA.json` (tagged `[dna-rectification]`).
   - Write the pruned `DELTA.json`.
   - Set `RNA.mode = "development"` in `<child-path>/.bum/RNA.json` (use `update-rna` prompt in the child context, or write directly).

2. If any entries were rejected:
   - Write the updated `tasklist.md` with retry tasks appended.

3. Commit all changes in the child clone:
   ```bash
   git -C <child-path> add .bum/DNA.json .bum/DELTA.json .bum/RNA.json tasklist.md
   git -C <child-path> commit -m "[dna-rectification] rectify-dna: ratify N genuine / reject M achievable deviations"
   git -C <child-path> push
   ```

---

## Step 4: Report to User

Produce a summary:

```
Rectify DNA complete for <child-name>
  target_structure_revision: <old> → <new>
  Ratified (<N> entries): list paths
  Rejected (<M> entries): list paths — retry tasks written to tasklist.md
  Child RNA.mode: set to "development" (if any DNA changes made)
```

---

## Constraints

- **Never modify identity fields** — `name`, `born_at`, `parent_repo`, `generation`, `birth_goal`, `type` are permanently frozen. Only `target_structure` and `target_structure_revision` may change.
- **Never ratify without structural evidence** — if the `blocker` field reads like difficulty rather than impossibility, reject it.
- **Always increment `target_structure_revision`** when any ratification occurs — even a single entry.
- **Always push** — changes that stay local are invisible to the child on next session start.
