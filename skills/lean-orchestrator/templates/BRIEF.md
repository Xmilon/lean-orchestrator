# <Task name> (<date>)

Goal: <one sentence>. Done when: <observable result>.
Start a fresh session with: "read <this file> and continue".

## Rules
- One subagent at a time. Haiku for mechanical work, Sonnet for code. Main session plans and reviews.
- Every "MISSING" claim lists the searches that came up empty.
- Per batch: compile + affected unit tests only. Expensive test once at the end.
- No polling, no idle monitors. Short reports (<= 15 lines).
- Project rules: <commit sign-off, branch/PR rules, what stays private, what needs the owner's OK>.
- Builds: <flags, shared target dir, job cap>.

## Steps
1. Check (Haiku, read-only): fill the table's Status column. Nothing else.
2. Re-check every MISSING item (trait/context methods, re-exports, docs). Cut batches.
3. Batches (one worker each): <A: items ...>, <B: items ...>.
4. One end test for everything; one fix batch for what it finds.

## Checklist
| # | Item | Needed for | Status (exists / missing + evidence / claimed by / our bug) |
|---|---|---|---|
| 1 | | | |

## Status
- <date> <step>: <what landed, ids, what is open>
