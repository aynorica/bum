#!/usr/bin/env bash
# gap-map.sh — build a gap map from DNA.json target_structure
# Outputs paths in target_structure that do not exist on disk.
# Output format: "<type>  <path>"
# Run from repo root.
set -euo pipefail

DNA=".bum/DNA.json"
if [ ! -f "$DNA" ]; then
  echo "ERROR: .bum/DNA.json not found. Run morphogen first." >&2
  exit 1
fi

target=$(jq '.target_structure' "$DNA")
if [ "$target" = "null" ] || [ -z "$target" ]; then
  echo "ERROR: target_structure is empty or null in DNA.json." >&2
  exit 1
fi

missing=0

traverse() {
  local node_json="$1"
  local current_path="$2"

  # Check if this is a folder (has children)
  has_children=$(echo "$node_json" | jq 'has("children")')

  if [ "$has_children" = "true" ]; then
    if [ ! -d "$current_path" ]; then
      echo "folder  $current_path"
      missing=$((missing + 1))
    fi
    # Recurse into children
    while IFS= read -r child_name; do
      child_json=$(echo "$node_json" | jq ".children[\"$child_name\"]")
      traverse "$child_json" "$current_path/$child_name"
    done < <(echo "$node_json" | jq -r '.children | keys[]')
  else
    if [ ! -f "$current_path" ]; then
      echo "file  $current_path"
      missing=$((missing + 1))
    fi
  fi
}

# Traverse each top-level key of target_structure.children
while IFS= read -r key; do
  node=$(jq ".target_structure.children[\"$key\"]" "$DNA")
  traverse "$node" "$key"
done < <(jq -r '.target_structure.children | keys[]' "$DNA")

if [ "$missing" -eq 0 ]; then
  echo "GAP MAP: All target_structure paths exist on disk. Production-readiness check: passed."
fi
