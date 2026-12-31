# Baseline (adoption) task specs

Use these as the Goal / Inputs / Outputs / Acceptance text when creating the M0 "Adoption" tasks with `team/scripts/new-task.sh`. All baseline tasks are **read-only on `src/`**. Every claim must cite file paths (and line numbers when useful). Anything not provable from the repo is written as `UNKNOWN: <question>` and also sent to `human` as a `question` message. Never invent design intent, numbers, or history.

Shared inputs for all: `docs/baseline/repo-survey.md`, `CLAUDE.md`, `team/PROTOCOL.md`, and `git log` for intent.

## B1 Project history and current state (owner: producer)
- Outputs: worklog `team/worklogs/T-xxxx.producer.md` (timeline of the project from git: phases, major feature landings, active areas, stalled areas, in-flight branches, uncommitted changes) and `team/STATUS.md`.
- Acceptance: timeline cites commits/dates; in-flight work is listed; user's stated goal and stage are recorded.

## B2 As-built architecture (owner: architect)
- Outputs: `docs/ARCHITECTURE.md` (as-built), `docs/decisions/0001-adopted-architecture.md` (records the implicit decisions found: framework, patterns, data layer), worklog.
- Content: service/module map with dependencies; actual Rojo mapping and repo layout; **remote inventory table** (name, direction, payload as used, server handler file:line, validation present? yes/partial/no); data model and persistence approach (library, schema, versioning, save triggers); state ownership; client/server boundary violations; performance-relevant patterns; naming and code conventions actually used.
- Acceptance: every remote found by the survey appears in the table; header says `Status: inferred from code on <date>, unverified by owner`; unknowns listed.

## B3 As-built design (owner: game-designer)
- Outputs: `docs/GDD.md` (as-built), worklog.
- Content: concept and genre as evidenced; core loop; mechanics actually implemented, each with behavior, numbers/constants found (cite file), and **inferred** acceptance criteria clearly marked `(inferred)`; progression and economy tables as coded; onboarding as coded; features that look half-built or dead; gaps versus the genre playbook in `docs/genres/`.
- Acceptance: no mechanic described without a code citation; intent that can't be proven is `UNKNOWN`; header marks it inferred and unverified.

## B4 Baseline audit (owner: qa-reviewer)
- Outputs: `docs/reviews/baseline-audit.md`, worklog.
- Content: findings ranked critical/high/medium/low with file:line, why it matters, suggested owner. Cover: remote validation gaps and trust-the-client logic, duplication and data-loss risks (save triggers, session locking, failure handling), `ProcessReceipt` correctness, deprecated APIs, per-frame/perf smells, leaked connections, god scripts, missing types/tests.
- Acceptance: each critical/high finding has a concrete citation; clearly states what was and wasn't checked; no source edits.

## B5 Tooling assessment (owner: tools-engineer)
- Outputs: worklog and a `handoff` message to producer. **No config changes** in this task.
- Content: what exists (Rojo, Wally, linters, formatter, type-check, tests, CI) vs. what the team protocol needs (`scripts/check.sh`, StyLua, Selene, luau-lsp, tests); how the repo maps to Rojo; gaps ranked; proposed follow-up tasks with effort estimates.
- Acceptance: lists exact tool versions found if pinned; proposes (not applies) changes.
