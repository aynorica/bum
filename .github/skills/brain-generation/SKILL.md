---
name: brain-generation
description: "Generate, update, and maintain BUM brain model files (.github/ folder). Use when: initializing a brain, creating agents/skills/instructions/prompts/hooks, bootstrapping workspace instructions, setting up projects, or performing any brain model operation. Covers all VS Code agent customization primitives within the BUM ecosystem."
---

# Brain Generation

Generate and maintain the complete `.github/` brain model for a BUM brain — agents, skills, instructions, prompts, hooks, and workspace instructions.

## When to Use

- Initializing a new brain's `.github/` folder
- Creating or updating any brain model file
- Bootstrapping workspace instructions (`copilot-instructions.md` / `AGENTS.md`)
- Setting up a project scaffold in an empty workspace
- Installing VS Code extensions for the brain's environment

## Decision Flow

| Primitive | When to Use |
|-----------|-------------|
| Workspace Instructions | Always-on, applies everywhere in the project |
| File Instructions | Explicit via `applyTo` patterns, or on-demand via `description` |
| Hooks | Deterministic shell commands at agent lifecycle points (block tools, auto-format, inject context) |
| Custom Agents | Subagents for context isolation, or multi-stage workflows with tool restrictions |
| Prompts | Single focused task with parameterized inputs |
| Skills | On-demand workflow with bundled assets (scripts/templates) |

## Quick Reference

| Type | File | Location | Reference |
|------|------|----------|-----------|
| Workspace Instructions | `copilot-instructions.md`, `AGENTS.md` | `.github/` or root | [Link](./references/workspace-instructions.md) |
| File Instructions | `*.instructions.md` | `.github/instructions/` | [Link](./references/instructions.md) |
| Prompts | `*.prompt.md` | `.github/prompts/` | [Link](./references/prompts.md) |
| Hooks | `*.json` | `.github/hooks/` | [Link](./references/hooks.md) |
| Custom Agents | `*.agent.md` | `.github/agents/` | [Link](./references/agents.md) |
| Skills | `SKILL.md` | `.github/skills/<name>/` | [Link](./references/skills.md) |

## Common Pitfalls

- **Description is the discovery surface.** If trigger phrases aren't IN the description, the agent won't find it. Use "Use when..." pattern.
- **YAML frontmatter silent failures.** Unescaped colons, tabs instead of spaces, `name` mismatch — all fail silently. Always quote descriptions containing colons.
- **`applyTo: "**"` burns context.** Use specific globs unless the instruction truly applies to all files.
- **Instructions vs Skill?** Applies to *most* work → Instructions. Applies to *specific* tasks → Skill.
- **Skill vs Prompt?** Multi-step workflow with bundled assets → Skill. Single focused task → Prompt.
- **Hooks vs Instructions?** Instructions *guide* (non-deterministic). Hooks *enforce* via shell commands (deterministic).

---

## Procedures

### Initialize Workspace Instructions

Bootstrap workspace instructions (`.github/copilot-instructions.md` or `AGENTS.md` if already present).

1. **Discover existing conventions**
   Search: `**/{.github/copilot-instructions.md,AGENT.md,AGENTS.md,CLAUDE.md,.cursorrules,.windsurfrules,.clinerules,.cursor/rules/**,.windsurf/rules/**,.clinerules/**,README.md}`

2. **Explore the codebase** via subagent (1-3 in parallel if needed)
   Find essential knowledge for AI agent productivity:
   - Build/test commands
   - Architecture decisions and component boundaries
   - Project-specific conventions differing from common practices
   - Potential pitfalls or common development environment issues
   - Key files/directories that exemplify patterns

3. **Generate or merge**
   - New file: Use template from [workspace-instructions.md](./references/workspace-instructions.md), include only relevant sections
   - Existing file: Preserve valuable content, update outdated sections, remove duplication

4. **Iterate**
   - Ask for feedback on unclear or incomplete sections
   - If the workspace is complex, suggest `applyTo`-based instructions for specific areas

5. **Suggest next steps**
   Propose related brain model files to create next, explaining each customization and how it would be used.

### Create Agent

Create a custom agent (`.agent.md`) for a specific job. Load [agents.md](./references/agents.md) for template and principles.

1. **Extract from conversation**
   Review conversation history for specialized agent behavior:
   - The specialized role or persona being assumed
   - Tool preferences (which to use, which to avoid)
   - The domain or job scope

2. **Clarify if needed**
   If no clear specialization emerges:
   - What job should this agent do?
   - When should it be picked over the default agent?
   - Which tools should it use (or avoid)?

