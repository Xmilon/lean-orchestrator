# Lean: settings, hooks and evidence

Load this only when you need a setting, a hook or the reason behind a rule. Tags like [S3] point to `SOURCES.md`. Settings change between Claude Code versions: check the linked doc before relying on one.

## Numbers behind the rules

- Agents use ~4x the tokens of chat; multi-agent systems ~15x. Worth it only for high-value, breadth-first work with independent parts; most coding has fewer parallel parts and needs shared context. [S9]
- Token usage alone explained ~80% of performance variance in Anthropic's research eval. More tokens can buy quality; spend them on the hard part, not on re-reading chat. [S9]
- Agent teams: ~7x the tokens of a standard session (teammates in plan mode); cost grows roughly linearly with teammates. Use a team only when workers must talk to each other. [S2][S3]
- Subagents return condensed summaries, "often 1,000-2,000 tokens", after exploring with tens of thousands. [S10]
- Recall drops as context grows ("context rot"). Find the smallest set of high-signal tokens. [S10]
- Community practice: keep context utilization around 40-60%, compact on purpose before it fills. [S16]
- Effort scaling used by Anthropic's research lead: simple fact-finding 1 agent / 3-10 tool calls; comparisons 2-4 subagents / 10-15 calls each. An early failure was spawning 50 subagents for simple queries. [S9]

## Model routing and subagent settings [S1][S3][S4]

- Per agent: frontmatter `model: haiku | sonnet | opus | inherit` (or a full model id). Per call: the `model` parameter.
- Unset model falls back to `CLAUDE_CODE_SUBAGENT_MODEL`, then the parent's model.
- Read-only worker: `tools: Read, Grep, Glob`. Bash can still write files, so that is not a hard guarantee.
- `maxTurns` caps a worker; it returns partial output you can resume. `effort` can be set per subagent.
- `omitClaudeMd: true` for workers that get everything from the brief (skips loading CLAUDE.md).
- Keep agent `description` fields short; they load into every session.
- Resume a worker with `SendMessage` to its id/name; it keeps its full history.
- A fork shares the parent's prompt cache; it uses the parent's model.

## Context and sessions [S3][S4][S5][S6]

- `/clear` between unrelated tasks (free). `/rename` first if you want to `/resume` it later.
- `/compact <focus>` re-reads the whole chat to summarize it: a large request itself. A fresh session from the brief is cheaper.
- A `# Compact instructions` section in CLAUDE.md steers every compaction.
- After `/compact`, the root CLAUDE.md is re-read from disk; instructions given only in chat are lost. The first ~5,000 tokens of each loaded skill survive, so this skill keeps its core rules at the top.
- Re-inject the brief after compaction with a `SessionStart` hook, matcher `compact`, whose stdout Claude receives:
  ```json
  {"hooks":{"SessionStart":[{"matcher":"compact","hooks":[{"type":"command","command":"cat \"$CLAUDE_PROJECT_DIR\"/BRIEF.md 2>/dev/null | head -n 80"}]}]}}
  ```
- Prompt cache lives ~5 min on API keys, ~1 h on subscriptions. After a longer break, the next message re-processes everything at full price. [S5]
- Changing tool definitions invalidates the whole cache; changing the system prompt invalidates system + messages; changing effort/thinking invalidates messages. Cache reads cost ~0.1x base input (less on newer models). [S13]
- `/usage` shows where tokens went, including cache hit rate for the main conversation. `/context` shows what fills the window. [S3]

## CLAUDE.md, memory, skills [S5][S6][S7][S17]

- CLAUDE.md under ~200 lines (community: < 300, ideally ~60). Only what Claude can't read from the repo: test commands, gotchas, undocumented decisions. Longer files reduce adherence.
- Area-specific rules go in `.claude/rules/` with `paths:` frontmatter (load only when matching files are touched). Task procedures go in skills (load only when used).
- `<!-- html comments -->` in CLAUDE.md are stripped before injection: free notes for maintainers.
- Imports (`@file`) don't save tokens: imported files load with the CLAUDE.md that imports them.
- Point at code with `path:line`, not pasted snippets (they go stale). [S17]
- Skills: SKILL.md under 500 lines; long material in linked files; scripts are run, not read into context. `disable-model-invocation: true` for side-effect workflows.

