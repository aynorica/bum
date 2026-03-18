#!/usr/bin/env bash
# preprocess-prompt.sh — UserPromptSubmit hook
# Detects dangerous or brain-related operations and injects soft warnings.
# Always exits 0 (advises, never blocks).

INPUT=$(cat)

PROMPT=$(printf '%s' "$INPUT" | jq -r '.prompt // .user_prompt // ""' 2>/dev/null || true)
PROMPT="${PROMPT:-}"

MESSAGES=""

# --- DNA.json immutability warning ---
if printf '%s' "$PROMPT" | grep -qi "DNA\.json" && \
   printf '%s' "$PROMPT" | grep -qiE "(edit|modif|change|update|write)"; then
  MSG="Warning: DNA.json is immutable after morphogen runs. It cannot be edited directly. If you need to change brain identity, create a new brain instead."
  MESSAGES="$MSG"
fi

# --- epi-genome.json direct-edit warning ---
if printf '%s' "$PROMPT" | grep -qi "epi-genome\.json" && \
   printf '%s' "$PROMPT" | grep -qiE "(edit|modif|change|update|write)"; then
  MSG="Warning: epi-genome.json may only be modified via the propagate-epi-genome prompt with [epi-propagation] tagging. Direct edits are blocked."
  if [ -n "$MESSAGES" ]; then
    MESSAGES="$MESSAGES
$MSG"
  else
    MESSAGES="$MSG"
  fi
fi

# --- Brain operations reminder ---
if printf '%s' "$PROMPT" | grep -qiE "(brain|genome|lifecycle|morphogen|surgeon|replicate)"; then
  MSG="Reminder: Read genome files (.bum/DNA.json, .bum/RNA.json, .bum/epi-genome.json) before performing brain operations."
  if [ -n "$MESSAGES" ]; then
    MESSAGES="$MESSAGES
$MSG"
  else
    MESSAGES="$MSG"
  fi
fi

# --- Output ---
if [ -z "$MESSAGES" ]; then
  printf '{}\n'
else
  jq -n --arg msg "$MESSAGES" '{"systemMessage": $msg}'
fi

exit 0
