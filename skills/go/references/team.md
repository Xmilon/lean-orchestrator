# Lean go: team mode

Read this only for level 3 work: specialists that depend on each other or run side by side, or work that needs a tester and a fix cycle (see "Size the job" in `SKILL.md`).

The team works like a company: the main session is the lead, coders are departments, the tester is QA, the council is the board meeting. The rules in `SKILL.md` still apply. This file adds one thing: independent tasks may run in parallel. `TEAM.md` replaces `BRIEF.md`; don't keep both.

## Core rules (keep these even after compaction)

1. The main session leads: it plans, assigns, relays, reviews, commits and talks to the user. It does not write the product code.
2. Only call the coders the task needs. One coder is a valid team.
3. `TEAM.md` is the shared board. A task starts only when everything in its "Needs" column is done.
4. Two running coders never own the same file.
5. The tester never fixes product code, and coders never sign off their own work.
6. A critical finding goes to the council through the main session, then back to coders, then to the tester again. At most 3 cycles, then ask the user.
7. The job ends with the project log in the README updated.

## 1. The team

Pick coders and models from the table in `SKILL.md`, section 1. A task that spans two types goes to the type where a mistake costs most, or is split.

## 2. Plan the board

1. Read the project's rules and its README, including any "Project log" section: it says what to skip and what failed before.
2. Write `TEAM.md` next to the work from `../templates/TEAM.md`. If one exists, continue from it. Keep it out of commits unless the user wants it there.
3. Split the job into tasks. Each has one owner, the files it owns, a "done when" with a check command, and what it needs first. "Done when" lists the behaviors a user could check, each pass or fail ("drag fills the whole rectangle", not "fill tool works"). Say what must be true, not how to build it.
   For the costliest tasks, ask the tester to review those lines before any code is written: is something missing, untestable or misread? Resume the same tester for the real test.
4. Group tasks into waves by the Needs column:

| Situation | Order |
|---|---|
| One task produces what another uses (schema, API, type, asset format) | producer first; or agree the contract on the board, then both at once |
| Different files, no shared result | same wave |
| Same files | one after the other, or one coder does both |
| Performance work | after the feature works; it needs something to measure |
| Security design (auth, trust boundaries) | before the code that relies on it |
| Security review of new code | after that code, in the test step |
| Build, CI or toolchain change | alone, before the others |

A hard, costly-to-reverse decision with no clear answer goes to the `council` skill before any coder starts. Tell the user the lineup and waves in one or two lines and continue.

## 3. Run a wave

- Spawn the wave's coders in one message, in the background, at most 3 at once. Record each agent id on the board so others can reach it.
- Prompt for each coder:

```
Task <id> on the board at <absolute path>/TEAM.md. Read the board first.
Goal: <one line>. Done when: <check command and expected result>.
You own: <files>. Do not touch anything else.
Contract with other tasks: <types, endpoints, formats, or "none">.
Running beside you: <task id, role, agent id, files, or "nobody">.
May run the full build: <yes / no, use the light check only>.
Project rules: <what applies>. Lessons from earlier jobs: <those that fit, or leave out>.
Report in at most 15 lines.
```

- **One heavy build at a time.** One coder per wave may run the full build; the others use a light check (typecheck, lint, a single test).
- **Worktrees** (`isolation: "worktree"`) only when files must overlap or a broken build would block a neighbour. The lead merges the branches, one by one.
- **Helpers:** a coder may start its own subagents. The limits are in `team-rules.md`.
- When a wave returns: check each claim that matters (the diff touches only owned files, the check output says pass), run the build and the existing tests once (new work must not break old work), update the board, commit each task as the project allows, start the next wave.
- **Failed attempts** go on the board, one line each: what was tried and why it failed. The next coder reads them first.
- **Everyone stuck on the same bug?** More coders won't help. Split the problem first: compare against a known-good version (older commit, reference tool, other platform) to find which part is wrong, then hand out the parts.
- Follow-up on the same files: resume the same coder with `SendMessage`. It still has the context.

## 4. Communication

- **Board:** contracts, decisions and results everyone needs. The lead writes it; coders report and the lead records, so parallel writes can't clash.
- **Coder to lead:** `SendMessage` to `main` when blocked, when a contract must change, or when it finds a critical fault. The lead answers or passes it on.
- **Coder to coder:** `SendMessage` to the agent id in the prompt or on the board, for short factual questions ("is `userId` a string?"). Coders spawned together can't know each other's id yet, so fill the Agent id column right after the spawn. Messaging a finished coder resumes it, and a late answer makes the asker report a second time: use the latest report. If a message fails, go through the lead. Contract changes always go through the lead.
- A blocked coder finishes what it can and returns. It does not wait in a loop. The lead resumes it when the blocker is gone.

## 5. Test

After the last wave, or after a risky one, spawn `lean:tester` with the board path, what changed (commits or files), the "done when" lines and how to run the project. It picks the test types that fit the change and returns findings by severity:

| Severity | Meaning | What happens |
|---|---|---|
| Critical | data loss, security hole, crash or broken main path, corrupt output, or a design that can't meet the goal | council (section 6) |
| Major | wrong behavior with a clear cause | straight back to the owning coder, then the tester (resumed) retests it |
| Minor | cosmetic, rare, cheap to live with | fix if trivial, otherwise log it |

If permission checks kept the tester from running anything, its verdict is a code review, not a test. The lead runs the refused checks if it may, and tells the user what stayed unrun.

The lead checks that a critical finding reproduces before it calls anyone. Security-sensitive changes also get a read-only pass by a `lean:security-coder` that did not write them.

## 6. Critical finding: the council, then the next cycle

1. Pause tasks that build on the faulty part. Unrelated tasks continue.
2. Run the `council` skill, with the tester's finding (steps, evidence, suspected cause) as the Frame. Resume the owning coder as the Domain expert seat, read-only. Ask for: the cause, the fix, what else has the same fault, and what the tester must check.
3. Skip the council only if the cause and the fix are both proven and small. Say so on the board, and still retest.
4. Turn the decision into new tasks on the board and run section 3 again.
5. Resume the tester: the original failing steps first, then what the fix could have broken. The fix leaves a test behind that fails without it, where the project has tests.
6. Stop when no critical or major finding is open. After 3 cycles, or if the same fault returns twice, stop and give the user the state, the options and your recommendation.

## 7. Project log in the README

At the end of every job, and before stopping early, update the "Project log" section of the project's own README from `../templates/PROJECT-LOG.md`. The lead writes it from the board and the tester's report. It covers what went wrong and how the big ones were fixed, what to overlook, what to skip, faults found but not worked on with the reason, and how to continue.

- Update entries in place: move a fixed fault up, delete what is no longer true. It is a current state, not a diary.
- Only real entries. A section with nothing to say is left out.
- **An unfixed security hole never goes into a public README** or any public file, nor do secrets or private data. Put it in the untracked `TEAM.md`, tell the user, and ask how they want it reported.
- No README: create a short one. A repo owned by someone else: keep the log in `TEAM.md` and ask first.

Then save the lessons (`SKILL.md`, section 10).

## 8. Report to the user

Short: what landed, the test result with the command, faults still open and why, the next step. Questions follow the decision gates in `SKILL.md`. Pushes, releases and other public actions need the user's order.
