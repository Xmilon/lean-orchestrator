---
name: plan
description: Plan-first variant of lean (go). Writes the brief and batch plan, asks only the questions that change it, then stops for the user's OK; after the OK it runs the plan with the lean rules. Use when the user types /lean:plan or asks to "plan it first, then do it cheaply".
argument-hint: "<task to plan>"
disable-model-invocation: true
---

# Lean orchestrator: plan first

Task: $ARGUMENTS

Follow the rules of the `go` skill in this plugin (roles, brief file, evidence for "missing", batches, one test at the end, no polling). This variant adds a hard stop between planning and doing.

## Phase 1: plan (cheap, no changes)

1. Read the saved lessons for the lead (`go` skill, section 10), then only what the plan needs: the project's own rules (README, CLAUDE.md, contributing notes), the files the task names. Delegate wide searches to one Haiku subagent; don't read the codebase yourself.
2. If the task is a list of gaps/items: run the cheap check pass now (read-only), with evidence for every "missing" claim, and re-check those claims. Plans built on unchecked "missing" items waste most of their budget.
3. Write `BRIEF.md` next to the work (template: the `go` skill's `templates/BRIEF.md`) with:
   - goal and "done when"
   - the checklist table, filled
   - batches: exact files each touches, its level and which worker and model run it (`go` skill, section 1), what it checks (compile + affected unit tests), one commit each
   - the smoke check every session runs first, and the single end test and what it proves
   - what is out of scope or deferred, and why
   - public or irreversible actions the plan contains (pushes, PRs, releases, messages to others)
4. If the plan hinges on a hard, costly-to-reverse decision with no clear answer, or the user asked for it: settle it first with the `council` skill, then plan on its decision.
5. Ask questions only when the answer changes the plan (scope, a real either/or, a public action). At most 3, each with a recommended default. Everything else: pick the default and write it into the brief.
6. The plan is where the user's review has the most leverage (one bad plan line becomes many bad code lines), so make it precise and checkable.
7. Show the user a short plan summary (batches in one line each, the end test, the questions) and **stop**. Do not edit project files, commit, push or start workers yet.

## Phase 2: do (after the user's OK)

The user's OK (or their answers) is the go-ahead for everything in the brief, including the public actions listed there. Anything new that comes up and is public, irreversible or out of scope still needs a fresh OK.

1. Write the user's answers into the brief.
2. Run the batches with the `go` skill's rules: the worker and level planned for each batch, team mode where a batch is level 3; Status updated after each batch.
3. Run the end test once; one fix batch for what it finds.
4. Report: what landed (commit/PR ids), the test result, what is open. Short.

If the chat gets long between phases, update the brief and continue in a fresh session: "read BRIEF.md and continue (phase 2)".
