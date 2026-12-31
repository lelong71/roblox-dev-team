# roblox-dev-team

A reusable team of specialist agents for building Roblox games.

## Agents
producer (lead), game-researcher, game-designer, architect, server-engineer, client-engineer, tools-engineer, qa-reviewer, monetization-specialist. In Claude Code and Cowork they appear prefixed with the plugin name, e.g. `roblox-dev-team:architect`.

## Skills
- `new-roblox-game` scaffolds the current folder: `CLAUDE.md` (rules, ownership, pipeline), `docs/` templates, the `team/` handoff system, `src/` layout, and a genre playbook (RPG, word game, or your own).
- `adopt-roblox-game` brings the team into an in-progress game without touching your code: it runs a read-only repo survey, has the architect, designer, QA and tools agents reverse-engineer the as-built state (marked unverified until you confirm), writes the baseline worklogs and `STATUS.md`, and seeds a backlog.
- `resume-roblox-team` rebuilds the picture from saved state after a restart and proposes the next step.

## Durable handoff
State lives in `team/` in each game repo: task files, per-agent worklogs, per-agent inboxes, a Producer-owned `STATUS.md`, and helper scripts. Every file has one writer. Agents checkpoint as they work, so interrupted runs resume where they stopped. Agents only act when the Producer invokes them; the Producer is the scheduler. Spec: `team/PROTOCOL.md` (copied into each game).

## Who to talk to
Start with the Producer (the main session). In Claude Code: `claude --agent roblox-dev-team:producer`. It delegates to the specialists; you can also address any specialist directly.

## Usage
1. Install the plugin.
2. Open an empty (or existing) game folder and say: "Set up a new Roblox game, an RPG called X."
3. Follow the pipeline: research, design, architecture, implement, QA.

## Adding a genre
Copy `skills/new-roblox-game/references/genres/_template.md` to a new file, fill it in (the game-researcher can draft it), and it becomes selectable at scaffold time.

## Limits
Agents cannot run Roblox Studio. Playtesting, map building, and assets stay with the human; agents track these in `docs/playtest-checklist.md`.
