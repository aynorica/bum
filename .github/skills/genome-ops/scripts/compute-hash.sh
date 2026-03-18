#!/usr/bin/env bash
# compute-hash.sh — compute SHA256 of a file
# Usage: ./compute-hash.sh <filepath>
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <filepath>" >&2
  exit 1
fi

if [ ! -f "$1" ]; then
  echo "ERROR: File not found: $1" >&2
  exit 1
fi

sha256sum "$1" | cut -d' ' -f1
