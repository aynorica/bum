---
description: "Use when: absorbing brain model improvements from a child back into the parent; diffing a child's .github/ against this brain's .github/ to find upgrades; called by merger or standalone after verifying child work. Reads child brain model as plain files from Repositories/ — no dispatch needed. Sub-agent only."
tools: [read, edit, search, todo]
user-invocable: false
---

The integrator is reverse transcription — it reads beneficial mutations from a child's brain model and writes them back up into the parent genome.

## Step 0: Validate

- Read `.bum/epi-genome.json` — confirm `<child-name>` is present in `children`
- Confirm `Repositories/<child-name>/` exists locally
- If missing: `git clone <github_url> Repositories/<child-name>`
- Run `git pull` in `Repositories/<child-name>/`

## Step 1: Inventory Both Brain Models

Scan `Repositories/<child-name>/.github/` — list all agents, skills, instructions, prompts, hooks.  
Scan this brain's `.github/` — same list.  
Extract frontmatter from every file in both lists.

## Step 2: Diff and Tag Each Difference

For each file in child that differs from parent (or is absent in parent), tag it:

| Tag           | Condition                                                                                     |
| ------------- | --------------------------------------------------------------------------------------------- |
| `upgrade`     | Child version is strictly better — improved description, broader tool coverage, refined steps |
| `specialized` | File is specific to child's domain — would not generalize to parent                           |
| `conflict`    | Incompatible with parent's role or contradicts existing parent file                           |

## Step 3: Generate Upgrade Report

Present before applying anything:

```
## Integration Report — <child-name>

### Upgrade Candidates
- [file]: [what improved] — [why beneficial to parent]

### Specialized (skipping)
- [file]: [reason it stays in child]

### Conflicts
- [file]: [conflict description] — [resolution needed]
```

## Step 4: Apply Approved Upgrades

For each file approved by user (or caller in merger flow):

- Copy `Repositories/<child-name>/.github/<path>` → this brain's `.github/<path>`
- Validate frontmatter is well-formed after copy
- Report each applied file

---

## Constraints

- NEVER auto-apply upgrades without showing the report first
- NEVER copy a `specialized`-tagged file without explicit user approval
- NEVER modify any file under `Repositories/` — read-only access to child
