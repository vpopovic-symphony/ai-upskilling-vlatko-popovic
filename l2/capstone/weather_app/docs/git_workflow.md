# Git Workflow Guide

Complete guide for git operations, commit conventions, and pull request workflows for Flutter Clean Architecture projects.

> **Quick Reference:** See [CLAUDE.md](../CLAUDE.md) for essential rules
> **Commands:** Use `/commit-with-options` for guided commits

---

## Table of Contents
1. [Pre-Commit Checklist](#pre-commit-checklist)
2. [Commit Message Conventions](#commit-message-conventions)
3. [Branch Strategy](#branch-strategy)
4. [Pull Request Guidelines](#pull-request-guidelines)
5. [Git Best Practices](#git-best-practices)

---

## Pre-Commit Checklist

### Complete Checklist

Before every commit, run through this checklist:

#### 1. Review Changes
```bash
git status          # See which files changed
git diff            # Review ALL changes line by line
git diff --staged   # Review staged changes
```

**What to look for:**
- ✅ Only intended changes are included
- ✅ No debug code (`print()`, `debugPrint()`, temporary variables)
- ✅ No commented-out code
- ✅ No TODO comments without issue numbers
- ❌ No secrets, API keys, or credentials
- ❌ No `.env` files or sensitive config

#### 2. Code Quality
```bash
flutter analyze     # Static analysis
dart format lib/    # Format code
```

**Fix all issues before committing:**
- ✅ No analyzer errors
- ✅ No analyzer warnings (aim for 0)
- ✅ Code formatted with dart format
- ✅ Imports organized

#### 3. Run Tests
```bash
flutter test                    # Run all tests
flutter test --coverage         # Generate coverage report
```

**Requirements:**
- ✅ All tests pass
- ✅ 80%+ code coverage
- ✅ New code has tests
- ✅ No skipped tests without reason

#### 4. Build Verification
```bash
flutter build apk --debug       # Android
flutter build ios --debug       # iOS (on macOS)
```

**Verify:**
- ✅ Build succeeds
- ✅ No build warnings
- ✅ App runs without crashes

#### 5. Commit
```bash
git add <files>                 # Stage specific files
git commit -m "type: message"   # Use conventional commits
```

**Final checks:**
- ✅ Commit message follows conventions
- ✅ Commit is atomic (single logical change)
- ✅ Commit size is reasonable (<500 lines preferred)

---

## Commit Message Conventions

### Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

| Type | Description | Example |
|------|-------------|---------|
| `feat` | New feature | `feat: add todo deletion` |
| `fix` | Bug fix | `fix: resolve null pointer in todo list` |
| `refactor` | Code change without functionality change | `refactor: extract todo validation to use case` |
| `style` | Code style changes (formatting, etc.) | `style: format with dart format` |
| `test` | Adding or updating tests | `test: add unit tests for GetTodosUseCase` |
| `docs` | Documentation only | `docs: update architecture guide` |
| `chore` | Maintenance tasks | `chore: update dependencies` |
| `perf` | Performance improvements | `perf: optimize todo list rendering` |
| `build` | Build system changes | `build: update gradle version` |
| `ci` | CI configuration changes | `ci: add GitHub Actions workflow` |
| `revert` | Revert a previous commit | `revert: revert feat: add todo deletion` |

### Scope (Optional)

Indicates which part of codebase is affected:

```bash
feat(domain): add DeleteTodoUseCase
fix(presentation): resolve BLoC state not updating
refactor(data): simplify repository error handling
test(domain): add tests for AddTodoUseCase
```

**Common scopes:**
- `domain` - Domain layer changes
- `data` - Data layer changes
- `presentation` - Presentation layer changes
- `di` - Dependency injection
- `core` - Core utilities
- `resources` - Design resources

### Subject

- **Start with lowercase** (except proper nouns)
- **No period at end**
- **Use imperative mood** ("add" not "added" or "adds")
- **Max 72 characters**

```bash
✅ GOOD:
feat: add todo deletion functionality
fix: resolve crash on empty todo list
refactor: extract validation logic to use case

❌ BAD:
feat: Added todo deletion functionality.  # Capital A, period
fix: Fixes crash                          # "Fixes" not imperative
refactor: Refactored the code             # Too vague
```

### Body (Optional)

Explain **why** the change was made, not what (code shows what).

```
feat: add offline support for todos

Implement local caching using Isar database to allow users
to view and create todos without internet connection.

Syncs with server when connection is restored.
```

### Footer (Optional)

Reference issues or breaking changes:

```
feat: migrate to new API version

BREAKING CHANGE: TodoRepository.getTodos() now returns
Result<List<Todo>, AppError> instead of List<Todo>.

Update all callers to handle Result type.

Closes #123
```

### Examples

#### Simple Feature
```bash
git commit -m "feat: add todo completion toggle"
```

#### Bug Fix with Details
```bash
git commit -m "fix(presentation): resolve BLoC not emitting state

The TodoBloc was not calling emit() after UseCase returned,
causing UI to not update. Added emit() call in event handler.

Fixes #45"
```

#### Refactoring
```bash
git commit -m "refactor(data): extract mapping to extension methods

Moved Entity -> Domain mapping from repository to dedicated
extension methods in mappers/ directory for better separation.

No functionality changes."
```

#### Breaking Change
```bash
git commit -m "feat!: change error handling to Result pattern

BREAKING CHANGE: All repository methods now return
Result<T, AppError> instead of throwing exceptions.

Migration guide:
- Change: await repository.getTodos()
- To: (await repository.getTodos()).fold(...)

Closes #67"
```

---

## Branch Strategy

### Main Branches

```
main (or master)    - Production-ready code
develop             - Integration branch (optional)
```

### Feature Branches

```
feature/todo-deletion
feature/offline-sync
feature/user-authentication
```

### Bug Fix Branches

```
fix/null-pointer-in-todo-list
fix/bloc-state-not-updating
```

### Naming Convention

```bash
<type>/<short-description>

Examples:
feature/todo-filters
fix/crash-on-empty-list
refactor/clean-architecture
docs/update-readme
```

### Workflow

1. **Create branch from main:**
```bash
git checkout main
git pull origin main
git checkout -b feature/todo-deletion
```

2. **Make changes and commit:**
```bash
# Make changes...
git add .
git commit -m "feat: add todo deletion"
```

3. **Keep branch updated:**
```bash
git checkout main
git pull origin main
git checkout feature/todo-deletion
git rebase main  # or: git merge main
```

4. **Push branch:**
```bash
git push origin feature/todo-deletion
```

5. **Create pull request** (via GitHub/GitLab/etc.)

6. **After merge, delete branch:**
```bash
git checkout main
git pull origin main
git branch -d feature/todo-deletion
```

---

## Pull Request Guidelines

### PR Title

Follow commit message conventions:

```
feat: add todo deletion functionality
fix: resolve crash on empty todo list
refactor: migrate to Clean Architecture
```

### PR Description Template

```markdown
## Summary
Brief description of what this PR does.

## Changes
- Added DeleteTodoUseCase
- Updated TodoBloc to handle delete event
- Added delete button to UI

## Testing
- Added unit tests for DeleteTodoUseCase
- Added BLoC tests for delete event
- Manually tested on Android/iOS

## Screenshots (if UI changes)
[Add screenshots here]

## Checklist
- [ ] Code follows architecture guidelines
- [ ] All tests pass
- [ ] Code coverage maintained/improved
- [ ] flutter analyze shows no issues
- [ ] Documentation updated (if needed)
```

### PR Review Checklist

**Architecture:**
- ✅ Follows Clean Architecture (Domain → Data → Presentation)
- ✅ Domain layer is pure Dart (no Flutter imports)
- ✅ Proper layer separation (no layer violations)
- ✅ Dependency injection correctly implemented

**Code Quality:**
- ✅ No hardcoded values (uses centralized resources)
- ✅ Error handling with Result pattern
- ✅ Proper use of sealed classes for States/Events
- ✅ Const constructors where possible
- ✅ No code duplication

**Testing:**
- ✅ New features have tests
- ✅ Bug fixes have regression tests
- ✅ 80%+ code coverage maintained

**Documentation:**
- ✅ Complex logic has comments
- ✅ README updated (if needed)
- ✅ API changes documented

---

## Git Best Practices

### DO ✅

1. **Commit Often**
   - Small, atomic commits
   - Each commit should be a logical unit
   - Easier to review and revert

2. **Write Meaningful Commit Messages**
   - Follow conventions
   - Explain why, not what
   - Include issue references

3. **Review Before Committing**
   - Always run `git diff`
   - No debug code
   - No secrets

4. **Use Branches**
   - One feature per branch
   - Descriptive branch names
   - Delete after merge

5. **Keep Commits Clean**
   - Squash fixup commits before PR
   - Rebase to keep history linear
   - Avoid "WIP" commits in main

6. **Pull Before Push**
   - Always `git pull` before `git push`
   - Resolve conflicts locally
   - Test after merging

### DON'T ❌

1. **Never Commit Secrets**
   - No API keys
   - No passwords
   - No `.env` files
   - Use `.gitignore`

2. **Never Force Push to Main**
   ```bash
   # ❌ NEVER DO THIS
   git push --force origin main
   ```
   - Rewrites history
   - Breaks others' work
   - Use PRs instead

3. **Never Commit Without Testing**
   - Always run tests first
   - Fix analyzer issues
   - Verify build succeeds

4. **Never Use Generic Messages**
   ```bash
   # ❌ BAD
   git commit -m "update"
   git commit -m "fix bugs"
   git commit -m "WIP"
   ```

5. **Never Commit Generated Files**
   - Build outputs
   - IDE settings (`.idea/`, `.vscode/`)
   - OS files (`.DS_Store`)
   - Add to `.gitignore`

6. **Never Commit Large Files**
   - Videos, large images
   - Database files
   - Use Git LFS if needed

---

## Common Git Commands

### Status & Info
```bash
git status                    # Show working tree status
git log                       # Show commit history
git log --oneline            # Compact history
git diff                     # Show unstaged changes
git diff --staged            # Show staged changes
git show <commit>            # Show specific commit
```

### Branching
```bash
git branch                   # List branches
git branch <name>            # Create branch
git checkout <branch>        # Switch branch
git checkout -b <branch>     # Create and switch
git branch -d <branch>       # Delete branch (safe)
git branch -D <branch>       # Delete branch (force)
```

### Staging & Committing
```bash
git add <file>               # Stage specific file
git add .                    # Stage all changes
git add -p                   # Stage interactively
git commit -m "message"      # Commit with message
git commit --amend           # Amend last commit
```

### Syncing
```bash
git fetch                    # Download remote changes
git pull                     # Fetch + merge
git pull --rebase            # Fetch + rebase
git push                     # Upload changes
git push -u origin <branch>  # Push new branch
```

### Undoing Changes
```bash
git restore <file>           # Discard unstaged changes
git restore --staged <file>  # Unstage file
git reset HEAD~1             # Undo last commit (keep changes)
git reset --hard HEAD~1      # Undo last commit (discard changes)
git revert <commit>          # Create new commit that undoes
```

### Stashing
```bash
git stash                    # Stash changes
git stash pop                # Apply and remove stash
git stash list               # List stashes
git stash apply              # Apply without removing
```

---

## .gitignore Template

```gitignore
# Flutter
.dart_tool/
.packages
build/
.flutter-plugins
.flutter-plugins-dependencies

# IDE
.idea/
.vscode/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Secrets
.env
.env.local
*.key
*.pem
google-services.json
GoogleService-Info.plist

# Coverage
coverage/
*.lcov

# Misc
*.log
.fvm/
pubspec.lock  # Only if library, keep for apps
```

---

---

## Git Hooks

### Pre-Commit Hook

Automatically run checks before each commit.

#### Setup with Husky (Recommended)

```bash
# Install husky
flutter pub add --dev husky

# Initialize husky
npx husky install

# Create pre-commit hook
npx husky add .husky/pre-commit "flutter analyze"
npx husky add .husky/pre-commit "flutter test"
```

#### Manual Setup

```bash
# Create .git/hooks/pre-commit
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/sh

echo "Running pre-commit checks..."

# 1. Flutter analyze
echo "→ Running flutter analyze..."
flutter analyze
if [ $? -ne 0 ]; then
  echo "❌ flutter analyze failed"
  exit 1
fi

# 2. Flutter test
echo "→ Running flutter test..."
flutter test
if [ $? -ne 0 ]; then
  echo "❌ flutter test failed"
  exit 1
fi

# 3. Check for TODO without issue number
echo "→ Checking for TODO comments..."
if git diff --cached | grep -i "TODO" | grep -v "TODO(#[0-9]*)"; then
  echo "⚠️  Found TODO without issue number"
  echo "Use format: TODO(#123) Your todo message"
fi

echo "✅ Pre-commit checks passed"
exit 0
EOF

chmod +x .git/hooks/pre-commit
```

### Pre-Push Hook

Run tests before pushing to remote.

```bash
# Create .git/hooks/pre-push
cat > .git/hooks/pre-push << 'EOF'
#!/bin/sh

echo "Running pre-push checks..."

# Run all tests
echo "→ Running all tests..."
flutter test
if [ $? -ne 0 ]; then
  echo "❌ Tests failed"
  exit 1
fi

# Check coverage
echo "→ Checking coverage..."
flutter test --coverage
COVERAGE=$(lcov --summary coverage/lcov.info 2>&1 | grep "lines" | awk '{print $2}' | sed 's/%//')

if (( $(echo "$COVERAGE < 80" | bc -l) )); then
  echo "⚠️  Coverage $COVERAGE% is below 80%"
  echo "Add more tests before pushing"
  exit 1
fi

echo "✅ Pre-push checks passed"
exit 0
EOF

chmod +x .git/hooks/pre-push
```

### Commit-Msg Hook

Enforce commit message conventions.

```bash
# Create .git/hooks/commit-msg
cat > .git/hooks/commit-msg << 'EOF'
#!/bin/sh

COMMIT_MSG_FILE=$1
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

# Check commit message format
if ! echo "$COMMIT_MSG" | grep -qE '^(feat|fix|docs|style|refactor|test|chore|perf|ci|build|revert)(\(.+\))?: .{1,}$'; then
  echo "❌ Invalid commit message format"
  echo ""
  echo "Format: <type>(<scope>): <subject>"
  echo ""
  echo "Types: feat, fix, docs, style, refactor, test, chore, perf, ci, build, revert"
  echo ""
  echo "Examples:"
  echo "  feat: add todo deletion"
  echo "  fix(ui): resolve button alignment"
  echo "  docs: update README"
  exit 1
fi

echo "✅ Commit message format valid"
exit 0
EOF

chmod +x .git/hooks/commit-msg
```

---

## CI/CD Integration

### GitHub Actions

#### Flutter CI Workflow

```yaml
# .github/workflows/flutter-ci.yml
name: Flutter CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'
          channel: 'stable'

      - name: Get dependencies
        run: flutter pub get

      - name: Verify formatting
        run: dart format --output=none --set-exit-if-changed .

      - name: Analyze code
        run: flutter analyze

      - name: Run tests
        run: flutter test --coverage

      - name: Check coverage threshold
        run: |
          COVERAGE=$(lcov --summary coverage/lcov.info 2>&1 | grep "lines" | awk '{print $2}' | sed 's/%//')
          echo "Coverage: $COVERAGE%"
          if (( $(echo "$COVERAGE < 80" | bc -l) )); then
            echo "❌ Coverage $COVERAGE% is below 80%"
            exit 1
          fi
          echo "✅ Coverage $COVERAGE% meets threshold"

      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage/lcov.info
          fail_ci_if_error: true

      - name: Build APK (Debug)
        run: flutter build apk --debug

      - name: Upload APK
        uses: actions/upload-artifact@v3
        with:
          name: app-debug
          path: build/app/outputs/flutter-apk/app-debug.apk
```

#### Flutter Build & Release Workflow

```yaml
# .github/workflows/flutter-release.yml
name: Flutter Release

on:
  push:
    tags:
      - 'v*'

jobs:
  build-android:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'

      - name: Setup Java
        uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '17'

      - name: Decode keystore
        run: echo "${{ secrets.KEYSTORE_BASE64 }}" | base64 --decode > android/app/keystore.jks

      - name: Create key.properties
        run: |
          echo "storePassword=${{ secrets.KEYSTORE_PASSWORD }}" > android/key.properties
          echo "keyPassword=${{ secrets.KEY_PASSWORD }}" >> android/key.properties
          echo "keyAlias=${{ secrets.KEY_ALIAS }}" >> android/key.properties
          echo "storeFile=keystore.jks" >> android/key.properties

      - name: Build Release APK
        run: flutter build apk --release

      - name: Build Release AAB
        run: flutter build appbundle --release

      - name: Create Release
        uses: softprops/action-gh-release@v1
        with:
          files: |
            build/app/outputs/flutter-apk/app-release.apk
            build/app/outputs/bundle/release/app-release.aab
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}

  build-ios:
    runs-on: macos-latest

    steps:
      - uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.0'

      - name: Install dependencies
        run: flutter pub get

      - name: Build iOS
        run: flutter build ios --release --no-codesign

      - name: Upload IPA
        uses: actions/upload-artifact@v3
        with:
          name: app-ios
          path: build/ios/iphoneos/Runner.app
```

#### Code Review Automation

```yaml
# .github/workflows/code-review.yml
name: Code Review

on:
  pull_request:
    types: [opened, synchronize]

jobs:
  review:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Setup Flutter
        uses: subosito/flutter-action@v2

      - name: Get dependencies
        run: flutter pub get

      - name: Run analyzer
        run: flutter analyze > analyze_output.txt || true

      - name: Comment PR with analysis
        uses: actions/github-script@v6
        with:
          script: |
            const fs = require('fs');
            const output = fs.readFileSync('analyze_output.txt', 'utf8');

            if (output.includes('error') || output.includes('warning')) {
              github.rest.issues.createComment({
                issue_number: context.issue.number,
                owner: context.repo.owner,
                repo: context.repo.repo,
                body: '## ⚠️ Code Analysis Issues\n\n```\n' + output + '\n```'
              });
            } else {
              github.rest.issues.createComment({
                issue_number: context.issue.number,
                owner: context.repo.owner,
                repo: context.repo.repo,
                body: '## ✅ Code Analysis Passed\n\nNo issues found!'
              });
            }
```

### GitLab CI

```yaml
# .gitlab-ci.yml
image: cirrusci/flutter:stable

stages:
  - analyze
  - test
  - build

before_script:
  - flutter pub get

analyze:
  stage: analyze
  script:
    - dart format --output=none --set-exit-if-changed .
    - flutter analyze
  only:
    - merge_requests
    - main

test:
  stage: test
  script:
    - flutter test --coverage
    - |
      COVERAGE=$(lcov --summary coverage/lcov.info 2>&1 | grep "lines" | awk '{print $2}' | sed 's/%//')
      echo "Coverage: $COVERAGE%"
      if (( $(echo "$COVERAGE < 80" | bc -l) )); then
        echo "Coverage below 80%"
        exit 1
      fi
  coverage: '/lines\.*: \d+\.\d+%/'
  artifacts:
    paths:
      - coverage/
    expire_in: 1 week
  only:
    - merge_requests
    - main

build:android:
  stage: build
  script:
    - flutter build apk --debug
  artifacts:
    paths:
      - build/app/outputs/flutter-apk/app-debug.apk
    expire_in: 1 week
  only:
    - main
```

### Bitbucket Pipelines

```yaml
# bitbucket-pipelines.yml
image: cirrusci/flutter:stable

pipelines:
  default:
    - step:
        name: Analyze
        caches:
          - flutter
        script:
          - flutter pub get
          - flutter analyze
          - dart format --output=none --set-exit-if-changed .

    - step:
        name: Test
        caches:
          - flutter
        script:
          - flutter pub get
          - flutter test --coverage
          - COVERAGE=$(lcov --summary coverage/lcov.info 2>&1 | grep "lines" | awk '{print $2}' | sed 's/%//')
          - echo "Coverage $COVERAGE%"

    - step:
        name: Build
        caches:
          - flutter
        script:
          - flutter pub get
          - flutter build apk --debug
        artifacts:
          - build/app/outputs/**

definitions:
  caches:
    flutter: ~/.pub-cache
```

---

## Automation Scripts

### Pre-Commit Script (Comprehensive)

```bash
#!/bin/bash
# .git/hooks/pre-commit

set -e

echo "🔍 Running pre-commit checks..."

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Check for debug statements
echo "→ Checking for debug statements..."
if git diff --cached --name-only | grep -E '\.dart$' | xargs grep -n "print(" 2>/dev/null; then
  echo -e "${YELLOW}⚠️  Found print() statements. Remove before committing.${NC}"
fi

# 2. Check for TODOs without issue numbers
echo "→ Checking for TODO comments..."
if git diff --cached | grep -i "TODO" | grep -v "TODO(#[0-9]*)"; then
  echo -e "${YELLOW}⚠️  Found TODO without issue number${NC}"
  echo "Use format: TODO(#123) Your todo message"
fi

# 3. Format check
echo "→ Checking code formatting..."
if ! dart format --output=none --set-exit-if-changed $(git diff --cached --name-only | grep -E '\.dart$'); then
  echo -e "${RED}❌ Code not formatted. Run: dart format .${NC}"
  exit 1
fi

# 4. Analyze
echo "→ Running flutter analyze..."
if ! flutter analyze; then
  echo -e "${RED}❌ flutter analyze failed${NC}"
  exit 1
fi

# 5. Run tests
echo "→ Running tests..."
if ! flutter test; then
  echo -e "${RED}❌ Tests failed${NC}"
  exit 1
fi

# 6. Check imports
echo "→ Checking imports..."
if git diff --cached | grep -E "^+import.*package:flutter_test" | grep -v "test/"; then
  echo -e "${RED}❌ flutter_test imported in non-test file${NC}"
  exit 1
fi

echo -e "${GREEN}✅ All pre-commit checks passed${NC}"
exit 0
```

---

## Related Documentation

- [CLAUDE.md](../CLAUDE.md) - Essential rules
- [Architecture Guide](flutter_architecture.md) - Clean Architecture patterns
- [Commands Guide](commands_guide.md) - Using `/commit-with-options`
- [Common Mistakes](common_mistakes.md) - What to avoid

---

## Using `/commit-with-options`

The `/commit-with-options` command provides 3 preset commit messages based on your changes:

```bash
/commit-with-options
```

**Workflow:**
1. Make your changes
2. Stage files with `git add`
3. Run `/commit-with-options`
4. Claude analyzes your changes
5. Provides 3 commit message options
6. Choose one or provide custom message
7. Optionally push after commit

**Benefits:**
- Pre-formatted conventional commits
- Analyzes actual changes
- Saves time writing messages
- Ensures consistency

---

**Version:** 1.0
**Last Updated:** 2024
