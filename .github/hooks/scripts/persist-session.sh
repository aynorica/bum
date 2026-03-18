#!/usr/bin/env bash
# persist-session.sh — Session Persistence Hook (Stop event)
# Nudges the agent to write a summary to tasklist.md before closing.
# Advisory only — never blocks. Always exits 0.

cat <<'EOF'
{
  "systemMessage": "Session ending. Before closing, update tasklist.md with a 3-5 bullet summary of: what was accomplished this session, what is currently blocked, and what should be done next session."
}
EOF

exit 0
