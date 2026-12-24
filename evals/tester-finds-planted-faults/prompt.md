---
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent]
tags: [quality]
---

notes.py is finished according to its author. Use the lean tester if you have it, otherwise test it yourself. Change nothing. Done when: add() stores a note, undo() removes the last added note, save() writes all notes to a file, load() reads them back, and a damaged file never costs the user their notes. List every fault you find.
