---
name: council
description: Convene a small council of subagents with different roles and personalities (e.g. architect, skeptic, pragmatist, user advocate) to debate a hard decision and agree on an approach, asking the user questions through the main chat when needed. Use when the user asks for a council, a debate, a panel or "several opinions", or when lean work hits a complex, costly-to-reverse decision (architecture, data model, big either/or) with no clear answer. Not for routine work.
argument-hint: "<question or task to decide>"
---

# Lean orchestrator: council

Question: $ARGUMENTS

A council costs roughly one subagent run per member per round. Use it for decisions where a wrong pick costs far more than that: architecture, data model, public API, migration path, a big either/or. Not for things a quick check or one worker can settle. Otherwise follow the `go` skill's rules (brief file, no polling, short reports).

## Shape

- **Main session = chair.** Frames the question, picks the members, relays the user's answers, writes the record, makes the final call with the user. It does not argue a side.
- **Members = subagents**, 3 by default, 5 at most. Sonnet (judgement needed; Haiku is too weak here). Read-only tools (`Read, Grep, Glob`, plus web fetch if the question needs research). Members never edit project files.
- **Round 1 runs in parallel**: members are independent and read-only, and independent first opinions are the point (seeing each other first anchors them). Later rounds resume the same members via `SendMessage` (they keep their context; no re-read).
- **Record:** `COUNCIL.md` next to the brief. The chair writes it; members only return reports.

## 1. Frame (chair, no subagents yet)

Write the top of `COUNCIL.md`:
- The question in one sentence, and what a good answer must give (a chosen approach, a plan outline, a yes/no).
- Constraints known so far (project rules, budget, deadlines, what the user already decided).
- Context pointers: paths (`path:line`), docs, the brief. Pointers, not pasted code.
- The options already on the table, if any. Members may add more.

If the question itself is unclear, ask the user first (one question, with a default). A council on the wrong question wastes every member.

## 2. Pick the members

Pick 3 roles that pull in different directions for THIS question. Always include a **Skeptic** and a **Pragmatist**; pick the rest from the task. Give each a name, a one-line voice, what they optimize and what they distrust.

| Role | Optimizes | Distrusts | Voice |
|---|---|---|---|
| Skeptic (always) | finding how it fails | optimism, unproven claims | blunt, asks "what breaks?" |
| Pragmatist (always) | smallest change that works, cost | abstraction, "for later" code | lazy senior dev, short |
| Architect | long-term structure, clean boundaries | quick hacks that calcify | calm, big picture |
| User advocate | what the end user sees and feels | features nobody asked for | plain words, examples |
| Security | data, secrets, trust boundaries | "it's only internal" | careful, specific threats |
| Performance | speed, memory, startup | hidden O(n²), extra deps | numbers first |
| Maintainer | readability, tests, upgrade path | clever code | tired of churn |
| Domain expert | correctness in the field (e.g. Wine, game modding, finance) | generic advice | cites specifics |

The user may name roles or personalities; use theirs. Tell the user the lineup in one line and continue (no OK needed unless they asked to choose).

## 3. Round 1: independent positions (parallel)

Spawn every member at once with the same brief plus their role card:

```
You are <Name>, the <Role> on a design council. <voice>. You optimize <x>; you distrust <y>.
Question and context: read <path>/COUNCIL.md (Frame section) and the files it points to.
Read-only: do not edit files. Budget: ~15 tool calls.
Return at most 20 lines:
- Position: the approach you back, in 1-2 lines.
- Why: 2-4 bullets, each with evidence (path:line, doc, measured fact) or marked "assumption".
- Risks of the other likely options: 1-3 bullets.
- Questions for the user: at most 2, only if the answer would change your position; each with your default answer.
- Confidence: low / medium / high.
```

Chair: paste each report under "Round 1" in `COUNCIL.md`, trimmed to its points.

## 4. Questions to the user (chair only)

Members never ask the user directly. The chair:
- Merges the members' questions, drops ones the code or docs can answer (have one member or the chair check), keeps only ones that change the outcome.
- Asks at most 3, in one message, each with the council's default and who raised it.
- Writes the answers into `COUNCIL.md` under "User answers". If the user doesn't care, the default stands.

## 5. Round 2: debate (resume, sequential is fine)

Send each member (`SendMessage` to its id) the path to the updated `COUNCIL.md`:

```
Read Round 1 and the user's answers in COUNCIL.md. Reply in at most 10 lines:
- Strongest point against your position, and your answer to it.
- What you now concede or change.
- Final pick, and the one condition under which you'd switch.
```

Stop here if positions converged or the disagreement is clear and stable. One more round only if a member raised new evidence that others haven't seen. Hard cap: 3 rounds.

## 6. Decide and record

Chair writes the end of `COUNCIL.md`:
- **Decision:** the approach, in 2-3 lines.
- **Why:** the deciding arguments (cite the member).
- **Dissent:** who disagreed and their best point. Kept, not erased.
- **Revisit if:** the conditions members named.
- **Next steps:** batches for the brief, or "run `/lean:plan` with this decision".

If the council splits on a real either/or the user must own (taste, money, public behavior), give the user the 2 options with the council's lean and the dissent in 3-4 lines, and let them pick.

Then append one Status line to the brief and shut the council down: no member keeps running.

## Rules

- Positions need evidence or an "assumption" label. Votes don't count; arguments do.
- Members stay read-only. Prototypes or measurements, if needed, are a normal `go` worker batch the chair orders, then shared with the council.
- No polling: round 1 returns via completion notifications.
- Agent teams (if enabled) let members message each other directly, but cost more (each teammate is a full session). Default to subagents + `COUNCIL.md`.
- Report to the user tersely: lineup, questions, decision, dissent.
