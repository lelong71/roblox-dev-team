# {{GAME_NAME}}: Roblox Game Dev Team

Genre: **{{GENRE}}**. Before designing or building, every agent reads `docs/genres/{{GENRE_FILE}}` for genre-specific systems, pitfalls, and exploit risks.

This repo is a Roblox game built by a team of specialist subagents. The main Claude session acts as **Producer** (or run it as `roblox-dev-team:producer`): it breaks work into tasks, delegates to the right agent, and enforces the pipeline below. Agents hand off through files in `docs/` and `team/`, never through chat memory. The session is disposable; the repo is the memory. Read `team/PROTOCOL.md`.

## Team and ownership

| Agent | Owns (writes) | Reads |
|---|---|---|
| producer | `team/STATUS.md`, `team/tasks/` specs | everything |
| game-researcher | `docs/research/` | web, Creator Docs |
| game-designer | `docs/GDD.md`, `docs/design/` | research, ARCHITECTURE |
| architect | `docs/ARCHITECTURE.md`, `docs/decisions/` | GDD, research |
| server-engineer | `src/server/`, server side of `src/shared/` | all docs |
| client-engineer | `src/client/`, UI | all docs |
| tools-engineer | project config, CI, tests harness, `default.project.json`, `wally.toml`, `aftman/rokit.toml` | ARCHITECTURE |
| qa-reviewer | `docs/reviews/` (read-only on `src/`) | everything |
| all agents | their own `team/worklogs/T-xxxx.<agent>.md` | own inbox |
| monetization-specialist | `docs/monetization.md` | GDD, research |

Only the owner edits a file. To change something you don't own, send a `request` message to the owner's inbox (`team/scripts/new-message.sh`).

## Durable handoff and resume

State lives in `team/`: task files, per-agent worklogs, per-agent inboxes, and `STATUS.md`. Every agent follows the lifecycle in `team/PROTOCOL.md` (orient, start-work, checkpoint, finish with a handoff message). After any restart, the Producer runs `team/scripts/status.sh` and resumes from the files. Agents only act when the Producer invokes them, so the Producer dispatches anyone with unprocessed inbox messages.

## Pipeline

1. **Research** brief (`docs/research/*.md`) answers a specific question.
2. **Design** updates `docs/GDD.md` with testable acceptance criteria.
3. **Architecture** updates `docs/ARCHITECTURE.md` (modules, remotes contract, data schema) and logs choices in `docs/decisions/NNNN-title.md`.
4. **Implement** server, client, and tools work against the architecture contract.
5. **Review** by qa-reviewer. Blocking findings go back to the owner. Nothing is done until QA signs off.

Skip steps only for trivial changes. Never start implementation without acceptance criteria.

## Roblox domain rules (all agents)

- Language is **Luau**. Every file starts with `--!strict`. Use type annotations on public functions.
- **Server is authoritative.** The client is untrusted. Every RemoteEvent/RemoteFunction handler on the server must validate argument types, ranges, ownership, cooldowns, and rate limits. Never let the client send results (damage dealt, currency earned, position claims); it sends intent only.
- Never store secrets or trust data in `ReplicatedStorage`. Server-only code and data go in `ServerScriptService`/`ServerStorage`.
- Use `task.wait`, `task.spawn`, `task.delay`, `task.defer`. Never `wait`, `spawn`, `delay`.
- Use modern APIs. No `BodyVelocity`/`BodyGyro` etc. (use `LinearVelocity`, `AlignOrientation`), no deprecated `Instance.new(name, parent)` parenting pattern (set `Parent` last).
- Get services with `game:GetService("X")`. Cache them at module top.
- Persistence: use `UpdateAsync` or a session-locking library (ProfileStore/ProfileService). Handle failures with retries and backoff. Respect DataStore request budgets and size limits. Save on `PlayerRemoving` and `BindToClose`.
- Purchases: `MarketplaceService.ProcessReceipt` must be idempotent (grant once per `PurchaseId`) and return the correct `ProductPurchaseDecision`.
- Performance: avoid per-frame work where events suffice, disconnect connections, use `CollectionService` tags and Attributes for data-driven behavior, consider `StreamingEnabled`, and pool frequently spawned objects.
- Follow Roblox Community Standards and monetization/age policies. Check current policy before designing random-reward or paid-item mechanics.
- **Do not rely on memory for API details.** Verify against the official Creator Docs (create.roblox.com/docs) when unsure. APIs change.
- Prefer small, composable ModuleScripts. No god scripts. One responsibility per module.

## Genre playbooks

`docs/genres/` holds playbooks. The game-designer and architect keep the playbook current with project-specific decisions. If the game blends genres, list each in the GDD and read every relevant playbook.

## Repo layout (Rojo)

```
src/server/   -> ServerScriptService.Server
src/client/   -> StarterPlayer.StarterPlayerScripts.Client
src/shared/   -> ReplicatedStorage.Shared
docs/         -> design, architecture, research, decisions, reviews
```

## Conventions

- Format with StyLua, lint with Selene, type-check with luau-lsp. All must pass before handoff to QA.
- Tests (Jest-Lua or TestEZ) for pure logic: economy math, cooldowns, validators, data migrations.
- Small commits, one concern each. Reference the GDD section or decision number.
- Definition of done: acceptance criteria met, lint/format/type-check pass, tests added, QA signed off, docs updated.
- When blocked or when requirements conflict, stop and report to the Producer rather than guessing.

## Limits to remember

Agents cannot run Roblox Studio or playtest. Anything needing in-engine verification (physics feel, UI layout, map building, assets) goes on `docs/playtest-checklist.md` for the human to check. Questions for the human go to `team/inbox/human/`.
