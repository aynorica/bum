#!/usr/bin/env bash
# conformance-check.sh — list all target_structure FILE nodes with path + description
# Outputs one line per file: "[EXISTS|MISSING]  <path>  |  <description>"
# Conformance (whether content matches description) requires agent judgment — 
# this script surfaces the information needed for that review.
# Run from repo root.
set -euo pipefail

DNA=".bum/DNA.json"
if [ ! -f "$DNA" ]; then
  echo "ERROR: .bum/DNA.json not found." >&2
  exit 1
fi

collect_files() {
  local node_json="$1"
  local current_path="$2"

  has_children=$(echo "$node_json" | jq 'has("children")')

  if [ "$has_children" = "true" ]; then
    while IFS= read -r child_name; do
      child_json=$(echo "$node_json" | jq ".children[\"$child_name\"]")
      collect_files "$child_json" "$current_path/$child_name"
    done < <(echo "$node_json" | jq -r '.children | keys[]')
  else
    local desc
    desc=$(echo "$node_json" | jq -r '.description // "(no description)"')
    local desc_short="${desc:0:80}"
    if [ -f "$current_path" ]; then
      echo "EXISTS  $current_path  |  $desc_short"
    else
      echo "MISSING  $current_path  |  $desc_short"
    fi
  fi
}

while IFS= read -r key; do
  node=$(jq ".target_structure.children[\"$key\"]" "$DNA")
  collect_files "$node" "$key"
done < <(jq -r '.target_structure.children | keys[]' "$DNA")
