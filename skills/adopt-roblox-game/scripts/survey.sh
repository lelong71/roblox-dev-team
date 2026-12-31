#!/usr/bin/env bash
# Read-only survey of an existing Roblox repo. Usage: survey.sh [repo-path] > docs/baseline/repo-survey.md
# Prints facts only (no interpretation). Safe to run: it never modifies anything.
R="${1:-.}"; cd "$R" || { echo "cannot cd to $R" >&2; exit 1; }
EXC=(-not -path '*/.git/*' -not -path '*/Packages/*' -not -path '*/DevPackages/*' -not -path '*/ServerPackages/*' -not -path '*/node_modules/*' -not -path '*/.claude/*')
FILES=$(mktemp); find . -type f \( -name '*.lua' -o -name '*.luau' \) "${EXC[@]}" 2>/dev/null | sort > "$FILES"
g() { # g <label> <regex> [max]  -> count + sample lines
  local n; n=$(xargs -a "$FILES" grep -En "$2" 2>/dev/null | wc -l | tr -d ' ')
  echo "### $1: $n"; [ "$n" -gt 0 ] && xargs -a "$FILES" grep -En "$2" 2>/dev/null | head -"${3:-8}" | sed 's/^/    /'; echo
}
echo "# Repo survey (facts only)"; echo "Generated: $(date -u +%Y-%m-%dT%H:%MZ)  Path: $(pwd)"; echo

echo "## Git"
if git rev-parse >/dev/null 2>&1; then
  echo "branch: $(git rev-parse --abbrev-ref HEAD 2>/dev/null)   commits: $(git rev-list --count HEAD 2>/dev/null)   uncommitted files: $(git status --short | wc -l | tr -d ' ')"
  echo "first commit: $(git log --reverse --format=%ad --date=short 2>/dev/null | head -1)   last commit: $(git log -1 --format=%ad --date=short 2>/dev/null)"
  echo "authors:"; git shortlog -sn HEAD 2>/dev/null | head -8 | sed 's/^/    /'
  echo "branches:"; git branch -a 2>/dev/null | head -15 | sed 's/^/    /'
  echo "tags:"; git tag 2>/dev/null | tail -5 | sed 's/^/    /'
  echo "last 25 commits:"; git log --format='%ad %h %s' --date=short -25 2>/dev/null | sed 's/^/    /'
  echo "most-changed files (last 200 commits):"; git log -200 --name-only --format= 2>/dev/null | grep -E '\.(lua|luau)$' | grep -Ev '(^|/)(Packages|DevPackages|ServerPackages|node_modules)/' | sort | uniq -c | sort -rn | head -10 | sed 's/^/    /'
else echo "(not a git repo)"; fi; echo

echo "## Project and tooling files"
for pat in 'default.project.json' '*.project.json' 'sourcemap.json' 'wally.toml' 'wally.lock' 'rokit.toml' 'aftman.toml' 'selene.toml' 'stylua.toml' '.stylua.toml' '.luaurc' 'jest.config.lua' 'testez*' 'CLAUDE.md' 'README.md' 'package.json'; do
  find . -maxdepth 3 -name "$pat" "${EXC[@]}" 2>/dev/null | sed 's/^/    /'
done | sort -u
echo "place/model files:"; find . -type f \( -name '*.rbxl' -o -name '*.rbxlx' -o -name '*.rbxm' -o -name '*.rbxmx' \) "${EXC[@]}" 2>/dev/null | sed 's/^/    /'
echo "CI:"; ls .github/workflows 2>/dev/null | sed 's/^/    /'
echo "docs/ listing:"; ls docs 2>/dev/null | head -20 | sed 's/^/    /'; echo
if ls *.project.json >/dev/null 2>&1; then for p in *.project.json; do echo "## Rojo project: $p"; head -80 "$p" | sed 's/^/    /'; echo; done; fi
[ -f wally.toml ] && { echo "## wally.toml"; sed 's/^/    /' wally.toml | head -40; echo; }

