# Domain Boundaries — Who Writes What

## Decision Tree

```
Trying to write a file?
│
├── Is it .bum/RNA.json?
│   └── YES → Only `update-rna`. Use Mode A/B/C/D/E/F as appropriate.
│
├── Is it .bum/DNA.json?
│   └── YES → STOP. DNA is immutable. morphogen wrote it once. Never again.
│
├── Is it .bum/epi-genome.json?
│   └── YES → STOP unless:
│           (a) You are surgeon writing back resolved path/sha256 for a Semantic entry, OR
│           (b) This is a [epi-propagation] commit from `propagate-epi-genome`
│
├── Is it under .github/?
│   └── YES → Only surgeon. Dispatch surgeon with exact spec.
│
├── Is it application code in target_structure?
│   └── YES → developer (if target_structure not fully expressed) or expander (if target_structure is complete)
│
└── Is it plan.md or tasklist.md?
    └── YES → brain-architect or parent brain freely
```

## Per-Agent Write Authorization

| Agent / Prompt | May Write | May NOT Write |
|----------------|-----------|---------------|
| `brain-architect` | `plan.md`, `tasklist.md` | `.bum/*`, `.github/*`, application code |
| `morphogen` | `.bum/DNA.json` (once only) | Everything else |
| `update-rna` | `.bum/RNA.json` | `.bum/epi-genome.json`, `.bum/DNA.json`, `.github/*` |
| `surgeon` | `.github/*`, `.bum/epi-genome.json` (path+sha256 only) | `.bum/RNA.json`, `.bum/DNA.json` |
| `developer` | Application files in `target_structure` | `.bum/*`, `.github/*` |
| `expander` | Application files NOT in `target_structure` (extensions) | `.bum/*`, `.github/*`, `target_structure` locked files |
| `init-epi-genome` | `.bum/epi-genome.json` (initial creation only) | `.bum/DNA.json`, `.bum/RNA.json`, `.github/*` |
| `propagate-epi-genome` | `Repositories/<child>/.bum/epi-genome.json`, `Repositories/<child>/.github/<controlled>` | Anything outside child repos |
| `harvest-child` (Phase 3) | `Repositories/<child>/.github/<path>`, `Repositories/<child>/.bum/RNA.json` | `.bum/DNA.json` in any brain |
| `harvest-child` (Phase 2) | `Repositories/<child>/.bum/RNA.json` (prune only), parent's `.github/*` | `.bum/DNA.json` in any brain |
| `harvest-child` (Phase 1) | Parent's `.github/*` | `.bum/*` in any brain |
| `merge-brain` | Nothing directly — delegates to harvest phases + git merge | — |
| `replicate-brain` | `Repositories/<child>/.bum/DNA.json`, `.bum/epi-genome.json` (children array) | `.bum/DNA.json` in parent |

## Hook Enforcement

Two hooks enforce genome immutability automatically:

- **PreToolUse hook** (VS Code): Intercepts any write to `.bum/epi-genome.json` or `.bum/DNA.json`. Blocks unless the operation is tagged `[epi-propagation]`.
- **Pre-commit hook** (git): Validates all literal controlled files have matching sha256 and frontmatter. Rejects commits that violate this.

These hooks are the enforcement layer. Domain boundaries above are the guidance layer.
