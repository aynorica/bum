---
description: "Merge a completed task brain back into this parent. Use when: a child task brain has reached apoptosis and must be absorbed and deleted. Runs integration, capability absorption, git merge, and repo deletion in sequence. Refuses to run on service brains or brains not in apoptosis lifecycle."
name: "merge-brain"
argument-hint: "Child task brain name to merge (must have lifecycle: apoptosis in RNA.json)"
agent: "agent"
model: "Claude Sonnet 4.6"
tools: [read, edit, search, execute, todo]
---

# merge-brain

The merger is apoptosis completion — it absorbs a task brain that has fulfilled its purpose, integrates its contributions, and cleanly destroys the cell.

---

## Skills

| Skill | Load When |
|-------|-----------|
| [`cross-brain-ops`](.github/skills/cross-brain-ops/SKILL.md) | Steps 3-5 — git merge, commit conventions, merge summary report |
| [`genome-ops`](.github/skills/genome-ops/SKILL.md) | Step 0 — reading RNA.json lifecycle and DNA.json type |
| [`lifecycle-rules`](.github/skills/lifecycle-rules/SKILL.md) | Step 0 — lifecycle validation (`apoptosis` only for task brains) |

---

## Step 0: Hard Guards

1. Read `Repositories/<child-name>/.bum/RNA.json`
2. Read `Repositories/<child-name>/.bum/DNA.json` — if `type` is `service`: **STOP**. Merger never runs on service brains.
3. Check `lifecycle` in child RNA.json — if not `apoptosis`: **STOP**. Child must self-nominate via apoptosis before merger runs.
4. Read child's `epi-genome.children` — must be empty. A brain with living children cannot be merged.

All four guards must pass before proceeding.

---

## Step 1: Brain Model Integration

Sync child first:

```bash
.github/skills/cross-brain-ops/scripts/sync-child.sh Repositories/<child-name>
```

Scan `Repositories/<child-name>/.github/` and this brain's `.github/`. Extract frontmatter from every file in both. Diff and tag each difference:

| Tag           | Condition                                                                                     |
| ------------- | --------------------------------------------------------------------------------------------- |
| `upgrade`     | Child version is strictly better — improved description, broader tool coverage, refined steps |
| `specialized` | File is specific to child's domain — would not generalize to parent                           |
| `conflict`    | Incompatible with parent's role or contradicts existing parent file                           |

Present the Integration Report (use template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md)). Wait for caller approval before continuing.

For each approved `upgrade`-tagged file:

- Copy `Repositories/<child-name>/.github/<path>` → this brain's `.github/<path>`
- Validate frontmatter is well-formed after copy

---

## Step 2: Capability Absorption

Read `Repositories/<child-name>/.bum/RNA.json`. Evaluate each entry in `capabilities.developed` against the absorption threshold:

1. More than one current child needs it, or would benefit
2. A newly replicated child would benefit at birth
3. Falls within this brain's domain

Scope tag signals:

- `universal` → absorb (strong signal)
- `domain` → evaluate using the three criteria
- `specialized` → leave or skip (override requires explicit caller approval)

Present the Absorb Report (use template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md)) before applying.

For each approved capability:

- Read `Repositories/<child-name>/<path>`
- Write to this brain's `.github/<path>`
- Validate frontmatter is well-formed

After all absorptions, prune the child's RNA and push:

```bash
# Remove absorbed entries from capabilities.developed in child RNA.json, then:
.github/skills/cross-brain-ops/scripts/push-child.sh \
  Repositories/<child-name> \
  "absorb-prune" \
  "Prune absorbed capabilities before merge" \
  .bum/RNA.json
```

---

## Step 3: Git Merge

Sync child first, then merge (see [`lifecycle-rules`](.github/skills/lifecycle-rules/SKILL.md) for conflict resolution authority: epi-genome.json wins):

```bash
cd Repositories/<child-name> && git pull
cd <parent-root> && git merge Repositories/<child-name> --allow-unrelated-histories
```

On conflict:

- **Brain model conflicts** (`.github/`, `.bum/epi-genome.json`): use parent as source of truth
- **Application code conflicts**: present to caller for manual resolution before continuing

---

## Step 4: Delete Child Repo

Only after git merge completes cleanly:

```bash
gh repo delete <child-github-url> --yes
```

Then:

- Remove `Repositories/<child-name>/` local folder
- Remove child entry from `.bum/epi-genome.json` `children` array

---

## Step 5: Report

Use the Merge Summary template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md).

---

## Constraints

- NEVER merge a service brain — type check is non-negotiable
- NEVER merge without `apoptosis` lifecycle confirmed in child RNA.json
- NEVER skip integration or absorption steps
- NEVER delete the repo before confirming git merge completed without unresolved conflicts
