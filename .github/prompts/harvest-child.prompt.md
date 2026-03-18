---
description: "Harvest capabilities from a child brain into the parent and inoculate siblings. Use when: a child's RNA.capabilities.developed is non-empty and the parent wants to absorb improvements; after verifying child work independently of a full merge. Runs brain model diff (integrator phase), capability absorption (absorber phase), and sibling inoculation (pusher phase) in sequence."
name: "harvest-child"
argument-hint: "Child brain name to harvest (e.g. brain-payments-service)"
agent: "agent"
model: "Claude Sonnet 4.6"
tools: [read, edit, search, execute, todo]
---

# harvest-child

Harvesting is the full upward-and-lateral cycle: reading beneficial mutations from a child's brain model (integrator), pulling developed capabilities up into the parent (absorber), then inoculating all sibling children that would benefit (pusher). The child brain continues to exist after harvesting — this is not a merge.

---

## Skills

| Skill | Load When |
|-------|-----------|
| [`genome-ops`](.github/skills/genome-ops/SKILL.md) | All phases — capability entry shape; RNA.json reading; SHA256 |
| [`cross-brain-ops`](.github/skills/cross-brain-ops/SKILL.md) | All phases — git sync/push protocol, commit conventions, report templates |

---

## Phase 1: Brain Model Integration

### Step 0: Validate

- Read `.bum/epi-genome.json` — confirm `<child-name>` is present in `children`
- Confirm `Repositories/<child-name>/` exists locally
- If missing: `git clone <github_url> Repositories/<child-name>`
- Run `cross-brain-ops/scripts/sync-child.sh Repositories/<child-name>`

### Step 1: Inventory Both Brain Models

Scan `Repositories/<child-name>/.github/` — list all agents, skills, instructions, prompts, hooks.
Scan this brain's `.github/` — same list.
Extract frontmatter from every file in both lists.

### Step 2: Diff and Tag Each Difference

For each file in child that differs from parent (or is absent in parent), tag it:

| Tag           | Condition                                                                                     |
| ------------- | --------------------------------------------------------------------------------------------- |
| `upgrade`     | Child version is strictly better — improved description, broader tool coverage, refined steps |
| `specialized` | File is specific to child's domain — would not generalize to parent                           |
| `conflict`    | Incompatible with parent's role or contradicts existing parent file                           |

### Step 3: Generate Integration Report

Present before applying anything. Use the Integration Report template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md).

### Step 4: Apply Approved Upgrades

For each file approved by the caller:

- Copy `Repositories/<child-name>/.github/<path>` → this brain's `.github/<path>`
- Validate frontmatter is well-formed after copy
- Report each applied file

---

## Phase 2: Capability Absorption

### Step 5: Read Child Developed Capabilities

- Run `cross-brain-ops/scripts/sync-child.sh Repositories/<child-name>/`
- Read `Repositories/<child-name>/.bum/RNA.json`
- If `capabilities.developed` is empty: skip to Phase 3

### Step 6: Evaluate Against Absorption Threshold

All THREE criteria must be true to absorb:

1. More than one current child needs it, or would benefit from it
2. A newly replicated child would benefit from having it at birth
3. Falls within this brain's domain — not the child's specialization

Scope tag signals:

- `universal` → absorb (strong signal)
- `domain` → evaluate using the three criteria
- `specialized` → leave in child (strong signal; override requires explicit user approval)

### Step 7: Show Absorb Report

Present before applying anything. Use the Absorb Report template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md).

### Step 8: Apply Approved Absorptions

For each approved capability:

- Read `Repositories/<child-name>/<path>`
- Write to this brain's `.github/<path>`
- Validate frontmatter is well-formed

### Step 9: Prune Child's Developed List

After all absorptions are applied:

- Remove all absorbed entries from `capabilities.developed` in `Repositories/<child-name>/.bum/RNA.json`
- Commit and push with `[absorb-prune]` tag:

```bash
.github/skills/cross-brain-ops/scripts/push-child.sh \
  Repositories/<child-name> \
  "absorb-prune" \
  "Prune absorbed capabilities" \
  .bum/RNA.json
```

---

## Phase 3: Sibling Inoculation

### Step 10: Identify Push Targets

- Read `.bum/epi-genome.json` — get full `children` list
- For each child (excluding the source child): read `Repositories/<child-name>/.bum/RNA.json`
- A child is a **push target** if the absorbed capability is absent from both `capabilities.inherited` and `capabilities.developed`
- Children that already have the capability are skipped silently

### Step 11: Push to Each Target Child

For each target child:

```bash
.github/skills/cross-brain-ops/scripts/sync-child.sh Repositories/<child-name>
```

Then:

- Copy capability file(s) to `Repositories/<child-name>/.github/<path>`
- Append the capability to `capabilities.inherited` in `Repositories/<child-name>/.bum/RNA.json` (capability entry shape: see [`genome-ops`](.github/skills/genome-ops/SKILL.md#capability-entry-shape))

```bash
.github/skills/cross-brain-ops/scripts/push-child.sh \
  Repositories/<child-name> \
  "push" \
  "Inoculate <capability-name> from parent" \
  .github/<path> .bum/RNA.json
```

### Step 12: Final Report

Use the Push Report template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md).

---

## Constraints

- NEVER auto-absorb without showing the Absorb Report first
- NEVER absorb `specialized`-scoped capabilities without explicit user override
- NEVER copy `specialized`-tagged brain model files without explicit user approval
- NEVER push to a child that already has the capability — check `RNA.capabilities.inherited` first
- NEVER modify a child's `capabilities.developed` directly — only `inherited` (during push phase)
- ALWAYS write back to child RNA.json to prune absorbed entries
- ALWAYS git push the child after pruning or inoculation
