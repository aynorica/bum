---
description: "Propagate epi-genome controlled file updates to all child brains, or rebuild epi-genome.json from current .github/ state (gen-0 only). Use when: pushing a new or updated controlled_file entry out to the entire multiverse subtree; syncing all children's .bum/epi-genome.json to match the root's; rebuilding the root epi-genome after brain model changes. Commits use [epi-propagation] tag — the only whitelisted way to overwrite controlled files."
name: "propagate-epi-genome"
argument-hint: "Propagate to children (optional: child name) | rebuild (gen-0: rebuild epi-genome from current .github/ state)"
agent: "agent"
model: "Claude Sonnet 4.6"
tools: [read, edit, search, execute, todo]
---

# propagate-epi-genome

The propagator is epigenetic signaling — it broadcasts the parent's controlled instructions to every child in the multiverse, ensuring the genome remains coherent across generations.

---

## Skills

| Skill | Load When |
|-------|-----------|
| [`cross-brain-ops`](.github/skills/cross-brain-ops/SKILL.md) | All steps — git sync/push protocol, commit conventions, propagation report |
| [`genome-ops`](.github/skills/genome-ops/SKILL.md) | Step 0 — reading epi-genome.json; Step 1c — SHA256 verification |

## Step 0: Guard

- Confirm this brain is the intended source of propagation (it holds the updated epi-genome)
- Read `.bum/epi-genome.json` — extract `controlled_files` list and `children` array
- If the argument contains "rebuild" AND `.bum/DNA.json` shows `generation: 0` and `parent_repo: null`: proceed to Step 0b (gen-0 rebuild mode)
- If `children` is empty AND not in rebuild mode: nothing to propagate, report and exit
- If a specific child name was provided in the argument, propagate only to that child

## Step 0b: Gen-0 Rebuild Mode

If the argument contains "rebuild" AND `.bum/DNA.json` shows `generation: 0` and `parent_repo: null`:

### Scan `.github/` for all brain model files

Walk the `.github/` directory tree. For every file found:

1. **Compute SHA256** using `genome-ops` scripts:
   ```bash
   .github/skills/genome-ops/scripts/compute-hash.sh <filepath>
   ```

2. **Extract header from frontmatter** (for `.md` files with YAML frontmatter):
   - For agents (`.agent.md`): extract `description`, `tools` from frontmatter
   - For prompts (`.prompt.md`): extract `description`, `name`, `argument-hint`, `agent`, `tools` from frontmatter
   - For instructions (`.instructions.md`): extract `description`, `applyTo` from frontmatter
   - For skills (`SKILL.md`): extract `name`, `description` from frontmatter
   - For non-frontmatter files (hooks JSON, shell scripts, reference docs): use `{"description": "<relative-path>"}` as the header

3. **Build the controlled_files array** — one entry per file:
   ```json
   {
     "header": { "<extracted-header-fields>": "..." },
     "path": "<relative-path-from-repo-root>",
     "sha256": "<computed-hash>"
   }
   ```

### Write the rebuilt epi-genome

Write `.bum/epi-genome.json` with the `[epi-propagation]` tag:
```json
{
  "schema_version": 1,
  "propagated_at": "<current-ISO-timestamp>",
  "controlled_files": [ "<all-entries-from-scan>" ],
  "children": "<preserve-existing-children-array>",
  "parent": null
}
```

**Important**: Preserve the existing `children` array from the current epi-genome.json (if it exists). Only rebuild `controlled_files` and update `propagated_at`.

After writing, report the rebuild summary:
- Total files scanned
- Total controlled_files entries written
- Any files that could not be hashed or parsed

Then proceed to Step 1 (propagation to children) if `children` is non-empty, or exit if no children.

---

## Step 1: Propagate to Each Child

For each child in `children` (or the specified child):

### a. Sync

```bash
# Use cross-brain-ops skill:
.github/skills/cross-brain-ops/scripts/sync-child.sh Repositories/<child-name>
```

### b. Overwrite child epi-genome

Copy this brain's `.bum/epi-genome.json` → `Repositories/<child-name>/.bum/epi-genome.json`

### c. Handle literal controlled entries (`path` is not null)

For each entry:

- Copy `this-brain/.github/<path>` → `Repositories/<child-name>/.github/<path>`
- Compute sha256 of written file and verify it matches the `sha256` field in the epi-genome entry
- If mismatch: abort this child's propagation and report the failure

### d. Handle semantic controlled entries (`path` is null)

- Check if a file with matching frontmatter `description` already exists in `Repositories/<child-name>/.github/`
- If yes: no action needed
- If no: note it in the report — **this prompt does not generate semantic files**; the child's surgeon must generate it:
    ```bash
    cd Repositories/<child-name>
    copilot --agent=surgeon --prompt "Resolve semantic controlled files"
    ```

### e. Commit and push

Use `cross-brain-ops/scripts/push-child.sh` with the `[epi-propagation]` tag (see [`commit-conventions`](.github/skills/cross-brain-ops/references/commit-conventions.md)):

```bash
.github/skills/cross-brain-ops/scripts/push-child.sh \
  Repositories/<child-name> \
  "epi-propagation" \
  "Propagate epi-genome from <this-brain-name>" \
  .bum/epi-genome.json <all-updated-controlled-files>
```

## Step 2: Report Per Child

Use the Propagation Report template from [`cross-brain-ops/references/report-template.md`](.github/skills/cross-brain-ops/references/report-template.md).

---

## Constraints

- ALL commits MUST use the `[epi-propagation]` tag — this is the bypass signal for pre-commit hook guards
- NEVER generate semantic entry files in children — surgeon does that in the child's workspace
- NEVER modify a child's `DNA.json` or `RNA.json` — only `epi-genome.json` and controlled files
- ALWAYS verify sha256 after writing each literal file; abort child on mismatch
