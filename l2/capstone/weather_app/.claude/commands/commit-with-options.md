---
name: Commit with Options
description: Commit with 3 preset message options and optional push
version: 1.0.0
accepts_arguments: false
---

# Commit with Options

Quick commit workflow with predefined message options and optional push.

## Workflow

1. Show 3 commit message options to choose from
2. Execute git commit with selected message (no Claude contributor)
3. Ask if you want to push to remote
4. Push if confirmed

## Preset Commit Message Options

**Option 1: Feature**
- Pattern: `feat: [description]`
- Use for: New features, functionality additions

**Option 2: Fix**
- Pattern: `fix: [description]`
- Use for: Bug fixes, error corrections

**Option 3: Refactor**
- Pattern: `refactor: [description]`
- Use for: Code improvements, restructuring

## Process

1. Show git status and git diff to review changes
2. Present the 3 options
3. Ask for custom message details (e.g., for "feat:" → "add todo list feature")
4. Commit with: `git commit -m "feat: add todo list feature"`
5. Ask: "Push to remote? (yes/no)"
6. If yes: `git push`

## Example Usage

```bash
/commit-with-options
```

Output:
```
Current changes to commit:
[git status output]

Select commit type:
1. feature: [description]
2. bugfix: [description]
3. refactor: [description]

Selected: 1
Enter message details: add todo list feature

Committing: feat: add todo list feature

Push to remote? (yes/no)
```

## Checklist

- ✅ Review changes before committing
- ✅ Choose appropriate commit type
- ✅ No Claude contributor added
- ✅ Optional push confirmation
- ✅ Follows conventional commits
