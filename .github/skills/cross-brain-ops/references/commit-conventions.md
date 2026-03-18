# Commit Conventions for Cross-Brain Operations

## Tag Reference

| Tag | Owner Agent | Purpose | Bypass hook? |
|-----|------------|---------|--------------|
| `[epi-propagation]` | propagator | Epi-genome + controlled file sync to children | ✅ YES |
| `[push]` | pusher | Capability inoculation to siblings | ❌ No |
| `[absorb-prune]` | absorber | Prune developed list after parent absorb | ❌ No |
| `[init]` | replicator | Child brain initialization | ❌ No |

## `[epi-propagation]` — The Bypass Tag

This is the **only whitelisted tag** for overwriting controlled files. The pre-commit hook checks for this tag and allows the commit to proceed even if controlled file hashes have changed.

Rules:
- Only `propagator` uses this tag
- Must include both epi-genome.json AND all updated controlled files in the same commit
- Never fabricate this tag to bypass hook checks for non-propagation purposes

## Message Format

```
[<tag>] <imperative verb> <what> [from/to <who>]
```

Examples:
```
[epi-propagation] Propagate epi-genome from root-brain
[push] Inoculate rate-limiter from parent
[absorb-prune] Prune absorbed capabilities from developed list
[init] Initialize child brain: payments-backend
```

## Standard Commit Flows

### Propagator Flow
```bash
git add .bum/epi-genome.json .github/<controlled-files...>
git commit -m "[epi-propagation] Propagate epi-genome from <brain-name>"
git push
```

### Pusher Flow
```bash
git add .github/<capability-path> .bum/RNA.json
git commit -m "[push] Inoculate <capability-name> from parent"
git push
```

### Absorber Flow (pruning child)
```bash
git add .bum/RNA.json
git commit -m "[absorb-prune] Prune absorbed capabilities"
git push
```

### Replicator Flow (initial child commit)
```bash
git add .bum/
git commit -m "[init] Initialize child brain: <child-name>"
git push
```
