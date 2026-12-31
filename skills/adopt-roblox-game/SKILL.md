---
name: adopt-roblox-game
description: Bootstraps the roblox-dev-team onto an existing, in-progress Roblox game. Surveys the repo, reverse-engineers as-built architecture and design, audits risks, and seeds team/ worklogs, status, and a backlog without changing game code. Use when the user says "I already have a game", "adopt this project", "bring the team into my existing repo", "I'm in the middle of developing", "onboard the team to this codebase", or runs the team in a folder that has Roblox code (Rojo project, .lua/.luau files) but no team/ directory.
---

# Adopt an Existing Roblox Game

Goal: make a half-built game resumable by the team without disturbing it. Everything the team learns lands in files (`docs/`, `team/`) so any future session can continue. **Never modify `src/` or any existing game file during adoption.** Never overwrite existing docs, `CLAUDE.md`, or configs.

## 0. Preconditions
- Confirm the working folder is the game repo root. Run `git status --short`; if there are uncommitted changes, tell the user and suggest committing or stashing first. Suggest doing adoption on a branch (`adopt/roblox-dev-team`) so it's one reviewable commit.
- If the project has **no source files**, only a binary `.rbxl`/`.rbxm` place or model, stop: the team can't read binary places. Ask the user to convert it to files, for example with Rojo's `syncback` command in a recent Rojo version (have `tools-engineer` verify the exact command in current Rojo docs) or by exporting a `.rbxlx`. Offer to continue once files exist.
- If the game is live with real players, say so in STATUS.md and treat data schema and remotes as high-risk to change.

## 1. Ask once (AskUserQuestion, one call)
Game name and genre (infer from the repo and propose it); the stage (prototype, alpha, live with players); and what the user wants next. Infer everything else.

## 2. Scaffold in merge mode
Follow the `new-roblox-game` scaffold (`${CLAUDE_PLUGIN_ROOT}/skills/new-roblox-game/references/templates/`) with these differences:
- Copy `team/` (PROTOCOL.md, STATUS.md, scripts/), create `team/inbox/<agent>/processed/` for producer, game-researcher, game-designer, architect, server-engineer, client-engineer, tools-engineer, qa-reviewer, monetization-specialist, and `human`, plus `tasks/` and `worklogs/`. `chmod +x team/scripts/*.sh`.
- Copy a docs template **only if that file doesn't exist**. Copy the chosen genre playbook to `docs/genres/` (if the genre has none, note it and have `game-researcher` draft one later).
- If `CLAUDE.md` exists: append a clearly delimited `## Roblox Dev Team` section (markers `<!-- roblox-dev-team:start -->` / `<!-- roblox-dev-team:end -->`) containing the team table, pipeline, domain rules, and the durable-handoff section from the template. Do not alter the existing content. If it doesn't exist, use the template.
- **Adapt the repo layout** in `CLAUDE.md` and the ownership table to the project's **actual** structure (read the Rojo project file); do not impose `src/server|client|shared` on a repo that uses something else. Existing conventions win.
- Do not create `src/` folders if the repo already has a layout.

## 3. Survey (deterministic facts)
`mkdir -p docs/baseline && bash ${CLAUDE_PLUGIN_ROOT}/skills/adopt-roblox-game/scripts/survey.sh . > docs/baseline/repo-survey.md`. Read it. Note the genre signals, size, tooling present, number of remotes, persistence approach, and hotspots.

## 4. Create the baseline tasks (milestone `M0 Adoption`)
Read `${CLAUDE_PLUGIN_ROOT}/skills/adopt-roblox-game/references/baseline-tasks.md`. Create tasks B1 to B5 with `team/scripts/new-task.sh "<title>" <owner> M0`, copying each spec's Goal, Inputs, Outputs, and Acceptance into the task file. Mark B1 for yourself (`start-work.sh T-xxxx producer`).

## 5. Dispatch in parallel
B2 (architect), B3 (game-designer), B4 (qa-reviewer), and B5 (tools-engineer) are independent and read-only, so launch them concurrently. Prompt each briefly: "Work on T-xxxx. Follow the team protocol. Read-only on source; cite file paths; mark anything unprovable as UNKNOWN." Meanwhile do B1 from `git log`.

## 6. Reconcile and verify
- Confirm each agent produced its output files, worklog, and handoff message. Spot-check a few citations against the code (open the cited file:line). Resolve contradictions between architect, designer, and QA outputs by checking the code.
- Collect every `UNKNOWN` and `question` into `team/inbox/human/`. Ask the user the few that matter most now.
- Analysis tasks don't need a QA review gate; set them `done` once outputs are verified. Leave docs headed `Status: inferred from code, unverified by owner` until the user confirms or corrects them.

## 7. Seed the backlog (do not start it)
Create `todo` tasks under milestone `M1` from: critical and high QA findings; tooling gaps from B5; clusters of TODO/FIXME; design gaps versus the genre playbook; and the user's stated next goal. Each gets an owner, inputs, outputs, and acceptance criteria. Order them by risk then value.

## 8. Write STATUS.md and report
Fill `team/STATUS.md`: current state in plain language, stage and live status, in-flight branches and uncommitted work (from B1), M0 complete, proposed M1 with the top tasks, unknowns needing the human. Report to the user in a short summary: what the game appears to be, the biggest risks found, what you need them to confirm, and the proposed first task. Suggest committing `docs/` and `team/` on the adoption branch.

## Rules
- Evidence over assumption: every claim cites a file. Label inference as inference.
- Respect existing conventions and tooling; propose changes as tasks, never apply them during adoption.
- Don't paste large code blocks into docs; cite paths.
- Agents can't run Studio. Anything needing in-engine verification goes to `docs/playtest-checklist.md`.
- If the repo is large, have agents sample by hotspot (most-changed files, largest files, network surface) and say what they did not cover.
