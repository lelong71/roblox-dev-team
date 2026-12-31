# Changelog

All notable changes to this plugin. Versions follow semver and match `.claude-plugin/plugin.json`.

## 0.1.0 - 2026-12-30
Initial release.

- Nine agents: producer (lead), game-researcher, game-designer, architect, server-engineer, client-engineer, tools-engineer, qa-reviewer, monetization-specialist.
- `new-roblox-game` skill: scaffolds a new game (rules, ownership, docs templates, genre playbook).
- `adopt-roblox-game` skill: read-only survey of an in-progress repo; builds as-built docs, baseline worklogs, status, and a backlog without touching game code.
- `resume-roblox-team` skill: rebuilds project state from files after a restart.
- Durable `team/` handoff system: task files, per-agent worklogs and inboxes, Producer-owned status, helper scripts.
- Genre playbooks: RPG and word game, plus a template.
- Known limits: scripts are tested; full multi-agent flows have not been exercised on a real game. Agents cannot run Roblox Studio.
