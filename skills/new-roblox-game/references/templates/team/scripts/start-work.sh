#!/usr/bin/env bash
# Begin (or resume) work on a task. Creates your worklog if missing and sets status in_progress.
# Usage: start-work.sh T-0007 <your-agent-name>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
id="${1:?task id}"; agent="${2:?agent name}"
mkdir -p "$ROOT/worklogs"
w="$ROOT/worklogs/$id.$agent.md"
now=$(date -u +%Y-%m-%dT%H:%MZ)
if [ -e "$w" ]; then
  echo "- $now resumed" >> "$w"; echo "resuming existing worklog: $w"
else
  cat > "$w" <<WL
# Worklog $id ($agent)

## Files changed

## Acceptance criteria covered

## Open issues

## Handoff
_Fill in when finishing: what is done, what the next agent needs, where to look._

## Checkpoints (append-only, newest last)
- $now started
WL
  echo "created worklog: $w"
fi
"$ROOT/scripts/set-status.sh" "$id" in_progress
