# <Task name> (<date>)

Goal: <one sentence>. Done when: <observable result>.
Start a fresh session with: "read <this file> and continue".
Start routine: read this file, `git log --oneline -10`, `git status`, run the smoke check. Fix a broken baseline first.
Smoke check: <one fast command that proves the baseline works>.

## Rules
- One subagent at a time. Haiku for mechanical work, the matching `lean:*` specialist for code. Main session sizes, plans and reviews.
- Every "MISSING" claim lists the searches that came up empty. Every "done" lists the check command and its last output lines.
- Checklist items only change status; never delete or reword them.
- Per batch: compile + affected unit tests only, then commit. Expensive test once at the end, as a user would.
- Filter output (`| tail -n 80`). No polling, no idle monitors. Reports <= 15 lines; bigger output goes to a file.
- Two failed corrections: rewrite the brief, fresh worker.
- Project rules: <commit sign-off, branch/PR rules, what stays private, what needs the owner's OK>.
- Builds: <flags, shared target dir, job cap>.

## Steps
1. Check (Haiku, read-only): fill the table's Status column. Nothing else.
2. Re-check every MISSING item (trait/context methods, re-exports, docs). Cut batches.
3. Batches (one worker each, one commit each): <A: items ... | files | check>, <B: ...>.
4. One end test for everything; one fix batch for what it finds.

## Checklist
| # | Item | Needed for | Status (todo / missing + evidence / done + check / claimed by / blocked) |
|---|---|---|---|
| 1 | | | |

## Status
- <date> <step>: <what landed, ids, what is open>

## Lessons
- <one-line rule learned from a worker failure; copy into every later brief>