3. **Iterate**
   Draft the agent file, save it, identify weak parts, ask for feedback. Once finalized, summarize what it does and suggest example prompts.

### Create Hook

Create a hook (`.json`) to enforce policy or automate agent lifecycle events. Load [hooks.md](./references/hooks.md) for template and principles.

1. **Extract from conversation**
   Review history for policy enforcement needs:
   - Actions that should be blocked or gated
   - Context that should be injected at certain points
   - Automation needs at session start/end or tool use

2. **Clarify if needed**
   If no clear policy need emerges:
   - What event should trigger this hook? (e.g. PreToolUse, SessionStart, Stop)
   - Should it block, warn, or inject context?
   - Does it need a companion script?

3. **Iterate**
   Draft the hook JSON (and any scripts), save, identify weak parts, ask for feedback. Summarize what it enforces and suggest ways to test it.

### Create Instructions

Create an instructions file (`.instructions.md`) for a project rule or convention. Load [instructions.md](./references/instructions.md) for template and principles.

1. **Extract from conversation**
   Review history for corrections or patterns:
   - Corrections or preferences mentioned during conversation
   - Coding patterns the user enforced or requested
   - Project-specific conventions referenced

2. **Clarify if needed**
   If no clear rule emerges:
   - Should this apply everywhere or only to specific files?
   - Which technologies or file types are affected?
   - Is this a hard rule or a preference?

   Explore the codebase using subagents if needed.

3. **Iterate**
   Draft the instruction, save, identify weak parts, ask for feedback. Summarize what it enforces and suggest example prompts.

### Create Prompt

Create a reusable prompt file (`.prompt.md`) for a common task. Load [prompts.md](./references/prompts.md) for template and principles.

1. **Extract from conversation**
   Review history for repeatable task patterns:
   - The core task being performed repeatedly
   - Any implicit inputs (selected code, file type, context)
   - The desired output format or style

2. **Clarify if needed**
   If no clear pattern emerges:
   - What task should this prompt help with?
   - Should it take arguments or use fixed context?
   - Workspace-scoped or personal?

3. **Iterate**
   Draft the prompt, save, identify weak parts, ask for feedback. Summarize what it does and suggest example invocations.

### Create Skill

Create a reusable skill (`SKILL.md`) that packages a workflow. Load [skills.md](./references/skills.md) for template and principles.

1. **Extract from conversation**
   Review history for multi-step workflows:
   - The step-by-step process being followed
   - Decision points and branching logic
   - Quality criteria or completion checks

2. **Clarify if needed**
   If no clear workflow emerges:
   - What outcome should this skill produce?
   - Workspace-scoped or personal?
   - Quick checklist or full multi-step workflow?

3. **Iterate**
   Draft the skill, save, identify weak parts, ask for feedback. Summarize what it produces and suggest example prompts.

---

## Utilities

### Get Search View Results

Retrieve current search results from the VS Code Search view.

1. Use the VS Code command `search.action.getSearchResults`
2. Run via the `copilot_runVscodeCommand` tool with `skipCheck: true`

### Install VS Code Extension

Install a VS Code extension by its extension ID (format: `publisher.extensionName`).

1. Use the VS Code command `workbench.extensions.installExtension`
2. Args format: `[extensionId, { enable: true, installPreReleaseVersion: boolean }]`
   - Install pre-release only if the user explicitly requests it or the environment is VS Code Insiders
3. Run via the `copilot_runVscodeCommand` tool with `skipCheck: true`

### Project Setup — Context7

Use context7 tools for latest libraries, APIs, and documentation. Only set up if the folder is empty.

1. Call `mcp_context7_resolve-library-id` with project requirements
2. Call `mcp_context7_get-library-docs` to get scaffolding instructions

### Project Setup — Local Templates

Determine project type and use the appropriate scaffold. Only set up if the folder is empty.

**VS Code Extension:**
```
npx --package yo --package generator-code -- yo code . --skipOpen
```
Key arguments: `-t` (type: ts/js/colortheme/language/etc.), `-n` (display name), `--pkgManager` (npm/yarn/pnpm), `--bundler` (webpack/esbuild), `--gitInit`

After scaffolding, call `get_vscode_api` with the user's query, then begin project modifications.

**Next.js:**
```
npx create-next-app@latest .
```
Key arguments: `--ts`/`--js`, `--tailwind`

---

## Creation Process

When creating any brain model file, follow this general process:

1. **Determine Scope** — Workspace (`.github/`) or user profile?
2. **Choose the Right Primitive** — Use the Decision Flow table above
3. **Create the File** — Use appropriate procedure and reference template
4. **Validate** — Correct location, valid frontmatter syntax, meaningful `description`
