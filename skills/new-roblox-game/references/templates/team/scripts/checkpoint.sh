#!/usr/bin/env bash
# Append a timestamped checkpoint to your worklog so a restart can resume. Usage: checkpoint.sh T-0007 <agent> "what just happened"
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
id="${1:?task id}"; agent="${2:?agent}"; msg="${3:?message}"
w="$ROOT/worklogs/$id.$agent.md"
[ -e "$w" ] || { echo "no worklog; run start-work.sh first" >&2; exit 1; }
now=$(date -u +%Y-%m-%dT%H:%MZ)
echo "- $now $msg" >> "$w"
echo "checkpoint saved"
