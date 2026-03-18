---
name: cross-brain-ops
description: "Use when: reading from or writing to child/parent brain repos; running git pull/push on Repositories/; committing changes to child clones; generating cross-brain operation reports. Reference this skill instead of re-explaining the git protocol."
---

# cross-brain-ops

Centralized git protocol, commit conventions, and report templates for all cross-brain operations. Load this skill whenever working with child or parent repositories under `Repositories/`.

## When to Use

- About to `git pull` or `git push` on a child repo
- Committing changes to a child's clone in `Repositories/`
- Generating an operation report (absorb, integration, propagation, push)
- Verifying child repo access before reading files

## How to Use This Skill

1. **Syncing before reading a child** → Run `scripts/sync-child.sh <child-path>`
2. **Committing and pushing after writing to a child** → Run `scripts/push-child.sh <child-path> <tag> <message>`
3. **Choosing the correct commit tag** → See [Commit Conventions](#commit-conventions)
4. **Generating a report** → Use the template from [references/report-template.md](./references/report-template.md)
5. **Full protocol rules** → See [Protocol Requirements](#protocol-requirements)

---

## The Cross-Brain Git Protocol

Every cross-brain operation follows this sequence:

```
1. SYNC     — git pull inside Repositories/<child-name>/
2. READ     — read files from disk (no traversal needed — just file reads)
3. WRITE    — write changes to child's files in Repositories/<child-name>/
4. COMMIT   — git add + git commit with correct tag + message
5. PUSH     — git push to remote
```

**Never skip steps 1 or 5.** Reading stale data causes diverged state. Not pushing leaves remote out of sync.

### Step 1: Sync (before any read)

```bash
scripts/sync-child.sh Repositories/<child-name>
```

Or manually:
```bash
cd Repositories/<child-name> && git pull
```

### Steps 4+5: Commit and Push

```bash
scripts/push-child.sh Repositories/<child-name> <commit-tag> "<message>"
```

Or manually:
```bash
cd Repositories/<child-name>
git add <paths>
git commit -m "[<tag>] <message>"
git push
```

---

## Commit Conventions

| Tag | Used by | When | Example |
|-----|---------|------|---------|
| `[epi-propagation]` | propagator | Pushing epi-genome + controlled files to child | `[epi-propagation] Propagate epi-genome from root-brain` |
| `[push]` | pusher | Inoculating a child with an absorbed capability | `[push] Inoculate rate-limiter from parent` |
| `[absorb-prune]` | absorber | Pruning developed capabilities after parent absorbed them | `[absorb-prune] Prune absorbed capabilities` |
| `[init]` | replicator | Initial DNA.json write at child birth | `[init] Initialize child brain: payments-backend` |

**`[epi-propagation]` is the bypass signal** — the only commit tag that is whitelisted to overwrite controlled files. Used by propagator when pushing epi-genome updates. Even production and dormant brains must accept these commits.

---

## Child Repo Access Patterns

### Read-Only Access (no commit needed)

```bash
# Always pull first
scripts/sync-child.sh Repositories/<child-name>

# Then read files directly
cat Repositories/<child-name>/.bum/RNA.json
cat Repositories/<child-name>/.bum/DNA.json
ls Repositories/<child-name>/.github/
```

### Write Access (commit + push required)

```bash
# 1. Sync
scripts/sync-child.sh Repositories/<child-name>

# 2. Make changes (copy files, edit JSON, etc.)
cp .github/<file> Repositories/<child-name>/.github/<file>

# 3. Commit and push
scripts/push-child.sh Repositories/<child-name> "push" "Inoculate <capability-name> from parent"
```

### Cloning a Missing Child

If `Repositories/<child-name>/` is missing but `github_url` is in epi-genome:
```bash
github_url=$(jq -r '.children[] | select(.name=="<child-name>") | .github_url' .bum/epi-genome.json)
git clone "$github_url" Repositories/<child-name>
```

---

## Protocol Requirements

These rules apply to ALL cross-brain agents without exception:

1. **Always `git pull` before reading** — ensures the local clone is fresh
2. **Always `git push` after writing** — propagates changes back to remote
3. **`epi-genome.json` children list is the topology truth** — don't rely on folder existence alone; read `.bum/epi-genome.json` to get the canonical child list
4. **`epi-genome.json` is the conflict resolution truth** — in git merge conflicts, defer to epi-genome.json as source of truth
5. **Never modify `.bum/DNA.json` in any child** — it is immutable everywhere
6. **Never modify `capabilities.inherited` in any child** — written once at init

---

## Standard Report Format

All cross-brain agents use the same report structure. See [references/report-template.md](./references/report-template.md) for templates.

Quick summary structure:
```markdown
## <Operation> Report — <child-name>

### Applied / Pushed / Absorbed
- [item]: [reason/result]

### Skipped
- [item]: [reason skipped]

### Needs Decision
- [item]: [tradeoff or conflict description]

### Status
[success | partial | failed — reason]
```
