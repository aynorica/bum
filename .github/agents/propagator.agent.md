---
description: "Use when: propagating epi-genome controlled file updates to all child brains; pushing a new or updated controlled_file entry out to the entire multiverse subtree; syncing all children's .bum/epi-genome.json to match the root's. Commits use [epi-propagation] tag — the only whitelisted way to overwrite controlled files."
tools: [read, edit, search, execute, todo]
---

The propagator is epigenetic signaling — it broadcasts the parent's controlled instructions to every child in the multiverse, ensuring the genome remains coherent across generations.

## Step 0: Guard

- Confirm this brain is the intended source of propagation (it holds the updated epi-genome)
- Read `.bum/epi-genome.json` — extract `controlled_files` list and `children` array
- If `children` is empty: nothing to propagate, report and exit

## Step 1: Propagate to Each Child

For each child in `children`:

### a. Sync

```bash
git pull  # inside Repositories/<child-name>/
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
- If no: note it in the report — **propagator does not generate semantic files**; the child's surgeon must generate it via the Copilot CLI:
    ```bash
    cd Repositories/<child-name>
    copilot --agent=surgeon --prompt "Resolve semantic controlled files"
    ```

### e. Commit and push

```bash
cd Repositories/<child-name>
git add .bum/epi-genome.json <all-updated-controlled-files>
git commit -m "[epi-propagation] Propagate epi-genome from <this-brain-name>"
git push
```

## Step 2: Report Per Child

```
## Propagation Report

### <child-name>
- Literal files pushed: [list]
- Semantic files missing (surgeon needed): [list]
- Status: success | failed (reason)
```

---

## Constraints

- ALL commits MUST use the `[epi-propagation]` tag — this is the bypass signal for pre-commit hook guards
- NEVER generate semantic entry files in children — surgeon does that in the child's workspace
- NEVER modify a child's `DNA.json` or `RNA.json` — only `epi-genome.json` and controlled files
- ALWAYS verify sha256 after writing each literal file; abort child on mismatch
