# lean-orchestrator

A Claude Code skill for doing large, multi-phase coding work (ports, audits, refactors, test passes) without burning through your usage.

Born from a long mod-porting project where usage drained in hours. These habits cut it to something that lasts:

- **Main session orchestrates, cheap workers do the work.** One subagent at a time; Haiku for mechanical jobs, Sonnet for code.
- **State in a brief file, not the chat.** Fresh session per phase: "read BRIEF.md and continue".
- **Check before you build, and make "missing" prove itself.** A cheap pass finds what already exists; every "missing" claim needs the searches that came up empty. Most "gaps" in our run already existed.
- **Batch the work, test once.** Compile + unit tests per batch; the expensive test (in-game/UI/e2e) once at the end. One representative per repeated mechanism.
- **No idle spending.** No polling, no re-armed monitors, capped builds, caches cleaned.
- **Short briefs, short reports, cheap reviews.**

## Results (one real project, not a benchmark)

A long Rust mod-porting project on a Claude Pro plan, same work before and after these rules:

| | Before | After |
|---|---|---|
| Usage feel (owner's estimate, not measured) | drained in hours | about **50% fewer tokens** for comparable work |
| 5-hour limit | hit twice in one day with 3 parallel agents + idle monitors | one full phase (audit + 10 fixes + 1 PR + in-game test) at **53%** of the window |
| API-gap audit | 14 "missing" APIs reported by a cheap pass | after the evidence re-check: **1** truly missing (13 already existed, were claimed by others, or were bugs on our side) → 1 PR instead of 4 |
| Test passes | per item | one representative per mechanism; 113 spells covered by ~20 checks |

The biggest single saving was the re-check of "missing" claims: it removed most of the planned code.

## How it works

The skill is instructions, not code. When it loads, Claude:
1. Writes a brief file (goal, rules, checklist, Status) instead of keeping state in the chat.
2. Sends a cheap read-only pass to fill the checklist, then re-checks every "missing" item with evidence.
3. Cuts the work into batches and runs one subagent at a time (Haiku for mechanical, Sonnet for code); each batch only compiles and runs its own unit tests.
4. Runs the expensive test once at the end and fixes what it finds in one batch.
5. Moves to a fresh session ("read BRIEF.md and continue") when the chat gets long, instead of dragging the history along.

## Install

As a plugin:

```
/plugin marketplace add Xmilon/lean-orchestrator
/plugin install lean@lean-orchestrator
```

The plugin is the recommended way: `/lean:programmers` needs the coder profiles in `agents/`, which a copy of `skills/` alone does not include.

## Use

Four slash commands:

| Command | What it does |
|---|---|
| `/lean:go <task>` | Starts working right away with the lean rules. Also loads by itself when you say things like "my usage drains fast, do this cheaper". |
| `/lean:council <question>` | For hard decisions: 4-6 subagents with different roles and personalities (always a skeptic, a pragmatist and a researcher, plus architect, ...) give independent positions, the researcher verifies the facts, they debate in `COUNCIL.md`, and the main chat asks you their questions. Ends with a decision, the dissent, and what stayed unknown. Also loads by itself for complex either/or calls. |
| `/lean:programmers <task>` | A team of specialist coders led by the main session, with a tester. Also loads when you say "pull up the coders" or "pull up the programmers". See below. |
| `/lean:plan <task>` | Plans first: cheap check pass, `BRIEF.md` with batches and the end test, up to 3 questions. Stops. On your OK it runs the plan with the lean rules. Only runs when you type it. |

Continue later in a fresh session with: "read BRIEF.md and continue".

## The programmers

| Coder | Works on | Default model |
|---|---|---|
| core | features, logic, refactors | Sonnet |
| backend | servers, APIs, network | Sonnet |
| data | schemas, migrations, file formats | Sonnet |
| ui | screens, input, accessibility | Sonnet |
| rendering | graphics, shaders, GPU | Opus |
| performance | speed, memory, startup | Opus |
| security | auth, secrets, untrusted input | Opus |
| systems | concurrency, native code, builds, CI | Opus |
| tester | proving the work, finding faults | Sonnet |

1. The main session splits the job into tasks on a board (`TEAM.md`), with an owner, files and dependencies for each. It calls only the coders the job needs.
2. Tasks that need each other run in order. Independent ones run side by side, at most 3 at once. Coders can start helpers of their own and message the main session or each other.
3. The tester picks tests that fit the change. Clear bugs go straight back to their coder.
4. Something critical goes through the main session to the council. Its decision becomes new tasks, and the cycle starts again, at most 3 times before you are asked.
5. The project's README gets a "Project log": what went wrong and how it was fixed, what to overlook, what to skip, known faults left open with the reason, and how to continue. Unfixed security holes are told to you and kept out of public files.

A team uses more tokens than `/lean:go`, because several agents run and some use Opus. Use `go` when one worker at a time is enough.

## Project log

Last updated: 2026-12-24, version 0.6.0. Tested with Claude Code 2.1.358: loading, both trigger phrases, helpers, messages between coders, and one small job with two parallel coders, the tester, a fix and the README log.

### What went wrong and how it was fixed
- **One refused shell command stopped a coder and the tester from running any test.** Cause: they chained many commands into one call, and the rule said to stop when refused. Fix: one simple command per call, and allowed checks still have to run (`skills/programmers/references/team-rules.md`).
- **A major fix was not retested by the tester.** Fix: the tester is now resumed after major fixes too.
- **Coders started together don't know each other's agent id.** Fix: the lead writes the ids on the board right after starting them.

### Safe to overlook
- A coder may report twice when an answer from another coder arrives late. The latest report counts.
- `claude plugin validate` warns about a missing icon, author and marketplace description.

### Known gaps
- **The full loop from a critical finding to the council and back has not been run on a real job.** Reason: the test job had no critical fault. To continue: run `/lean:programmers` on a project with a planted data-loss bug and check that `COUNCIL.md` and new tasks on the board appear.
- **The two rule fixes above were made after the test job** and have not been run again.

## License

MIT
