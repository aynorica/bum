# Cross-Brain Operation Report Templates

## Absorb Report (absorber)

```markdown
## Absorb Report — <child-name>

### Absorbing
- [capability-name]: scope=<universal|domain> — [reason it belongs in parent]

### Leaving in child
- [capability-name]: scope=specialized — [reason it stays]

### Borderline (needs decision)
- [capability-name]: scope=domain — [tradeoff summary — why it might or might not generalize]
```

## Integration Report (integrator)

```markdown
## Integration Report — <child-name>

### Upgrade Candidates
- [file]: [what improved] — [why beneficial to parent]

### Specialized (skipping)
- [file]: [reason it stays in child — domain-specific, would not generalize]

### Conflicts
- [file]: [conflict description] — [resolution needed]
```

## Propagation Report (propagator)

```markdown
## Propagation Report

### <child-name>
- Literal files pushed: [list of files]
- Semantic files missing (surgeon needed in child): [list]
- Status: success | failed ([reason])
```

## Push Report (pusher)

```markdown
## Push Report — <capability-name>

### Inoculated
- <child-name>: pushed successfully

### Already had it (skipped)
- <child-name>: present in capabilities.inherited
```

## Merge Summary (merger)

```markdown
## Merge Summary — <child-name>

### Integrated (brain model)
- [files merged from child's .github/]

### Absorbed (capabilities)
- [capabilities pulled up to parent]

### Code merged
- [application code files merged]

### Deleted
- Remote repo: [github_url]
- Local path: Repositories/<child-name>/
```
