# lean-orchestrator

A Claude Code skill for doing large, multi-phase coding work (ports, audits, refactors, test passes) without burning through your usage.

Born from a long mod-porting project where usage drained in hours. These habits cut it to something that lasts:

- **Main session orchestrates, cheap workers do the work.** One subagent at a time; Haiku for mechanical jobs, Sonnet for code.
- **State in a brief file, not the chat.** Fresh session per phase: "read BRIEF.md and continue".
- **Check before you build, and make "missing" prove itself.** A cheap pass finds what already exists; every "missing" claim needs the searches that came up empty. Most "gaps" in our run already existed.
- **Batch the work, test once.** Compile + unit tests per batch; the expensive test (in-game/UI/e2e) once at the end. One representative per repeated mechanism.
- **No idle spending.** No polling, no re-armed monitors, capped builds, caches cleaned.
- **Short briefs, short reports, cheap reviews.**

## Install

As a plugin:

```
/plugin marketplace add Xmilon/lean-orchestrator
/plugin install lean-orchestrator@lean-orchestrator
```

Or copy `skills/lean-orchestrator/` into `~/.claude/skills/` (personal) or `.claude/skills/` (one project).

## Use

Say "use lean-orchestrator" or just "my usage drains fast, do this cheaper". Start from `skills/lean-orchestrator/templates/BRIEF.md`.

## License

MIT