echo "## Code size"
echo "lua/luau files: $(wc -l < "$FILES" | tr -d ' ')   total lines: $(xargs -a "$FILES" cat 2>/dev/null | wc -l | tr -d ' ')"
echo "by script kind: server=$(grep -cE '\.server\.luau?$' "$FILES")  client=$(grep -cE '\.client\.luau?$' "$FILES")  init=$(grep -cE '/init(\.[a-z]+)?\.luau?$' "$FILES")  other(modules)=$(grep -vcE '\.(server|client)\.luau?$' "$FILES")"
echo "by directory (files / lines):"
cut -d/ -f1-3 "$FILES" | sort | uniq -c | sort -rn | head -15 | while read -r c d; do l=$(grep "^$d/\|^$d\.lua" "$FILES" | xargs cat 2>/dev/null | wc -l | tr -d ' '); printf "    %-45s %4s files %7s lines\n" "$d" "$c" "$l"; done
echo "largest files:"; xargs -a "$FILES" wc -l 2>/dev/null | grep -v ' total$' | sort -rn | head -10 | sed 's/^/    /'
echo "type strictness: strict=$(xargs -a "$FILES" grep -l -- '--!strict' 2>/dev/null | wc -l | tr -d ' ') nonstrict=$(xargs -a "$FILES" grep -l -- '--!nonstrict' 2>/dev/null | wc -l | tr -d ' ') nocheck=$(xargs -a "$FILES" grep -l -- '--!nocheck' 2>/dev/null | wc -l | tr -d ' ')"
echo "test files: $(grep -cE '\.(spec|test)\.luau?$' "$FILES")"; echo

echo "## Network surface"
g "Remote definitions (Instance.new / names)" 'Instance\.new\("(Remote(Event|Function)|UnreliableRemoteEvent)"' 25
g "Server handlers (OnServerEvent/OnServerInvoke)" 'OnServerEvent|OnServerInvoke' 40
g "Client calls (FireServer/InvokeServer)" ':FireServer\(|:InvokeServer\(' 25
g "Client-bound (FireClient/FireAllClients/OnClientEvent)" ':FireClient\(|:FireAllClients\(|OnClientEvent' 15
echo "## Persistence"
g "DataStoreService/GetDataStore" 'DataStoreService|GetDataStore|GetOrderedDataStore' 8
g "Data calls (UpdateAsync/SetAsync/GetAsync)" ':(UpdateAsync|SetAsync|GetAsync|IncrementAsync)\(' 12
g "ProfileService/ProfileStore/Lapis/DataStore2" 'ProfileService|ProfileStore|Lapis|DataStore2' 6
g "Save-on-exit hooks (BindToClose/PlayerRemoving)" 'BindToClose|PlayerRemoving' 8
echo "## Monetization"
g "MarketplaceService/ProcessReceipt/prompts" 'MarketplaceService|ProcessReceipt|PromptGamePassPurchase|PromptProductPurchase|PromptPurchase' 10
echo "## Risky or deprecated patterns"
g "wait()/spawn()/delay()" '(^|[^.:_[:alnum:]])(wait|spawn|delay)\(' 5
g "Body movers (BodyVelocity/BodyGyro/BodyPosition/BodyForce)" 'Body(Velocity|Gyro|Position|Force|AngularVelocity|Thrust)' 5
g "loadstring/getfenv/setfenv" 'loadstring|getfenv|setfenv' 5
g "Instance.new(class, parent)" 'Instance\.new\("[A-Za-z]+",[^)]+\)' 5
g "RunService per-frame hooks (Heartbeat/RenderStepped/Stepped)" 'Heartbeat:Connect|RenderStepped:Connect|Stepped:Connect' 8
g "TODO/FIXME/HACK/XXX" 'TODO|FIXME|HACK|XXX' 40
echo "## Content/config candidates (data-driven tables)"
find . -type f \( -iname '*config*.lua*' -o -iname '*constants*.lua*' -o -iname '*items*.lua*' -o -iname '*data*.lua*' -o -iname '*balance*.lua*' -o -iname '*settings*.lua*' \) "${EXC[@]}" 2>/dev/null | head -25 | sed 's/^/    /'
echo "## Top-level modules (first 40 lua names)"; head -40 "$FILES" | sed 's/^/    /'
rm -f "$FILES"
