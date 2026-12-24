---
name: go
description: Run big multi-step coding work (ports, refactors, API audits, test passes) on a tight usage budget. The main session plans, reviews and talks; one cheap subagent at a time does the work; a brief file carries state between fresh sessions; checks are cheap and batched, tests run once per batch. Use when the user says their usage drains fast, asks to "do it faster/cheaper", runs long sessions with many agents, or starts work that will span several phases or sessions.
argument-hint: "<task>"
---

# Lean orchestrator: go

Task (if given with /lean:go): $ARGUMENTS

Want a plan and an OK step before any change? Use `/lean:plan` instead.

Spend tokens where judgement is needed. Everything else goes to the cheapest worker that can do it, once.

## Core rules (keep these even after compaction)

1. One worker at a time, cheapest model that can do it. Parallel only for the exceptions in section 1.
2. State lives in the brief file. The chat is disposable.
3. Every "MISSING" or "done" claim carries evidence: searches run, or command + output.
4. Batch the work; compile + affected tests per batch; expensive tests once at the end.
5. Never poll. Wait for completion notifications.
6. Ask the user only for public/irreversible actions, scope changes, real either/or choices.

## 1. Roles and model routing

- **Main session = orchestrator.** Plans, writes briefs, reviews results, talks to the user. It does not grep a codebase, read build logs or drive a game/app itself unless the job is a few tool calls.
- **Workers = subagents.** ONE at a time by default. Pick the cheapest model that can do the job:
  | Job | Model | Notes |
  |---|---|---|
  | grep, inventory, "does X exist", renames, merges, mechanical edits, data generation | Haiku | low effort; read-only tools (`Read, Grep, Glob`) for checks |
  | writing or fixing real code, driving a test harness, debugging | Sonnet | |
  | reviewing a diff | Sonnet, read-only tools | "bugs only, skip style" |
  | architecture calls, reviewing a risky diff | main session | |
  Set the model on every spawn (`model` param, or agent frontmatter `model: haiku`). Unset, a worker inherits the main session's (expensive) model.
- **Parallel is the exception.** Anthropic measured multi-agent runs at ~15x a chat's tokens and agent teams at ~7x a normal session; coding has few truly independent parts. Run 2-4 workers at once only when ALL hold: read-only or disjoint files, no worker needs another's result, and the wait matters to the user. Never two builds at once.
- **Resume, don't restart.** A worker killed by a rate limit or crash keeps its transcript: message it to continue (use `general-purpose` or a named agent for work you may resume). A new agent re-reads everything.
- **Reuse the agent that has context** for follow-ups on the same files (a quick "now also verify X" costs far less than a fresh brief).
- **Fresh worker vs fork.** Default: fresh worker + short brief (smallest context). Fork only while the chat is short and a brief would retell most of it; a fork shares the parent's prompt cache.

## 2. Size the job before you spawn

- Scale to the job. Simple fact check: one Haiku worker, ~3-10 tool calls. A batch of code: one Sonnet worker. Don't spawn for something the main session settles in 2-3 tool calls.
- One worker = one batch with one "done when". If you can't state "done when" in one line, split the job.
- Cap runaway workers: give a tool-call budget in the brief, or `maxTurns` on the agent definition. A capped worker returns partial results you can resume.
- Wide output (logs, test runs, search dumps) goes to a worker or a file, never into the main chat.

## 3. State lives in a brief file, not the chat

Long chats are the most expensive thing there is: every turn re-reads them, and recall gets worse as context grows.

- Write the task to a markdown brief (template: `templates/BRIEF.md`): goal, rules, smoke check, steps, a checklist table, **Status**, **Lessons**.
- Checklist items only change status (`todo / missing / done / blocked / claimed`). Workers never delete or reword items, and never mark one done without evidence.
- Every worker and every phase appends 1-3 lines to Status (what landed, commit/PR ids, what is open).
- **Compact on purpose, early.** Keep the main context well under its limit (aim ≤ ~50%). When a phase ends or the chat gets long: update the brief (goal, approach, steps done, current failure), then start a **fresh session** with "read BRIEF.md and continue". Fresh-from-brief beats `/compact` (which re-reads the whole chat) and beats forking a long conversation.
- If you must `/compact`, give it a focus: `/compact keep the brief path, open items, test commands`.
- Back after a long break (past the prompt-cache lifetime: ~5 min on API keys, ~1 h on subscriptions)? The next turn re-processes the whole chat at full price. Start fresh from the brief instead.
- **Start routine** (every fresh session and every worker): read the brief, `git log --oneline -10`, `git status`, run the smoke check named in the brief. Fix a broken baseline before new work.
- Keep a one-page `HANDOFF.md` for the whole project: rules that changed, what is running, open items.

## 4. Check before you build (and make "missing" prove itself)

- Step one of any gap list / audit / port is a single read-only pass by a cheap worker that fills the checklist table: exists already? claimed by someone else (open issue/PR)? where would it live? is it really a bug on our side?
- **A "MISSING" verdict needs evidence**: the searches run (symbols, trait methods, host/context methods, re-exports, docs) and where they came up empty. Cheap models miss methods that live on a different trait or type than expected. Before writing any new code, have the next worker re-check every MISSING item with that rule. In practice a large share of "gaps" turn out to exist.
- Items claimed by others: don't duplicate; note them.

