---
applyTo: "**"
---
# Genome Protection Rules

## DNA.json — Partially Protected

- **Identity fields** (`name`, `born_at`, `parent_repo`, `generation`, `birth_goal`, `type`) are written once by morphogen and **never modified**.
- **`target_structure`** may only be modified by the parent brain via an operation tagged `[dna-rectification]`. Gen-0 brains are self-sovereign and may update their own `target_structure`.
- Direct edits to `.bum/DNA.json` without the `[dna-rectification]` tag are **always blocked** by the PreToolUse hook.
- If brain identity must change, create a new brain via `replicate-brain`.

## epi-genome.json — Protected

- May only be modified by operations tagged `[epi-propagation]` (i.e., the `propagate-epi-genome` prompt / propagator agent).
- Direct edits to `.bum/epi-genome.json` are **always forbidden** — the PreToolUse hook will block them.
- The only permitted mutation is filling in `path` and `sha256` for semantic entries during surgeon resolution.

## RNA.json — Mutable via prompt only

- This is the only genome file that changes freely during normal operation.
- **Never edit `.bum/RNA.json` directly.** Always use the `update-rna` prompt (delegates to polymerase agent).
- Direct edits bypass lifecycle validation and will corrupt brain state.

## Enforcement

- `.github/hooks/pre-tool-use.json` intercepts every write tool call.
- Writes to `.bum/DNA.json` are **blocked** unless the operation is tagged `[dna-rectification]`.
- Writes to `.bum/epi-genome.json` are **blocked** unless the operation is tagged `[epi-propagation]`.
- The two tags are independent — neither grants access to the other's protected file.
- These rules are not suggestions — they are enforced at the hook layer regardless of agent intent.
