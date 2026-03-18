# Diagnosis Categories

Use these categories when auditing a brain model. Each category has a definition, indicators, and example findings.

---

## Category 1: Structural Defects

**Definition:** Components that are missing, referenced but don't exist, or have broken delegation chains.

**Indicators:**
- An agent's `description` mentions dispatching a sub-agent, but that sub-agent's `.agent.md` file doesn't exist in `.github/agents/`
- A skill is referenced in a SKILL.md via a relative link `[./references/foo.md]` but the file doesn't exist
- A hook references a script path that doesn't exist on disk
- An agent is listed in `RNA.capabilities.inherited` but the file is missing from `.github/`

**Example Finding:**
> **Critical — Structural Defect:** `surgeon.agent.md` references `Extensions/skills/agent-customization/references/agents.md` but this path does not exist on disk. Surgeon will fail Step 2 silently.

**Fix pattern:** Create the missing file, or update the reference to point to the correct path.

---

## Category 2: Description Failures

**Definition:** Frontmatter `description` fields that are too vague for the agent/skill discovery system to use them.

**Indicators:**
- Description is a single generic sentence: "Handles brain model operations"
- Description doesn't use "Use when:" pattern or equivalent trigger phrases
- Description doesn't mention the specific files, states, or conditions that trigger this agent
- An agent that is supposed to be auto-discovered has a description that's too narrow or too broad

**Example Finding:**
> **Weakness — Description Failure:** `update-rna.prompt.md` description says "Manages RNA state" — too generic. Should list specific triggers: `lifecycle transitions`, `mode transitions`, `capabilities sync`, `deployment updates`.

**Fix pattern:** Rewrite description to match the "Use when: X; Y; Z" pattern with specific, searchable trigger phrases.

---

## Category 3: Coverage Gaps

**Definition:** Areas of the brain model that have no corresponding coverage — functionality that exists in agent prompts but isn't surfaced as a reusable skill, or lifecycle events with no hooks.

**Indicators:**
- A multi-step procedure is embedded in 2+ agents but not extracted as a skill
- `SessionStart` hook is missing (brain model state not auto-injected into sessions)
- `PreToolUse` hook is missing (genome immutability not enforced)
- A common pattern (e.g., SHA256 computation) appears in multiple agent prompts inline
- Agents with `user-invocable: false` have no corresponding parent agent that dispatches them

**Example Finding:**
> **Opportunity — Coverage Gap:** Git pull/push/commit protocol is duplicated in propagator, pusher, absorber, integrator, and merger. Extract into a `cross-brain-ops` skill.

**Fix pattern:** Extract the common procedure into a skill, update agents to reference the skill.

---

## Category 4: Anti-Patterns

**Definition:** Design problems that reduce quality, predictability, or maintainability of the brain model.

### Tool Bloat
Agent declares more tools than it actually needs, expanding its attack surface.

**Signs:**
- An agent declares `execute` but its entire procedure is read/write only
- An agent declares `agent` (sub-agent dispatch) but its description says "sub-agent only; does not dispatch"

**Fix:** Audit each `tools` entry — remove any that have no corresponding action in the agent body.

### Overlapping Responsibilities
Two agents can be triggered for the same situation.

**Signs:**
- Two agents have descriptions that overlap for the same input condition
- A "router" agent and a "specialist" agent both handle the same task directly

**Fix:** Sharpen descriptions; one agent should clearly win for each situation.

### Circular Handoffs
Agent A dispatches Agent B which dispatches Agent A.

**Signs:**
- Tracing delegation chains finds a cycle
- An agent says "if X fails, retry with Y" and Y says "if X fails, retry with X"

**Fix:** Break the cycle — one agent owns the decision, the other only executes.

### Missing Constraints Section
An agent with write access to sensitive paths has no `## Constraints` section.

**Signs:**
- Agent writes to `.bum/` files or `.github/` files with no explicit constraints listed
- Agent has `execute` tool with no guard conditions

**Fix:** Add explicit constraints listing what the agent NEVER does and why.

---

## Severity Guidelines

| Severity | Definition | Action |
|----------|-----------|--------|
| **Critical** | Breaks functionality — agent will fail or produce wrong output | Fix before any other work |
| **Weakness** | Degrades quality — agent works but is brittle or hard to discover | Fix when possible |
| **Opportunity** | Reduces efficiency — not broken, but could be better | Fix when convenient |
