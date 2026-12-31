---
name: resume-roblox-team
description: Resumes the Roblox dev team from saved state after a restart or new session. Use when the user says "where did we leave off", "resume the team", "pick up where we left off", "what's the status", "continue the game project", "catch me up", or starts a session in a folder that already has a team/ directory.
---

# Resume Roblox Team

Rebuild the project picture from files only. Do not rely on chat memory.

## Steps

1. Confirm `team/PROTOCOL.md` and `team/scripts/status.sh` exist in the working folder. If not, say the project hasn't been set up: offer `adopt-roblox-game` if the folder already holds Roblox code, otherwise `new-roblox-game`.
2. Run `bash team/scripts/status.sh`. Read `team/STATUS.md`, every file in `team/inbox/producer/` and `team/inbox/human/`, and the Notes and Goal of any task that is `in_progress`, `blocked`, or `in_review`.
3. Reconcile:
   - `in_progress` task with no worklog, or a last checkpoint that is old relative to the others: treat as interrupted, to be re-dispatched.
   - Agents with unprocessed inbox messages: list them, they need dispatching.
   - `in_review` tasks: need a qa-reviewer pass.
   - Uncommitted changes from `git status`: note them.
4. Report to the user in plain language, at most about ten lines: current milestone and focus, what is done, what is interrupted or blocked, what needs the user's decision (quote `inbox/human/` items), and a proposed next step.
5. On the user's go-ahead, act as the Producer (see `agents/producer.md` for the operating loop): re-dispatch interrupted tasks with "resume T-xxxx: read the task, your worklog, and your inbox, then continue", dispatch agents with unprocessed messages, then refresh `team/STATUS.md`.