## Hooks: deterministic checks instead of prompt rules [S5][S8][S3]

CLAUDE.md is context, not enforcement. Anything that must always happen goes in a hook.

- Format after every edit (`PostToolUse`, matcher `Edit|Write`):
  ```json
  {"hooks":{"PostToolUse":[{"matcher":"Edit|Write","hooks":[{"type":"command","command":"f=$(jq -r '.tool_input.file_path'); <formatter> \"$f\""}]}]}}
  ```
- Typecheck gate before Claude may stop (`Stop`; exit 2 sends stderr back and Claude keeps fixing): `<typecheck cmd> 1>&2 || exit 2`. Check `stop_hook_active` in the input to avoid loops.
- Trim test output: a `PreToolUse` hook on Bash can rewrite test commands to append `2>&1 | tail -n 100` (via `updatedInput`). [S3]
- Block edits to protected files: `PreToolUse` script that exits 2 with a reason on stderr.
- Hooks don't see files changed through Bash; use a `Stop` hook with `git status --porcelain` if that matters.
- Prefer command hooks; each prompt/agent hook is a model call.

## Long-running work across sessions [S11][S16]

- Anthropic's harness: a first session sets up `init.sh`, a progress file, a feature list (all failing) and an initial commit. Every later session: `pwd`, read progress + `git log`, read the feature list, run `init.sh` + a basic end-to-end check, then work on ONE feature and leave a clean, committed state.
- Feature list in JSON with a `passes` flag; agents may only flip the flag ("unacceptable to remove or edit tests"). JSON is less likely than Markdown to be rewritten by the model. Lean's checklist table follows the same rule.
- Failure modes it fixes: one-shotting the whole job, running out of context mid-feature, a later session seeing progress and declaring victory early, marking features done without end-to-end tests.
- Intentional compaction prompt (community): "Write everything we did so far to progress.md: the end goal, the approach, the steps done, the current failure." [S16]
- Research, then plan, then implement; a human reviews the research and the plan, not every line of code. "A bad line of a plan could lead to hundreds of bad lines of code." [S16]

## Writing briefs (task descriptions) [S9][S12]

- Each worker needs: objective, output format, guidance on tools/sources, clear boundaries. Vague tasks made Anthropic's subagents duplicate each other's work. [S9]
- Large results go to files; the worker returns a short reference. Avoids the "game of telephone" and copying tokens through the lead. [S9]
- Write tool and task descriptions as for a new hire; unambiguous names (`user_id`, not `user`). Absolute file paths removed a whole class of errors. [S12][S14]
- Error messages and truncation notes should tell the agent what to do next (narrower query, next page). [S12]

## Verification [S5][S11][S15]

- Give the worker a check that returns pass/fail. Ask for evidence: the command and its output, not "all tests pass". [S5]
- Writer/reviewer: a separate read-only reviewer; keep "skip style" in its prompt or it invents work. [S5]
- After two failed corrections, `/clear` and write a better prompt instead of a third. [S5]
- Evaluator-optimizer loop (one generates, one critiques) only when there are clear criteria and iteration measurably helps. Add a stop condition (max iterations). [S14]
- Tests are the main signal: without them an agent may claim something works without having tested it. Git is the undo button. [S15]

## Self-improvement [S9][S12]

- Anthropic had Claude read eval transcripts and rewrite flawed tool descriptions; a tool-testing agent's rewrite cut later task time by 40%. Lean version: when a worker fails, fix the brief or the template (Lessons section), not just the run.
- Start prompts minimal; add instructions only for failures you actually observed. [S10]

## Unattended / scripted runs [S5][S4]

- `claude -p ... --allowedTools ... --max-turns N` (and `--max-budget-usd` where available) caps a scripted run. Pilot on 2-3 files before a fan-out.
- One git worktree per parallel task (`claude --worktree <name>`); each worker owns its own files.
