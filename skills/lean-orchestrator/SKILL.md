---
name: lean-orchestrator
description: Run big multi-step coding work (ports, refactors, API audits, test passes) on a tight usage budget. The main session plans, reviews and talks; one cheap subagent at a time does the work; a brief file carries state between fresh sessions; checks are cheap and batched, tests run once per batch. Use when the user says their usage drains fast, asks to "do it faster/cheaper", runs long sessions with many agents, or starts work that will span several phases or sessions.
argument-hint: "<task>"
---

# Lean orchestrator

Task (if given with /lean-orchestrator): $ARGUMENTS

Want a plan and an OK step before any change? Use `/lean-orchestrator-plan` instead.

Spend tokens where judgement is needed. Everything else goes to the cheapest worker that can do it, once.

## 1. Roles

- **Main session = orchestrator.** Plans, writes briefs, reviews results, talks to the user. It does not grep a codebase, read build logs or drive a game/app itself unless the job is a few tool calls.
- **Workers = subagents.** ONE at a time (parallel agents multiply cost and fight over CPU, builds and test windows). Pick the cheapest model that can do the job:
  | Job | Model |
  |---|---|
  | grep, inventory, "does X exist", renames, merges, mechanical edits, data generation | Haiku |
  | writing or fixing real code, driving a test harness, debugging | Sonnet |
  | architecture calls, reviewing a risky diff | main session |
- **Resume, don't restart.** A worker killed by a rate limit or crash keeps its transcript: message it to continue. A new agent re-reads everything.
- **Reuse the agent that has context** for follow-ups on the same files (a quick "now also verify X" costs far less than a fresh brief).

## 2. State lives in a brief file, not the chat

Long chats are the most expensive thing there is: every turn re-reads them.

- Write the task to a markdown brief (template: `templates/BRIEF.md`): goal, rules, the step list, a checklist table, a **Status** section.
- Every worker and every phase appends 1-3 lines to Status (what landed, commit/PR ids, what is open).
- When the chat gets long or a phase ends: update the brief, then start a **fresh session** whose prompt is "read BRIEF.md and continue". Don't fork a long conversation.
- Keep a one-page `HANDOFF.md` for the whole project: rules that changed, what is running, open items.

## 3. Check before you build (and make "missing" prove itself)

- Step one of any gap list / audit / port is a single read-only pass by a cheap worker that fills the checklist table: exists already? claimed by someone else (open issue/PR)? where would it live? is it really a bug on our side?
- **A "MISSING" verdict needs evidence**: the searches run (symbols, trait methods, host/context methods, re-exports, docs) and where they came up empty. Cheap models miss methods that live on a different trait or type than expected. Before writing any new code, have the next worker re-check every MISSING item with that rule. In practice a large share of "gaps" turn out to exist.
- Items claimed by others: don't duplicate; note them.

## 4. Batch the work, test once

- Group items that touch the same area into one batch = one worker run = one PR/commit set.
- Per batch: compile + the affected unit tests only. No workspace-wide test runs.
- Expensive tests (in-game, UI, end-to-end, screenshots): **once at the end** for all batches, or once per large batch. Not per item.
- Repeated mechanisms (100 spells, 50 endpoints, 30 screens): test **one representative per mechanism**. If it passes, leave the rest alone. Only items with a unique mechanism get their own check.
- Fix what the end test finds in one follow-up batch.

## 5. No idle spending

- Never poll. No sleep loops, no "are you done?" messages, no monitors re-armed every N minutes while nothing happens. Use completion notifications; run long commands in the background.
- Chat/inbox listeners log to a file; read the file when the user speaks, not on a timer.
- One build at a time, capped jobs (e.g. `CARGO_BUILD_JOBS=4`), a shared target dir, the fast profile, `check` before `build`.
- Delete scratch build caches once a batch is pushed.

## 6. Briefs that don't waste a worker

A good brief is short and complete:
- Goal and "done when".
- Exact paths, branches, commands, env (build flags, target dir).
- The project's hard rules inline (commit sign-off, no force-push, what is private, what must never be published, what needs the owner's OK).
- What NOT to do (no wide test runs, no public comments, no touching unrelated files).
- "If a permission check refuses a command: stop and report the exact command. Don't work around it."
- Report format: **short**, facts only: what changed (commit ids), checks run + results, paths to evidence, what is not done. Cap it (~15 lines).

## 7. Review cheaply

- Read the worker's report, then verify only the claims that matter: the commit exists, the PR is open, one screenshot actually shows the thing. Don't re-read the whole diff unless it is risky.
- Never relay a worker's "done" as done without that spot check.
- Public actions (pushes to public repos, PRs, releases, chat messages to other people): check for private data and licence problems first (e.g. third-party assets in screenshots).

## 8. Decision gates

Stop and ask the user only for: public/irreversible actions they have not already ordered, scope changes, and real either/or choices. Everything else: pick the sensible default, say it in one line, keep going. A worker waiting on a question it could answer itself is pure waste.

## 9. Reply style

Terse. Answer first. Status updates in one or two lines. No recaps of what the user just read.

## Quick start

1. Copy `templates/BRIEF.md` next to the work, fill goal, rules, checklist.
2. Cheap check pass (Haiku) fills the table, with evidence for every MISSING.
3. Re-check MISSING items, then cut batches.
4. One worker per batch, compile + unit tests only, Status updated.
5. One end test. One fix batch.
6. Fresh session whenever the chat gets long: "read BRIEF.md and continue".
