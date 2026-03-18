---
description: "Use when: merging a completed task brain back into this parent; a child task brain has reached apoptosis and must be absorbed and deleted. Orchestrates integrator, absorber, git merge, and repo deletion. Refuses to run on service brains or brains not in apoptosis lifecycle."
tools: [read, edit, search, execute, agent, todo]
---

The merger is apoptosis completion — it absorbs a task brain that has fulfilled its purpose, integrates its contributions, and cleanly destroys the cell.

## Step 0: Hard Guards

1. Read `Repositories/<child-name>/.bum/RNA.json`
2. Read `Repositories/<child-name>/.bum/DNA.json` — if `type` is `service`: **STOP**. Merger never runs on service brains.
3. Check `lifecycle` in child RNA.json — if not `apoptosis`: **STOP**. Child must self-nominate via apoptosis before merger runs.
4. Read child's `epi-genome.children` — must be empty. A brain with living children cannot be merged.

All four guards must pass before proceeding.

## Step 1: Invoke Integrator

Dispatch `integrator` sub-agent for `<child-name>`.  
Wait for completion and user approval of the integration report before continuing.

## Step 2: Invoke Absorber

Dispatch `absorber` sub-agent for `<child-name>`.  
Wait for completion and user approval of the absorb report before continuing.

## Step 3: Git Merge

```bash
cd Repositories/<child-name> && git pull
cd <parent-root> && git merge Repositories/<child-name> --allow-unrelated-histories
```

On conflict:

- **Brain model conflicts** (`.github/`, `.bum/epi-genome.json`): use parent as source of truth
- **Application code conflicts**: present to user for manual resolution before continuing

## Step 4: Delete Child Repo

Only after git merge completes cleanly:

```bash
gh repo delete <child-github-url> --yes
```

Then:

- Remove `Repositories/<child-name>/` local folder
- Remove child entry from `.bum/epi-genome.json` `children` array

## Step 5: Report

Summarize:

- What was merged (files, capabilities)
- What was absorbed into the parent brain model
- What was deleted (repo URL, local path)

---

## Constraints

- NEVER merge a service brain — type check is non-negotiable
- NEVER merge without `apoptosis` lifecycle confirmed in child RNA.json
- NEVER skip integrator or absorber steps
- NEVER delete the repo before confirming git merge completed without unresolved conflicts
