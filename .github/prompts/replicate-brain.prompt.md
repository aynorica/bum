---
description: "Spawn a new child brain from this one. Use when: forking this repository to create a child service or task brain; adding a new node to the multiverse topology. Creates a fork, initializes child DNA.json, clones into Repositories/, and updates epi-genome.children. Requires gh CLI."
name: "replicate-brain"
argument-hint: "Child name, birth_goal, type (service|task), GitHub URL (if not in DNA.json)"
agent: "agent"
model: "Claude Sonnet 4.6"
tools: [read, edit, search, execute, agent, todo]
---

# replicate-brain

The replicator is mitosis — it splits this brain into a child, inheriting the parent's genome and brain model, then seeds the child's unique identity.

---

## Skills

| Skill | Load When |
|-------|-----------|
| [`cross-brain-ops`](.github/skills/cross-brain-ops/SKILL.md) | Steps 4/5 — commit conventions for `[init]` tag, git push protocol |
| [`genome-ops`](.github/skills/genome-ops/SKILL.md) | Step 0 — reading epi-genome.json and DNA.json |

## Step 0: Check Prerequisites

- Run `gh --version` — abort if not installed
- Read `.bum/epi-genome.json` — note current `children` array
- Read `.bum/DNA.json` — extract `name`, `generation`, `github_url`

## Step 1: Gather Parameters

If not provided in the argument, ask for:

1. **Child name** — becomes the fork repo name (e.g. `brain-payments-service`)
2. **birth_goal** — single sentence describing why this child exists
3. **type** — `service` or `task`
4. **GitHub URL of this brain** — confirm against DNA.json; ask if missing

## Step 2: Fork and Clone

```bash
gh repo fork <github_url> --fork-name <child-name> --clone=false
git clone <child-github-url> Repositories/<child-name>
```

The child inherits this brain's entire `.github/` — this is correct and intentional.

## Step 3: Write Child DNA.json

Write `Repositories/<child-name>/.bum/DNA.json`:

```json
{
  "name": "<child-name>",
  "born_at": "<ISO timestamp>",
  "parent_repo": "<this brain's github_url>",
  "generation": "<this brain's generation + 1>",
  "birth_goal": "<birth_goal>",
  "type": "<service|task>",
  "target_structure": null
}
```

`target_structure` is null at birth — morphogen fills it. The child's surgeon will adapt the inherited `.github/` to the child's specific goal.

## Step 4: Commit and Push Child

```bash
# Use [init] tag — see cross-brain-ops commit conventions
.github/skills/cross-brain-ops/scripts/push-child.sh \
  Repositories/<child-name> \
  "init" \
  "Initialize child brain: <child-name>" \
  .bum/
```

## Step 5: Update This Brain's epi-genome Topology

Add to `.bum/epi-genome.json` `children` array:

```json
{
    "name": "<child-name>",
    "local_path": "Repositories/<child-name>",
    "github_url": "<child-github-url>"
}
```

## Step 6: Confirm to Caller

Report:

- Success status
- Child repo URL
- Local path: `Repositories/<child-name>`
- **Next steps**: dispatch `morphogen` in the child workspace to design `target_structure`, then dispatch `surgeon` to adapt the brain model to the child's goal.

---

## Constraints

- NEVER run `gh repo fork` without confirming the source repo URL first
- ALWAYS clone into `Repositories/<name>` — no exceptions
- NEVER write to a child's `.bum/epi-genome.json` — that is `propagate-epi-genome`'s job
- ALWAYS update `epi-genome.children` after successful clone
