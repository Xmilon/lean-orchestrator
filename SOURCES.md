# Sources

Research for lean 0.4.0, read 2026-12-13. "Official" = published by Anthropic. Tags are used in `skills/go/references/tips.md`.

| Tag | Source | Official | Used for |
|---|---|---|---|
| S1 | Claude Code docs: Subagents. https://code.claude.com/docs/en/sub-agents | yes | per-agent `model`, `tools`, `maxTurns`, `effort`, `omitClaudeMd`, resume via SendMessage, forks share cache |
| S2 | Claude Code docs: Agent teams. https://code.claude.com/docs/en/agent-teams | yes | teams cost more than subagents; only when workers must talk; own files per worker |
| S3 | Claude Code docs: Manage costs. https://code.claude.com/docs/en/costs | yes | `/usage`, `/clear` vs `/compact`, compact instructions, teams ~7x tokens, output-trimming hook, MCP vs CLI, CLAUDE.md < 200 lines |
| S4 | Claude Code docs: Common workflows. https://code.claude.com/docs/en/common-workflows | yes | delegate investigation to a subagent, plan mode, worktrees, `-p` scripting |
| S5 | Claude Code docs: Best practices. https://code.claude.com/docs/en/best-practices (formerly anthropic.com/engineering/claude-code-best-practices) | yes | pass/fail checks + evidence, Stop-hook gate, writer/reviewer, two-corrections rule, cache lifetime, unattended-run caps |
| S6 | Claude Code docs: Memory. https://code.claude.com/docs/en/memory | yes | CLAUDE.md size, path rules, what survives `/compact`, imports don't save tokens |
| S7 | Claude Code docs: Skills. https://code.claude.com/docs/en/skills | yes | SKILL.md < 500 lines, reference files, first ~5k tokens kept after compaction |
| S8 | Claude Code docs: Hooks guide. https://code.claude.com/docs/en/hooks-guide | yes | PostToolUse formatter, Stop gate, SessionStart `compact` re-inject, exit code 2 |
| S9 | Anthropic Engineering: How we built our multi-agent research system. https://www.anthropic.com/engineering/multi-agent-research-system | yes | 4x / 15x token multipliers, 80% variance from tokens, effort scaling, task-description fields, outputs to files, coding is less parallel |
| S10 | Anthropic Engineering: Effective context engineering for AI agents. https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents | yes | context rot, smallest high-signal context, note-taking, compaction, 1-2k token subagent summaries |
| S11 | Anthropic Engineering: Effective harnesses for long-running agents. https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents | yes | start routine, progress file, pass/fail feature list that agents can't delete, commit per feature, end-to-end testing |
| S12 | Anthropic Engineering: Writing effective tools for agents. https://www.anthropic.com/engineering/writing-tools-for-agents | yes | concise output, truncation/pagination, helpful errors, Claude improving its own tools from transcripts |
| S13 | Claude API docs: Prompt caching. https://platform.claude.com/docs/en/build-with-claude/prompt-caching | yes | TTLs, what invalidates the cache, cache read pricing |
| S14 | Anthropic Engineering: Building effective agents. https://www.anthropic.com/engineering/building-effective-agents | yes | keep it simple, orchestrator-workers, routing to cheaper models, evaluator-optimizer with a stop condition |
| S15 | Simon Willison: Vibe engineering. https://simonwillison.net/2025/Oct/7/vibe-engineering/ | no (community) | tests as the signal, plan first, git as undo |
| S16 | HumanLayer: Advanced context engineering for coding agents. https://github.com/humanlayer/advanced-context-engineering-for-coding-agents/blob/main/ace-fca.md | no (community) | 40-60% context utilization, intentional compaction to a progress file, research/plan/implement, review the plan |
| S17 | HumanLayer: Writing a good CLAUDE.md. https://www.humanlayer.dev/blog/writing-a-good-claude-md | no (community) | short CLAUDE.md, progressive disclosure, `path:line` pointers, don't use the LLM as a linter |
| S19 | (design of `council`) S9 independent parallel subagents + lead synthesis; S14 parallelization (voting) and evaluator patterns; S2 teams for debate and competing hypotheses, at higher cost | yes | council: independent round 1, chair synthesis, subagents over agent teams |
| S18 | Claude blog: How Anthropic teams use Claude Code. https://claude.com/blog/how-anthropic-teams-use-claude-code | yes | read, little new: TDD loops, Claude Code as first stop to find files. Nothing added from it. |

Added for lean 0.9.0, read 2026-12-24:

| Tag | Source | Official | Used for |
|---|---|---|---|
| S20 | Anthropic Engineering: Harness design for long-running application development. https://www.anthropic.com/engineering/harness-design-long-running-apps | yes | agree on testable "done" before coding, separate skeptical tester, stubs that look finished, design grading criteria, later versions not always better, tester only where the model is not reliable alone, remove parts one at a time when models improve |
| S21 | Anthropic Engineering: Building a C compiler with a team of parallel Claudes. https://www.anthropic.com/engineering/building-c-compiler | yes | existing tests against regressions, list of failed approaches, known-good reference to split one big bug, short test output |
| S22 | Anthropic Engineering: Demystifying evals for AI agents. https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents | yes | start with a few tasks from real failures, test when a behavior should and should not happen, grade the result and not the path, read transcripts |
| S23 | Claude Code docs: Test plugins with evals. https://code.claude.com/docs/en/plugin-evals | yes | the suite in `evals/`, comparison with and without the plugin |

Notes:
- Not adopted from S20 and S21: agents looping without a stop (cost: about $20,000 for the compiler), 5-15 design rounds per page, and a planner that adds features nobody asked for.
- Parts of S1, S5, S6, S7, S8 and S16 were read through a truncated fetch plus a model summary of the rest. Settings taken from those parts are marked "check the linked doc" in tips.md.
- Anthropic's multipliers (S9) come from research workloads, not coding.
- Not adopted: agent teams and wide parallel fan-out (conflict with one-worker-at-a-time except for the narrow exception in SKILL.md section 1); 1-hour cache TTL settings (cost more per write; no win for a one-worker flow).
