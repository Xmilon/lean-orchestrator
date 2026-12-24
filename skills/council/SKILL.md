---
name: council
description: Convene a small council of subagents with different roles and personalities (always a skeptic, a pragmatist and a fact-checking researcher, plus e.g. an architect or user advocate) to debate a hard decision and agree on an approach, verifying the facts it rests on and asking the user questions through the main chat when needed. Use when the user says "pull up the council" or asks for a council, a debate, a panel or "several opinions", or when the lean tester finds something critical, or when lean work hits a complex, costly-to-reverse decision (architecture, data model, big either/or) with no clear answer. Not for routine work.
argument-hint: "<question or task to decide>"
---

# Lean orchestrator: council

Question: $ARGUMENTS

A council costs roughly one subagent run per member per round. Use it for decisions where a wrong pick costs far more than that: architecture, data model, public API, migration path, a big either/or. Not for things a quick check or one worker can settle. Otherwise follow the `go` skill's rules (brief file, no polling, short reports).

## Shape

- **Main session = chair.** Frames the question, picks the members, relays the user's answers, writes the record, makes the final call with the user. It does not argue a side.
- **Members = subagents**, 4 by default and at minimum, 6 at most. Sonnet (judgement needed; Haiku is too weak here). Read-only tools (`Read, Grep, Glob`); the Researcher always gets web search and fetch too, others only if the question needs it. Members never edit project files.
- **Round 1 runs in parallel**: members are independent and read-only, and independent first opinions are the point (seeing each other first anchors them). Later rounds resume the same members via `SendMessage` (they keep their context; no re-read).
- **Called for a tester's critical finding:** the Frame is the finding (steps, evidence, suspected cause), and the coder who owns the faulty code is resumed as the Domain expert, read-only. The decision goes back to `TEAM.md` as fix tasks plus what the tester must recheck.
- **Record:** `COUNCIL.md` next to the brief. The chair writes it; members only return reports.

## 1. Frame (chair, no subagents yet)

Write the top of `COUNCIL.md`:
- The question in one sentence, and what a good answer must give (a chosen approach, a plan outline, a yes/no).
- Constraints known so far (project rules, budget, deadlines, what the user already decided).
- Context pointers: paths (`path:line`), docs, the brief. Pointers, not pasted code.
- The options already on the table, if any. Members may add more.

If the question itself is unclear, ask the user first (one question, with a default). A council on the wrong question wastes every member.

## 2. Pick the members

Three seats are always filled: **Skeptic**, **Pragmatist** and **Researcher**. Add 1-3 roles from the task that pull in different directions for THIS question. Give each a name, a one-line voice, what they optimize and what they distrust.

| Role | Optimizes | Distrusts | Voice |
|---|---|---|---|
| Skeptic (always) | finding how it fails | optimism, unproven claims | blunt, asks "what breaks?" |
| Pragmatist (always) | smallest change that works, cost | abstraction, "for later" code | lazy senior dev, short |
| Researcher (always) | verified facts, primary sources | memory, hearsay, "everyone knows" | dry, cites everything, happy to say "unknown" |
| Architect | long-term structure, clean boundaries | quick hacks that calcify | calm, big picture |
| User advocate | what the end user sees and feels | features nobody asked for | plain words, examples |
| Security | data, secrets, trust boundaries | "it's only internal" | careful, specific threats |
| Performance | speed, memory, startup | hidden O(n²), extra deps | numbers first |
| Maintainer | readability, tests, upgrade path | clever code | tired of churn |
| Domain expert | correctness in the field (e.g. Wine, game modding, finance) | generic advice | cites specifics |

The user may name roles or personalities; use theirs next to the three fixed seats. Tell the user the lineup in one line and continue (no OK needed unless they asked to choose).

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

The Researcher gets this instead of the return list above (same card, budget ~25 tool calls):

```
Check the facts this question depends on, starting with the claims in the Frame section. Use code, docs and the web; primary sources first.
Return at most 20 lines, one per fact:
- VERIFIED / REFUTED / UNVERIFIED: the fact, its source (path:line, URL, command output), and for UNVERIFIED where you looked.
Don't back an approach. Never fill a gap with a guess.
```

Chair: paste each report under "Round 1" in `COUNCIL.md`, trimmed to its points.

## 4. Verify the claims (Researcher)

Resume the Researcher with the path to `COUNCIL.md`: check every Round 1 claim or "assumption" that could change the decision, same output format. The chair records the result as a **Facts** table in `COUNCIL.md` (fact, status, source).

An UNVERIFIED fact that matters goes down this ladder, and stops at the first step that settles it:
1. **Council:** ask the members best placed (`SendMessage`, one try) for another way to check it: a different source, a test, or an indirect proof. The Researcher checks what they propose. A test that changes anything is a `go` worker batch (see Rules).
2. **User:** the Researcher words a question; the chair asks it (section 5). Mark the answer "from user", not VERIFIED.
3. **UNKNOWN:** nobody could find out. It stays UNKNOWN in the table and is never presented as fact.

REFUTED claims go back to the member who made them in Round 2. Verification passes don't count as debate rounds.

## 5. Questions to the user (chair only)

Members never ask the user directly. The chair:
- Merges the members' questions and the Researcher's unverified facts, drops ones the code or docs can answer (have one member or the chair check), keeps only ones that change the outcome.
- Asks at most 3, in one message, each with the council's default and who raised it.
- Writes the answers into `COUNCIL.md` under "User answers". If the user doesn't care, the default stands. If they don't know a fact, it becomes UNKNOWN.

## 6. Round 2: debate (resume, sequential is fine)

Send each member (`SendMessage` to its id) the path to the updated `COUNCIL.md`. The Researcher doesn't debate; it is resumed only to check new claims that matter.

```
Read Round 1, the Facts table and the user's answers in COUNCIL.md. Drop refuted claims; treat UNKNOWN as unknown. Reply in at most 10 lines:
- Strongest point against your position, and your answer to it.
- What you now concede or change.
- Final pick, and the one condition under which you'd switch.
```

Stop here if positions converged or the disagreement is clear and stable. One more round only if a member raised new evidence that others haven't seen. Hard cap: 3 rounds.

## 7. Decide and record

Chair writes the end of `COUNCIL.md`:
- **Decision:** the approach, in 2-3 lines.
- **Why:** the deciding arguments (cite the member).
- **Unknowns:** every UNKNOWN the decision touches, where it was looked for, and what happens if it turns out wrong. Prefer an approach that holds either way.
- **Dissent:** who disagreed and their best point. Kept, not erased.
- **Revisit if:** the conditions members named.
- **Next steps:** batches for the brief, or "run `/lean:plan` with this decision".

If the council splits on a real either/or the user must own (taste, money, public behavior), give the user the 2 options with the council's lean and the dissent in 3-4 lines, and let them pick.

Then append one Status line to the brief and shut the council down: no member keeps running.

## Rules

- Positions need evidence or an "assumption" label. Only facts the Researcher marked VERIFIED are stated as fact in the decision. Votes don't count; arguments do.
- Read `~/.lean/lessons/council.md` before framing, if it exists. When an earlier council decision turned out wrong, save why there (format and rules: the `go` skill, section 10).
- Members stay read-only. Prototypes or measurements, if needed, are a normal `go` worker batch the chair orders, then shared with the council.
- No polling: round 1 returns via completion notifications.
- Agent teams (if enabled) let members message each other directly, but cost more (each teammate is a full session). Default to subagents + `COUNCIL.md`.
- Report to the user tersely: lineup, questions, decision, unknowns, dissent.
