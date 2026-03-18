#!/usr/bin/env bash
# sync-child.sh — git pull on a child repo clone before reading
# Usage: ./sync-child.sh <child-repo-path>
# Example: ./sync-child.sh Repositories/payments-backend
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <child-repo-path>" >&2
  exit 1
fi

CHILD_PATH="$1"

if [ ! -d "$CHILD_PATH" ]; then
  echo "ERROR: Child repo path not found: $CHILD_PATH" >&2
  echo "Check .bum/epi-genome.json children list for github_url to clone from." >&2
  exit 1
fi

if [ ! -d "$CHILD_PATH/.git" ]; then
  echo "ERROR: $CHILD_PATH is not a git repository." >&2
  exit 1
fi

echo "Syncing $CHILD_PATH..."
cd "$CHILD_PATH"
git pull
echo "Sync complete: $CHILD_PATH"
