#!/usr/bin/env bash
# Set task status. Usage: set-status.sh T-0007 <todo|in_progress|in_review|blocked|done|cancelled>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
id="${1:?task id}"; st="${2:?status}"
case "$st" in todo|in_progress|in_review|blocked|done|cancelled) ;; *) echo "invalid status: $st" >&2; exit 1;; esac
f=$(ls "$ROOT"/tasks/"$id"-*.md 2>/dev/null | head -1 || true)
[ -n "$f" ] || { echo "no such task: $id" >&2; exit 1; }
now=$(date -u +%Y-%m-%dT%H:%MZ)
awk -v st="$st" -v now="$now" '/^---$/{c++} c==1&&/^status:/{print "status: " st; next} c==1&&/^updated:/{print "updated: " now; next} {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
echo "$id -> $st"
