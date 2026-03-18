#!/usr/bin/env bash
set -euo pipefail

# Guard Genome — PreToolUse hook
# Blocks writes to .bum/epi-genome.json unless tagged [epi-propagation].
# Blocks writes to .bum/DNA.json unless tagged [dna-rectification].
# The two tags are independent — neither grants access to the other's protected file.

INPUT=$(cat)

# Extract target file path from common toolInput path fields
FILE_PATH=$(printf '%s' "$INPUT" | jq -r '
  .toolInput.filePath //
  .toolInput.path //
  .toolInput.target_path //
  empty
' 2>/dev/null || true)

# Strip leading ./ for normalisation
FILE_PATH="${FILE_PATH#./}"

# Strip content fields so tags embedded in file content cannot bypass the guard.
# Only metadata (tool name, description, reason) is checked for authorization tags.
METADATA=$(printf '%s' "$INPUT" | jq 'del(.toolInput.content) | del(.toolInput.newContent) | del(.toolInput.newStr) | del(.toolInput.newString)' 2>/dev/null || printf '%s' "$INPUT")

# Check epi-genome.json protection
case "$FILE_PATH" in
  *".bum/epi-genome.json"*)
    if printf '%s' "$METADATA" | grep -qF '[epi-propagation]'; then
      printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}\n'
      exit 0
    fi
    printf '%s\n' '{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "epi-genome.json is protected. Writes require an operation tagged [epi-propagation]."
  }
}'
    exit 2
    ;;
esac

# Check DNA.json protection
case "$FILE_PATH" in
  *".bum/DNA.json"*)
    if printf '%s' "$METADATA" | grep -qF '[dna-rectification]'; then
      printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}\n'
      exit 0
    fi
    printf '%s\n' '{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "DNA.json is protected. Only target_structure may be modified, and only by a parent via an operation tagged [dna-rectification]."
  }
}'
    exit 2
    ;;
esac

# All other paths — allow
printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow"}}\n'
exit 0
