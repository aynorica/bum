---
name: brain-audit
description: "Use when: auditing or diagnosing the .github/ brain model for defects, gaps, or anti-patterns; asked to 'reflect', 'audit', 'diagnose', or 'improve' the brain model; preparing a diagnosis report before dispatching surgeon for fixes."
---

# brain-audit

Full procedure for auditing a BUM brain model. Run this skill whenever you need to inventory `.github/`, identify defects, and produce a structured diagnosis report before making any changes.

## When to Use

- User asks to "reflect", "audit", "diagnose", or "improve" the brain model
- After a major development phase to check for drift
- Before merging a child brain (integration quality check)
- When agents are behaving unexpectedly (coverage gap diagnosis)

## How to Use This Skill

1. **Run the inventory** → run `scripts/audit-inventory.sh` or follow [Brain Model Inventory](#brain-model-inventory)
2. **Diagnose against categories** → see [Diagnosis Categories](./references/diagnosis-categories.md)
3. **Format the report** → use [Diagnosis Report Template](#diagnosis-report-template)
4. **Execute fixes** → read [Fix and Verify Loop](#fix-and-verify-loop)

---

## Brain Model Inventory

Before diagnosing anything, build a complete inventory of every file in `.github/`.

### What to Collect

For each file found:

| File type | Where | Fields to extract |
|-----------|-------|-------------------|
| Agents | `.github/agents/*.agent.md` | `name`, `description`, `tools`, `user-invocable` |
| Skills | `.github/skills/*/SKILL.md` | `name`, `description` |
| Instructions | `.github/instructions/*.instructions.md` | `name`, `description`, `applyTo` |
| Prompts | `.github/prompts/*.prompt.md` | `name`, `description`, `argument-hint` |
| Hooks | `.github/hooks/*.json` | `event`, commands/matchers defined |
| Workspace instructions | `.github/copilot-instructions.md` | first 200 chars |

### Using the Script

```bash
scripts/audit-inventory.sh
```

Output: one line per file with path, type, name, and description excerpt.

### Cross-References to Check

After collecting the inventory, build a cross-reference map:
- Which agents reference which skills?
- Which agents are referenced by other agents as sub-agents?
- Which skills are referenced in at least one agent?
- Are there orphaned skills (no agent references them)?
- Are there agents that dispatch sub-agents not listed in the brain model?

---

## Diagnosis Report Template

Present this report BEFORE making any fixes. Never modify files first.

```markdown
## Diagnosis Report

### Critical (breaks functionality)
- [issue type]: [file or component] — [problem description] — [impact on users/agents]

### Weaknesses (degrades quality)
- [issue type]: [file or component] — [problem description] — [impact]

### Opportunities (could improve)
- [opportunity]: [file or component] — [improvement suggestion] — [benefit]

### Health Summary
- Agent coverage: X agents | Y have clear triggers | Z have vague descriptions
- Skill coverage: X skills | Y referenced by agents | Z orphaned
- Broken references: X
- Hook coverage: X lifecycle points covered | Missing: [list]
- Overall: [Healthy / Needs attention / Critical issues found]
```

---

## Diagnosis Categories

See [references/diagnosis-categories.md](./references/diagnosis-categories.md) for the full defect taxonomy with examples.

Quick reference:

| Category | What to look for |
|----------|-----------------|
| **Structural defects** | Missing components, orphaned references, broken delegation chains |
| **Description failures** | Vague `description` fields that prevent agent discovery |
| **Coverage gaps** | Unconnected skills, agents with no clear trigger |
| **Anti-patterns** | Tool bloat, overlapping responsibilities, circular handoffs |

---

## Fix and Verify Loop

After presenting the diagnosis report and receiving user approval:

1. **Research** — dispatch a read-only sub-agent to explore `Extensions/` and the codebase for solution patterns matching the diagnosis
2. **Fix** — for each approved fix, dispatch `surgeon` with:
   - Exact file path to create or edit
   - Exact content or delta
   - Validation criteria (what "fixed" looks like)
3. **Verify** — re-read each modified file:
   - YAML frontmatter parses without error
   - `description` is present, non-empty, and meaningful
   - Cross-references are resolved (referenced skills/agents exist)
   - No regressions introduced to other files
4. **Report completion** — list all files modified, what was fixed, and what remains if anything was deferred
