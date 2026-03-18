#!/usr/bin/env bash
# push-child.sh — stage, commit, and push changes to a child repo clone
# Usage: ./push-child.sh <child-repo-path> <commit-tag> <message> [file-paths...]
# Example: ./push-child.sh Repositories/payments-backend "push" "Inoculate rate-limiter" .github/skills/rate-limiter/SKILL.md .bum/RNA.json
# If no file-paths given, stages all changes (git add -A)
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "Usage: $0 <child-repo-path> <commit-tag> <message> [file-paths...]" >&2
  exit 1
fi

CHILD_PATH="$1"
TAG="$2"
MESSAGE="$3"
shift 3
FILES=("$@")

if [ ! -d "$CHILD_PATH/.git" ]; then
  echo "ERROR: $CHILD_PATH is not a git repository." >&2
  exit 1
fi

cd "$CHILD_PATH"

if [ ${#FILES[@]} -eq 0 ]; then
  git add -A
else
  git add "${FILES[@]}"
fi

git commit -m "[$TAG] $MESSAGE"
git push
echo "Pushed to $CHILD_PATH: [$TAG] $MESSAGE"
