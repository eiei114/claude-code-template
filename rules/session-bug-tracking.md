# Session Management & Bug Tracking

## Session Management

### Storage

```
.claude/sessions/
```

### Naming

```
session_[task_name]_[YYYYMMDD].md
```

### Template

```markdown
---
task_name: Task name
status: in_progress | completed | paused
created: YYYY-MM-DD
updated: YYYY-MM-DD
---

## Purpose
## Progress
## Next Steps
## Notes / Findings
```

### Rules

**New session**: Create when a task is complex and spans multiple turns.

**Resume session**: When user says "continue the session" or "continue X", read the matching session file.

**End session**: Update `status: completed`.

**Pause session**: Update `status: paused`.

## Bug Tracking

### Storage

```
.claude/bugs/
```

### Naming

```
bug_[brief_description]_[YYYYMMDD].md
```

### Template

```markdown
---
status: open | resolved | wontfix
created: YYYY-MM-DD
resolved: YYYY-MM-DD
related_files: []
---

## Error Description
## Reproduction Steps
## Environment
## Root Cause (if identified)
## Fix (if resolved)
```

### When to Record

- Command execution errors
- Unexpected behavior
- Unknown issues

### When NOT to Record

- Simple typos or immediately fixable minor mistakes
- User-initiated interruptions
