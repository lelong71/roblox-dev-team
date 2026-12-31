# Team protocol: durable handoff and resume

The session is disposable; the repo is the memory. Every agent starts cold, so anything not written to a file here does not exist. A new session can resume by reading this folder.

## Layout

```
team/
  STATUS.md            Producer-owned dashboard (focus, milestones, next actions, human decisions)
  tasks/T-0001-*.md    One file per task: spec + status. Created by the Producer.
  worklogs/T-0001.<agent>.md   Agent-owned progress notes and final handoff. Append-only checkpoints.
  inbox/<agent>/       Messages TO that agent. One immutable file per message.
  inbox/<agent>/processed/     Messages the recipient has acted on.
  inbox/human/         Questions and decisions that need the human.
  scripts/             Helpers. Use them; do not hand-edit state.
```

## Single-writer rule
Every file has exactly one writer, so parallel agents never collide.
- `tasks/*.md` spec and `STATUS.md`: Producer. An owner agent may change only the `status` field of its own task, via `set-status.sh`.
- `worklogs/T-xxxx.<agent>.md`: that agent only.
- `inbox/<to>/*.md`: created by the sender, never edited. The recipient moves it to `processed/` when done.
- Source and docs: per the ownership table in `CLAUDE.md`.

## Task status
`todo` -> `in_progress` -> `in_review` -> `done` (Producer sets `done` after QA approval). Also `blocked` and `cancelled`.

## Message types
`handoff` (work complete, next agent can start) · `request` (please change something you own) · `question` · `answer` · `review` (QA verdict) · `blocker` · `fyi`. `request`, `question`, and `blocker` expect a reply.

## Agent lifecycle (every invocation)
1. **Orient**: read `CLAUDE.md`, your unprocessed `inbox/<you>/`, your assigned task file, and your existing worklog if one exists (you may be resuming a crashed run).
2. **Start**: `team/scripts/start-work.sh T-xxxx <you>`.
3. **Work**, saving a checkpoint after each meaningful step: `team/scripts/checkpoint.sh T-xxxx <you> "what happened"`. Checkpoints are what make a mid-task crash recoverable.
4. **Finish**: fill in the worklog sections (Files changed, Acceptance criteria covered, Open issues, Handoff); `set-status.sh T-xxxx in_review` (or `blocked`); send a `handoff` message to the next agent or the Producer with `new-message.sh`; move handled inbox messages to `processed/`.
5. **Report back** to the Producer in at most five lines: task id, status, files touched, next owner, anything needing a human.

## Producer lifecycle
- **Session start (always)**: run `team/scripts/status.sh`, read `team/STATUS.md`, read `inbox/producer/` and `inbox/human/`, check `git status`. Reconcile: a task `in_progress` with no recent checkpoint or no worklog is stale; re-dispatch it with "resume T-xxxx: read the task, your worklog, and your inbox, then continue".
- **Scheduling**: there is no background process. Agents only act when the Producer invokes them. The Producer must dispatch any agent that has unprocessed inbox messages, and surface `inbox/human/` items to the user.
- **After each delegation returns**: verify the worklog and handoff exist, update task status, refresh `STATUS.md`.
- **Never mark `done`** without a QA `review` message approving the task.

## Git
One branch or worktree per task when agents work in parallel (`task/T-0007-short-name`; recorded in the task file Notes). Commit small, referencing the task id. Commit `team/` along with the work, so history captures decisions and handoffs. Merge only after QA approval.

## What survives a restart
Everything above. What does not: chat context, unsaved reasoning, agent memory. If it matters, it is in a task file, worklog, message, decision record, or commit.
