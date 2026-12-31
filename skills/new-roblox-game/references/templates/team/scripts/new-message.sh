#!/usr/bin/env bash
# Send a message to another agent (or "human"). Body is read from stdin.
# Usage: echo "details" | new-message.sh <from> <to> <type> <task-id|-> "<subject>"
# types: handoff | request | question | answer | review | blocker | fyi
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
from="${1:?from}"; to="${2:?to}"; type="${3:?type}"; task="${4:?task id or -}"; subject="${5:?subject}"
case "$type" in handoff|request|question|answer|review|blocker|fyi) ;; *) echo "invalid type: $type" >&2; exit 1;; esac
body=""; if [ ! -t 0 ]; then body=$(cat); fi
mkdir -p "$ROOT/inbox/$to"
ts=$(date -u +%Y%m%dT%H%M%SZ)
f="$ROOT/inbox/$to/$ts-from-$from-$type-$task-$RANDOM.md"
needs=false; case "$type" in request|question|blocker) needs=true;; esac
cat > "$f" <<MSG
---
from: $from
to: $to
type: $type
task: $task
subject: "${subject//\"/\\\"}"
needs_reply: $needs
created: $(date -u +%Y-%m-%dT%H:%MZ)
---
$body
MSG
echo "$f"
