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

Or copy both folders in `skills/` (they become `/go` and `/plan`; `/plan` may clash with other commands, so the plugin is better) into `~/.claude/skills/` (personal) or `.claude/skills/` (one project).

## Use

Three slash commands:

| Command | What it does |
|---|---|
| `/lean:go <task>` | Starts working right away with the lean rules. Also loads by itself when you say things like "my usage drains fast, do this cheaper". |
| `/lean:council <question>` | For hard decisions: 4-6 subagents with different roles and personalities (always a skeptic, a pragmatist and a researcher, plus architect, ...) give independent positions, the researcher verifies the facts, they debate in `COUNCIL.md`, and the main chat asks you their questions. Ends with a decision, the dissent, and what stayed unknown. Also loads by itself for complex either/or calls. |
| `/lean:plan <task>` | Plans first: cheap check pass, `BRIEF.md` with batches and the end test, up to 3 questions. Stops. On your OK it runs the plan with the lean rules. Only runs when you type it. |

Continue later in a fresh session with: "read BRIEF.md and continue".

## License

MIT
