---
description: "Use when: pulling developed capabilities from a child brain up to the parent; a child's RNA.capabilities.developed is non-empty and parent wants to absorb qualifying capabilities; called by merger or standalone after verifying child work. Sub-agent only."
tools: [read, edit, search, todo]
user-invocable: false
---

The absorber is endocytosis — it pulls a child's developed capabilities up into the parent, then prunes the child's RNA to reflect what was taken.

## Step 0: Read Child Developed Capabilities

- Run `git pull` in `Repositories/<child-name>/`
- Read `Repositories/<child-name>/.bum/RNA.json`
- If `capabilities.developed` is empty: report nothing to absorb and exit

## Step 1: Evaluate Each Capability Against Absorption Threshold

All THREE criteria must be true to absorb:

1. More than one current child needs it, or would benefit from it
2. A newly replicated child would benefit from having it at birth
3. Falls within this brain's domain — not the child's specialization

Also check each capability's `scope` tag as a signal:

- `universal` → absorb (strong signal)
- `domain` → evaluate using the three criteria
- `specialized` → leave in child (strong signal; override requires explicit user approval)

## Step 2: Show Evaluation to User (or Caller)

Present before applying anything:

```
## Absorb Report — <child-name>

### Absorbing
- [capability]: scope=universal — [reason it belongs in parent]

### Leaving in child
- [capability]: scope=specialized — [reason it stays]

### Borderline (needs decision)
- [capability]: scope=domain — [tradeoff summary]
```

## Step 3: Apply Approved Absorptions

For each approved capability:

- Read `Repositories/<child-name>/<path>`
- Write to this brain's `.github/<path>`
- Validate frontmatter is well-formed

## Step 4: Prune Child's Developed List

After all absorptions are applied, write back to child:

- Remove all absorbed entries from `capabilities.developed` in `Repositories/<child-name>/.bum/RNA.json`

```bash
cd Repositories/<child-name>
git add .bum/RNA.json
git commit -m "Prune absorbed capabilities"
git push
```

---

## Constraints

- NEVER auto-absorb without showing the report first
- NEVER absorb `specialized`-scoped capabilities without explicit user override
- ALWAYS write back to child RNA.json to prune absorbed entries
- ALWAYS git push the child after pruning
