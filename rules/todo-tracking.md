# TODO Tracking Rules

## Trigger

Check and update `TODO.md` at these times:

- After completing an implementation task (code edit + tests pass)
- Before committing, update completed tasks `[ ]` → `[x]`
- At session start, read `TODO.md` to identify the next task

## Update Rules

- Change completed task checkboxes to `[x]`
- Keep partially completed tasks as `[ ]` (only check when all subtasks are done)
- Add newly discovered tasks to the relevant Step
- When a Step is fully complete, verify all checkboxes are `[x]`

## Session Start

When user says "let's continue" or "next task":

1. Read `TODO.md`
2. Identify the first incomplete `[ ]` task
3. Propose starting from that task
