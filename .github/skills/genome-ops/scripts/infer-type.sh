#!/usr/bin/env bash
# infer-type.sh — infer .github/ file type and path from a JSON header
# Usage: ./infer-type.sh '<json-header>'
# Example: ./infer-type.sh '{"name":"brain-architect","description":"...","tools":["read"]}'
# Output: "<type>  <path>"
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 '<json-header>'" >&2
  exit 1
fi

header="$1"
name=$(echo "$header" | jq -r '.name // empty')

if [ -z "$name" ]; then
  echo "ERROR: header must contain 'name' field" >&2
  exit 1
fi

has_tools=$(echo "$header" | jq 'has("tools")')
has_applyto=$(echo "$header" | jq 'has("applyTo")')
has_arg_hint=$(echo "$header" | jq 'has("argument-hint")')

if [ "$has_tools" = "true" ]; then
  echo "agent  .github/agents/${name}.agent.md"
elif [ "$has_applyto" = "true" ]; then
  echo "instructions  .github/instructions/${name}.instructions.md"
elif [ "$has_arg_hint" = "true" ]; then
  echo "prompt  .github/prompts/${name}.prompt.md"
else
  echo "skill  .github/skills/${name}/SKILL.md"
fi