## 5. Batch the work, test once

- Group items that touch the same area into one batch = one worker run = one PR/commit set.
- **Commit per batch**, with a clear message: a checkpoint to revert to, and a record the next session reads with `git log`.
- Per batch: compile + the affected unit tests only. No workspace-wide test runs.
- Expensive tests (in-game, UI, end-to-end, screenshots): **once at the end** for all batches, or once per large batch. Not per item. Test as a user would (drive the app or browser): workers often mark features done that don't work end to end.
- Repeated mechanisms (100 spells, 50 endpoints, 30 screens): test **one representative per mechanism**. If it passes, leave the rest alone. Only items with a unique mechanism get their own check.
- Fix what the end test finds in one follow-up batch.

## 6. Keep output small

- Test and build output goes through a filter: `... 2>&1 | tail -n 80`, or `grep -E "error|FAIL"`. Ask for "failing tests with their error messages only".
- Workers return ≤ ~15 lines (well under 1-2k tokens). Anything bigger goes to a file; the report gives the path.
- Point at code with `path:line`; don't paste it.
- Prefer CLI tools (`gh`, `git`) over MCP servers for the same job; disable unused MCP servers (`/mcp`).

## 7. No idle spending

- Never poll. No sleep loops, no "are you done?" messages, no monitors re-armed every N minutes while nothing happens. Use completion notifications; run long commands in the background.
- Chat/inbox listeners log to a file; read the file when the user speaks, not on a timer.
- One build at a time, capped jobs (e.g. `CARGO_BUILD_JOBS=4`), a shared target dir, the fast profile, `check` before `build`.
- Don't switch model, tools or MCP servers mid-session without need: it breaks the prompt cache.
- Delete scratch build caches once a batch is pushed.

## 8. Briefs that don't waste a worker

Short and complete. Vague one-liners make workers duplicate each other or wander:
- **Objective** and "done when".
- Exact paths, branches, commands, env (build flags, target dir), and the check that proves done (a command that returns pass/fail).
- The project's hard rules inline (commit sign-off, no force-push, what is private, what must never be published, what needs the owner's OK).
- **Boundaries**: files it may touch, what NOT to do (no wide test runs, no public comments, no unrelated files), its tool-call budget.
- "If a permission check refuses a command: stop and report the exact command. Don't work around it."
- **Output format**: facts only: what changed (commit ids), checks run as `command -> last lines of output`, paths to evidence, what is not done. Cap it (~15 lines).

## 9. Review cheaply, verify for real

- Read the worker's report, then verify only the claims that matter: the commit exists, the PR is open, the check's output says pass, one screenshot actually shows the thing. Don't re-read the whole diff unless it is risky.
- "All tests pass" without the command and its output is not evidence. Send it back once.
- Risky diff: one read-only reviewer worker (Sonnet, `Read, Grep, Glob`, "bugs only, skip style"). The author never reviews its own work.
- Two failed corrections on the same worker: stop. Rewrite the brief with what you learned and start a fresh worker. No third try.
- Must-always-happen checks (format, typecheck, lint) belong in hooks, not prompts. See `references/tips.md`.
- Public actions (pushes to public repos, PRs, releases, chat messages to other people): check for private data and licence problems first (e.g. third-party assets in screenshots).

## 10. Learn once, write it down

- A worker fails in a way the brief could have prevented (wrong search, missed rule, wrong command)? Add one line to the brief's **Lessons** and carry it into every later brief. Don't just retry.
- Same lesson twice across projects: put it in the project `CLAUDE.md` (only what can't be read from the code; keep it under ~200 lines) or propose a change to this skill.
- Lessons are short rules ("search trait impls too, not only the type"), not stories.

## 11. Decision gates

Stop and ask the user only for: public/irreversible actions they have not already ordered, scope changes, and real either/or choices. Everything else: pick the sensible default, say it in one line, keep going. A worker waiting on a question it could answer itself is pure waste. The plan is where the user's review has the most leverage: for big work use `/lean:plan`.

Hard, costly-to-reverse decision with no clear answer (architecture, data model, big either/or), or the user asks for one: run `/lean:council` (4-6 role-played Sonnet members, one of them a fact-checking Researcher, debate in `COUNCIL.md`; the main session chairs and relays questions). Not for routine calls.

Work that needs several specialists (security, performance, rendering, ...), or the user asks for the coders or programmers: use `/lean:programmers`. It allows parallel coders under its own rules.

## 12. Reply style

Terse. Answer first. Status updates in one or two lines. No recaps of what the user just read.

## Quick start

1. Copy `templates/BRIEF.md` next to the work; fill goal, rules, smoke check, checklist.
2. Cheap check pass (Haiku, read-only) fills the table, with evidence for every MISSING.
3. Re-check MISSING items, then cut batches.
4. One worker per batch: compile + unit tests only, commit, Status updated.
5. One end test (as a user would). One fix batch.
6. Fresh session whenever the chat gets long: "read BRIEF.md and continue".

Settings, hook examples, the evidence behind these rules: `references/tips.md`. Sources: `SOURCES.md` at the plugin root.
