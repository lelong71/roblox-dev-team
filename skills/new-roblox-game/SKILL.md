---
name: new-roblox-game
description: Scaffolds a Roblox game project for the roblox-dev-team agents. Use when the user wants to start a new Roblox game, set up the Roblox dev team in a repo, add the Roblox agent team to an existing game folder, or switch/add a genre playbook (RPG, word game, etc.). Trigger phrases include "new Roblox game", "set up the Roblox team", "initialize Roblox project", "install the dev team in this game", "add a genre playbook".
---

# New Roblox Game Scaffold

Set up the current working folder so the roblox-dev-team agents can build a game in it. This skill is idempotent: never overwrite an existing file without asking.

## Steps

1. **Gather inputs** (skip any already stated):
   - Game name.
   - Genre. Offer the playbooks in `${CLAUDE_PLUGIN_ROOT}/skills/new-roblox-game/references/genres/` (list the files, excluding `_template.md`). If the genre has no playbook, say so and create one from `_template.md` after the scaffold, filling it by delegating to `game-researcher`.
2. **Existing game?** If the folder already contains Roblox code (a Rojo project file or `.lua`/`.luau` files) or an in-progress game, stop and use the `adopt-roblox-game` skill instead. It scaffolds in merge mode and reverse-engineers what exists. Only continue here for a new, empty project.
3. **Inspect the target folder.** If `CLAUDE.md`, `docs/`, or `src/` already exist, list what exists and ask whether to merge, skip those files, or stop. Never delete or overwrite silently.
4. **Copy templates** from `${CLAUDE_PLUGIN_ROOT}/skills/new-roblox-game/references/templates/` into the target:
   - `CLAUDE.md`, `README.md`, and `docs/*` (GDD, ARCHITECTURE, playtest-checklist, decisions template).
   - The whole `team/` folder (PROTOCOL.md, STATUS.md, tasks/, worklogs/, scripts/). Run `chmod +x team/scripts/*.sh` afterward.
   - Replace placeholders: `{{GAME_NAME}}`, `{{GENRE}}` (display name), `{{GENRE_FILE}}` (playbook filename, e.g. `rpg.md`).
5. **Copy the chosen genre playbook** to `docs/genres/<file>`. If multiple genres, copy each.
6. **Create inbox folders** `team/inbox/<name>/processed/` for each of: producer, game-researcher, game-designer, architect, server-engineer, client-engineer, tools-engineer, qa-reviewer, monetization-specialist, and `human` (no `processed/` needed for human is fine, but create it for consistency). Add `.gitkeep` files.
7. **Create empty source folders** `src/server`, `src/client`, `src/shared`, and `docs/research`, `docs/reviews`, `docs/design`. Add a `.gitkeep` to each empty one.
8. **Do not copy agents.** They come from the plugin and are available as `roblox-dev-team:<agent>`. Mention this to the user, and note that agent names are prefixed.
9. **Report** what was created and suggest a first prompt, and tell the user to run the Producer as the main session. For example: "Have tools-engineer set up Rojo and the check script, then have game-researcher brief me on top games in this genre."

## Notes

- Keep user-facing output short and plain. Do not dump file contents.
- Agents in this plugin read the project's `CLAUDE.md` for rules and ownership, so that file must exist before delegating work.
- To add a genre later, copy another playbook into `docs/genres/` and update the genre line in `CLAUDE.md`.
