# lean-orchestrator

A Claude Code skill for doing large, multi-phase coding work (ports, audits, refactors, test passes) without burning through your usage.

Born from a long mod-porting project where usage drained in hours. These habits cut it to something that lasts:

- **Main session orchestrates, the right worker does the work.** It sizes each task and spends tokens only where a mistake is costly: Haiku for mechanical jobs, one specialist for code, a team with a tester when it matters.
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
3. Cuts the work into batches, sizes each one (see "Who gets called") and gives it to the matching worker; each batch only compiles and runs its own unit tests.
4. Runs the expensive test once at the end and fixes what it finds in one batch.
5. Moves to a fresh session ("read BRIEF.md and continue") when the chat gets long, instead of dragging the history along.

## Install

As a plugin:

```
/plugin marketplace add Xmilon/lean-orchestrator
/plugin install lean@lean-orchestrator
```

The plugin is the recommended way: `/lean:go` uses the coder profiles in `agents/`, which a copy of `skills/` alone does not include.

## Use

Three slash commands:

| Command | What it does |
|---|---|
| `/lean:go <task>` | Starts working right away. The main session decides who each task needs: itself, a cheap worker, one specialist coder, or a team with a tester. Also loads when you say "pull up the coders", "pull up the programmers" or "my usage drains fast, do this cheaper". |
| `/lean:council <question>` | For hard decisions: 4-6 subagents with different roles and personalities (always a skeptic, a pragmatist and a researcher, plus architect, ...) give independent positions, the researcher verifies the facts, they debate in `COUNCIL.md`, and the main chat asks you their questions. Ends with a decision, the dissent, and what stayed unknown. Also loads by itself for complex either/or calls. |
| `/lean:plan <task>` | Plans first: cheap check pass, `BRIEF.md` with batches and the end test, up to 3 questions. Stops. On your OK it runs the plan with the lean rules. Only runs when you type it. |

Continue later in a fresh session with: "read BRIEF.md and continue".

## Who gets called

| Level | When | Who |
|---|---|---|
| 0 | a few tool calls settle it | main session |
| 1 | mechanical or well specified | one cheap worker |
| 2 | one specialty, real judgement | one specialist |
| 3 | specialties that depend on each other, or a costly mistake (security, user data, a release) | a team with a tester, and the council for critical findings |

The level is set per task, and goes up or down as the work shows what it needs. You can always name a coder or a model yourself.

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

How a team (level 3) works:

1. The main session splits the job into tasks on a board (`TEAM.md`), with an owner, files and dependencies for each. It calls only the coders the job needs.
2. Tasks that need each other run in order. Independent ones run side by side, at most 3 at once. Coders can start helpers of their own and message the main session or each other.
3. The tester picks tests that fit the change. Clear bugs go straight back to their coder.
4. Something critical goes through the main session to the council. Its decision becomes new tasks, and the cycle starts again, at most 3 times before you are asked.
5. The project's README gets a "Project log": what went wrong and how it was fixed, what to overlook, what to skip, known faults left open with the reason, and how to continue. Unfixed security holes are told to you and kept out of public files.

A team uses more tokens than a single worker, because several agents run and some use Opus. That is why only level 3 work gets one.

## How it learns

Lessons carry over between prompts, sessions and projects:

- **This job:** the Lessons section of `BRIEF.md` or `TEAM.md`.
- **This project:** the "Project log" in its README.
- **All projects:** `~/.lean/lessons/`, one short file per role plus `shared.md`. The main session reads them and passes each coder the ones that fit its task.

Lessons come from real failures and from your corrections. A fault the tester finds becomes a rule for the coder who made it, and a fault the tester missed becomes a rule for the tester. Each file holds at most 20 lines; wrong or useless lessons are removed. A lesson that keeps coming back is suggested to you as a change to the plugin.

The files stay on your machine and should hold no project names, code or secrets. Read, edit or delete them any time. This is written advice, not model training: it prevents known mistakes from repeating, and it does not make the model smarter.

## Testing the plugin itself

`evals/` holds five test cases: the right skill and team size for a request, no team for small or unrelated questions, and whether the tester finds planted faults. Run them after changing the plugin or when a new model comes out. Every run uses your plan or API budget.

```
claude plugin eval . --scaffold --runs 1 --ablation none --no-publish --allow-tools "Bash(python3:*)"
```

- Leave out `--runs 1 --ablation none` to compare with and without the plugin, three runs each.
- When lean gets something wrong on real work, add that as a case.
- With a new model, remove one rule at a time and run the suite again. Rules the model no longer needs only cost tokens.

First results (2026-12-24, Sonnet): all five cases passed, one run each. Planted faults, three runs each way: 1.00 with the plugin, 0.83 without, at about 3 times the cost. That is a small sample on an easy case, so it is a hint and not proof.

## Project log

Last updated: 2026-12-24, version 0.9.0. Tested with Claude Code 2.1.358. On 0.9.0: the five cases in `evals/`. On 0.8.0: a user correction in one project was saved and applied by a coder in another project, in a new session. On 0.7.0: "pull up the coders", the level chosen for six sample jobs (dry run), and one level 0 fix. On 0.6.0, before the team became part of `/lean:go`: helpers, messages between coders, and one small job with two parallel coders, the tester, a fix and the README log.

### What went wrong and how it was fixed
- **One refused shell command stopped a coder and the tester from running any test.** Cause: they chained many commands into one call, and the rule said to stop when refused. Fix: one simple command per call, and allowed checks still have to run (`skills/go/references/team-rules.md`).
- **A major fix was not retested by the tester.** Fix: the tester is now resumed after major fixes too.
- **Coders started together don't know each other's agent id.** Fix: the lead writes the ids on the board right after starting them.

- **Saved lessons did not reach the coders.** Cause: they read `~/.lean` through the shell, which was refused outside the project. Fix: the main session reads them with the Read tool and passes on the ones that fit. If that is refused too, the job runs without lessons and says so.
- **A correction almost went into the user's global `CLAUDE.md`.** Fix: lessons only go to `~/.lean/lessons/` unless the user asks for that file.

### Safe to overlook
- A coder may report twice when an answer from another coder arrives late. The latest report counts.
- `claude plugin validate` warns about a missing icon, author and marketplace description.

### Known gaps
- **The full loop from a critical finding to the council and back has not been run on a real job.** Reason: the test job had no critical fault. To continue: run `/lean:go` on a project with a planted data-loss bug and check that `COUNCIL.md` and new tasks on the board appear.
- **The 0.9.0 team rules (reviewing "done when" first, failed attempts on the board, splitting a shared bug) have not run on a real level 3 job.** To continue: watch the first one and check `TEAM.md`.
- **It is not measured whether lessons improve results over time.** To continue: compare tester findings per job before and after a few weeks of use.
- **Lessons from tester findings and council decisions have not been seen on a real job.** Only a user correction and a start-up problem have produced one so far.
- **The first two rule fixes above were made after the test job** and have not been run again.

## License

MIT
