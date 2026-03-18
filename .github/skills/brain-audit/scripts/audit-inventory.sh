#!/usr/bin/env bash
# audit-inventory.sh — inventory all .github/ brain model files
# Outputs one line per file: "<type>  <path>  |  <name>  |  <description-excerpt>"
# Run from repo root.
set -euo pipefail

GITHUB=".github"
if [ ! -d "$GITHUB" ]; then
  echo "ERROR: .github/ directory not found. Run from repo root." >&2
  exit 1
fi

extract_field() {
  local file="$1"
  local field="$2"
  # Extract YAML frontmatter value for a given field
  # Handles quoted and unquoted values
  awk -v field="$field" '
    /^---$/ { in_fm = !in_fm; next }
    in_fm && $0 ~ "^" field ":" {
      sub("^" field ": *", "")
      sub(/^"/, ""); sub(/"$/, "")
      print substr($0, 1, 100)
      exit
    }
  ' "$file"
}

echo "=== Brain Model Inventory: $(date) ==="
echo ""

# Agents
echo "--- AGENTS ---"
for f in "$GITHUB/agents/"*.agent.md 2>/dev/null; do
  [ -f "$f" ] || continue
  name=$(extract_field "$f" "name")
  desc=$(extract_field "$f" "description")
  tools=$(extract_field "$f" "tools")
  invocable=$(extract_field "$f" "user-invocable")
  echo "agent  $f  |  ${name:-?}  |  tools=${tools:-?}  user-invocable=${invocable:-true}"
  echo "       desc: ${desc:0:120}"
done
echo ""

# Skills
echo "--- SKILLS ---"
for f in "$GITHUB/skills/"*/SKILL.md 2>/dev/null; do
  [ -f "$f" ] || continue
  name=$(extract_field "$f" "name")
  desc=$(extract_field "$f" "description")
  echo "skill  $f  |  ${name:-?}"
  echo "       desc: ${desc:0:120}"
done
echo ""

# Instructions
echo "--- INSTRUCTIONS ---"
for f in "$GITHUB/instructions/"*.instructions.md 2>/dev/null; do
  [ -f "$f" ] || continue
  name=$(extract_field "$f" "name")
  desc=$(extract_field "$f" "description")
  applyto=$(extract_field "$f" "applyTo")
  echo "instructions  $f  |  ${name:-?}  |  applyTo=${applyto:-?}"
  echo "              desc: ${desc:0:120}"
done
echo ""

# Prompts
echo "--- PROMPTS ---"
for f in "$GITHUB/prompts/"*.prompt.md 2>/dev/null; do
  [ -f "$f" ] || continue
  name=$(extract_field "$f" "name")
  desc=$(extract_field "$f" "description")
  echo "prompt  $f  |  ${name:-?}"
  echo "        desc: ${desc:0:120}"
done
echo ""

# Hooks
echo "--- HOOKS ---"
for f in "$GITHUB/hooks/"*.json 2>/dev/null; do
  [ -f "$f" ] || continue
  event=$(jq -r '.event // "?"' "$f" 2>/dev/null || echo "?")
  echo "hook  $f  |  event=$event"
done
echo ""

# Workspace instructions
echo "--- WORKSPACE INSTRUCTIONS ---"
for f in "$GITHUB/copilot-instructions.md" "$GITHUB/AGENTS.md"; do
  [ -f "$f" ] && echo "workspace-instructions  $f" || true
done
echo ""
echo "=== End of Inventory ==="
