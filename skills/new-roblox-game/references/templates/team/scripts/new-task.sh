#!/usr/bin/env bash
# Create a task file. Usage: new-task.sh "<title>" <owner-agent> [milestone] [depends_on]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
title="${1:?title}"; owner="${2:?owner agent}"; milestone="${3:-}"; deps="${4:-}"
mkdir -p "$ROOT/tasks"
last=$(ls "$ROOT/tasks" 2>/dev/null | sed -n 's/^T-\([0-9]\{4\}\).*/\1/p' | sort | tail -1 || true)
id=$(printf "T-%04d" $((10#${last:-0} + 1)))
slug=$(printf '%s' "$title" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]\{1,\}/-/g; s/^-//; s/-$//' | cut -c1-40)
f="$ROOT/tasks/$id-$slug.md"
now=$(date -u +%Y-%m-%dT%H:%MZ)
q_title=${title//\"/\\\"}
cat > "$f" <<TASK
---
id: $id
title: "$q_title"
owner: $owner
status: todo
milestone: "$milestone"
depends_on: "$deps"
created: $now
updated: $now
---
# $id: $title

## Goal
_One or two sentences: what outcome, and why._

## Inputs (read these first)
-

## Outputs (files this task must produce or change)
-

## Acceptance criteria
- [ ]

## Notes
TASK
echo "$id $f"
