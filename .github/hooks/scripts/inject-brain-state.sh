#!/usr/bin/env bash
# inject-brain-state.sh — SessionStart hook: reads genome files and injects brain state as a systemMessage.
set -euo pipefail

DNA=".bum/DNA.json"
RNA=".bum/RNA.json"
TASKLIST="tasklist.md"

missing=()

# --- Read RNA fields ---
if [[ -f "$RNA" ]]; then
  mode=$(jq -r '.mode // "unknown"' "$RNA" 2>/dev/null || echo "unknown")
  lifecycle=$(jq -r '.lifecycle // "unknown"' "$RNA" 2>/dev/null || echo "unknown")
  goal=$(jq -r '.goal // "unknown"' "$RNA" 2>/dev/null || echo "unknown")
  deploy_status=$(jq -r '.deployment.status // "unknown"' "$RNA" 2>/dev/null || echo "unknown")
else
  missing+=("$RNA")
  mode="unknown"; lifecycle="unknown"; goal="unknown"; deploy_status="unknown"
fi

# --- Read DNA fields ---
if [[ -f "$DNA" ]]; then
  brain_name=$(jq -r '.brain_name // .name // "unknown"' "$DNA" 2>/dev/null || echo "unknown")
  birth_goal=$(jq -r '.birth_goal // "unknown"' "$DNA" 2>/dev/null || echo "unknown")
  brain_type=$(jq -r '.type // "unknown"' "$DNA" 2>/dev/null || echo "unknown")
else
  missing+=("$DNA")
  brain_name="unknown"; birth_goal="unknown"; brain_type="unknown"
fi

# --- Read tasklist snapshot ---
if [[ -f "$TASKLIST" ]]; then
  open_tasks=$(tail -n 20 "$TASKLIST")
else
  open_tasks="none"
fi

# --- Build missing notice ---
missing_note=""
if [[ ${#missing[@]} -gt 0 ]]; then
  missing_note=" [DEGRADED: missing ${missing[*]}]"
fi

# --- Construct message ---
message="BUM Brain State:${missing_note}
- Brain: ${brain_name} (${brain_type} brain)
- Mode: ${mode} | Lifecycle: ${lifecycle}
- Goal: ${goal}
- Deployment: ${deploy_status}
- Open tasks: ${open_tasks}"

# --- Output JSON ---
jq -n --arg msg "$message" '{"systemMessage": $msg}'

exit 0
