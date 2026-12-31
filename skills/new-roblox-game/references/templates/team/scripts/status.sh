#!/usr/bin/env bash
# Print the team's current state from files. Run at the start of every session.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
get() { awk -v k="$1" '/^---$/{c++} c==1 && $0 ~ "^"k":" {sub(/^[^:]*: */,""); sub(/^"/,""); sub(/"$/,""); gsub(/\\"/,"\""); print; exit}' "$2"; }
echo "== TASKS =="
found=0
for f in "$ROOT"/tasks/T-*.md; do
  [ -e "$f" ] || continue; found=1
  id=$(get id "$f"); st=$(get status "$f"); ow=$(get owner "$f"); ms=$(get milestone "$f"); ti=$(get title "$f")
  last=$(cat "$ROOT"/worklogs/"$id".*.md 2>/dev/null | grep '^- 20' | tail -1)
  printf "%s  %-11s  %-22s  %-10s  %s\n" "$id" "$st" "$ow" "${ms:--}" "$ti"
  [ -n "$last" ] && echo "      last checkpoint: ${last#- }"
  if [ "$st" = in_progress ] && ! ls "$ROOT"/worklogs/"$id".*.md >/dev/null 2>&1; then echo "      ! in_progress but no worklog (stale? re-dispatch)"; fi
done
[ $found = 0 ] && echo "(no tasks yet)"
echo; echo "== UNPROCESSED INBOX =="
any=0
for d in "$ROOT"/inbox/*/; do
  [ -d "$d" ] || continue; who=$(basename "$d")
  files=$(ls "$d"*.md 2>/dev/null)
  [ -n "$files" ] || continue; any=1
  echo "[$who] $(echo "$files" | wc -l | tr -d ' ') message(s)"
  for m in $files; do echo "   $(basename "$m")  <- $(get subject "$m")"; done
done
[ $any = 0 ] && echo "(inboxes empty)"
echo; echo "== GIT =="
if git -C "$ROOT/.." rev-parse >/dev/null 2>&1; then
  echo "branch: $(git -C "$ROOT/.." rev-parse --abbrev-ref HEAD 2>/dev/null)  uncommitted files: $(git -C "$ROOT/.." status --short | wc -l | tr -d ' ')"
  git -C "$ROOT/.." log --oneline -3 2>/dev/null
else echo "(not a git repo)"; fi
