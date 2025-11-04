# Commands Guide

Complete guide to using slash commands in Claude Code for Flutter Clean Architecture.

> **Quick Reference:** See [CLAUDE.md](../CLAUDE.md) for essential rules
> **Architecture:** See [Architecture Guide](flutter_architecture.md) for theory and patterns

---

## Table of Contents
1. [Command Usage](#command-usage)
2. [Available Commands](#available-commands)
3. [Command Arguments](#command-arguments)
4. [File Generation Rules](#file-generation-rules)
5. [Command Execution Order](#command-execution-order)

---

## Command Usage

### With Arguments (Recommended)

Provide the component name directly for faster generation:

```bash
/create-usecase GetTodosUseCase
/create-bloc TodoBloc
/create-entity TodoEntity
/create-repository TodoRepository
/create-mapper TodoEntity
/create-widget PrimaryButton
```

### Without Arguments

If you don't provide a name, Claude will prompt you:

```bash
/create-usecase
# Claude asks: "What should we name this UseCase?"
# You respond: "GetTodosUseCase"
```

---

## Available Commands

### Architecture Setup

| Command | Description | Example |
|---------|-------------|---------|
| `/setup-clean-architecture` | Initialize complete Clean Architecture structure | `/setup-clean-architecture` |
| `/setup-di` | Setup GetIt dependency injection | `/setup-di` |
| `/setup-navigation` | Setup GoRouter with nested routes | `/setup-navigation` |

### Domain Layer

| Command | Description | Example | Output Location |
|---------|-------------|---------|-----------------|
| `/create-usecase [Name]` | Create UseCase with three-tier params | `/create-usecase GetTodosUseCase` | `domain/use_case/` |

### Data Layer

| Command | Description | Example | Output Location |
|---------|-------------|---------|-----------------|
| `/create-entity [Name]` | Create Isar entity with mappers | `/create-entity TodoEntity` | `data/datasource/entity/` |
| `/create-repository [Name]` | Create repository interface + impl | `/create-repository TodoRepository` | `domain/repository/` + `data/repository/` |
| `/create-mapper [Name]` | Create extension method mappers | `/create-mapper TodoEntity` | `data/datasource/entity/mappers/` |

### Presentation Layer

| Command | Description | Example | Output Location |
|---------|-------------|---------|-----------------|
| `/create-bloc [Name]` | Create BLoC with sealed States/Events | `/create-bloc TodoBloc` | `presentation/feature/[name]/bloc/` |
| `/create-widget [Name]` | Create reusable widget | `/create-widget PrimaryButton` | `presentation/feature/[name]/widgets/` |

### Design Integration

| Command | Description | Example |
|---------|-------------|---------|
| `/sync-figma` | Sync design tokens from Figma | `/sync-figma` |

### Git Operations

| Command | Description | Example |
|---------|-------------|---------|
| `/commit-with-options` | Commit with 3 preset messages | `/commit-with-options` |

---

## Command Arguments

### Naming Convention

**Always use PascalCase for component names:**

```bash
✅ CORRECT:
/create-usecase GetTodosUseCase
/create-bloc TodoBloc
/create-entity TodoEntity

❌ WRONG:
/create-usecase get_todos_use_case
/create-bloc todo_bloc
/create-entity todo_entity
```

### File Generation

Claude automatically converts PascalCase to snake_case for file names:

| Input (PascalCase) | Generated File (snake_case) |
|--------------------|----------------------------|
| `GetTodosUseCase` | `get_todos_use_case.dart` |
| `TodoBloc` | `todo_bloc.dart` |
| `TodoEntity` | `todo_entity.dart` |
| `PrimaryButton` | `primary_button.dart` |

---

## File Generation Rules

### What Gets Generated

Each command generates multiple files based on best practices:

#### `/create-usecase GetTodosUseCase`
```
domain/
└── use_case/
    └── get_todos_use_case.dart
        - GetTodosUseCase class
        - GetTodosUseCaseParams class (if needed)
```

#### `/create-bloc TodoBloc`
```
presentation/feature/todo/bloc/
├── todo_bloc.dart           # BLoC logic
├── todo_event.dart          # Sealed Events
└── todo_state.dart          # Sealed States
```

#### `/create-entity TodoEntity`
```
data/datasource/entity/
├── todo_entity.dart         # @collection Isar entity
└── mappers/
    └── todo_mapper.dart     # Extension methods
```

#### `/create-repository TodoRepository`
```
domain/repository/
└── todo_repository.dart     # Abstract interface

data/repository/
└── todo_repository_impl.dart # Implementation
```

### Location Patterns

| Component | Location Pattern | Example |
|-----------|------------------|---------|
| **UseCase** | `domain/use_case/` | `domain/use_case/get_todos_use_case.dart` |
| **Domain Model** | `domain/model/` | `domain/model/todo.dart` |
| **Domain Params** | `domain/model/` | `domain/model/add_todo_params.dart` |
| **Repository Interface** | `domain/repository/` | `domain/repository/todo_repository.dart` |
| **Repository Impl** | `data/repository/` | `data/repository/todo_repository_impl.dart` |
| **Entity** | `data/datasource/entity/` | `data/datasource/entity/todo_entity.dart` |
| **Entity Mapper** | `data/datasource/entity/mappers/` | `data/datasource/entity/mappers/todo_mapper.dart` |
| **BLoC** | `presentation/feature/[name]/bloc/` | `presentation/feature/todo/bloc/todo_bloc.dart` |
| **Widget** | `presentation/feature/[name]/widgets/` | `presentation/feature/todo/widgets/todo_card.dart` |

---

## Command Execution Order

When building a complete feature, execute commands in this order to avoid dependency errors:

### 1️⃣ Domain Layer (Pure Dart)

```bash
# Create domain model (manual or use existing)
# Create domain params (manual or generated with UseCase)
/create-usecase GetTodosUseCase
/create-usecase AddTodoUseCase
```

**Why first?** Domain has no dependencies and defines contracts for other layers.

### 2️⃣ Data Layer (Infrastructure)

```bash
/create-entity TodoEntity
/create-mapper TodoEntity
/create-repository TodoRepository
```

**Why second?** Data layer depends on Domain interfaces but not Presentation.

### 3️⃣ Dependency Injection

```bash
/setup-di  # If not already setup
# Then manually register all dependencies
```

**Why third?** All components must exist before registration.

### 4️⃣ Presentation Layer (UI)

```bash
/create-bloc TodoBloc
/create-widget TodoCard
/create-widget TodoListItem
```

**Why last?** Presentation depends on Domain (UseCases) which depends on Data (registered in DI).

### Complete Example

```bash
# Setup (once per project)
/setup-clean-architecture
/setup-di
/setup-navigation

# Feature: Todo CRUD
# 1. Domain
/create-usecase GetTodosUseCase
/create-usecase AddTodoUseCase
/create-usecase DeleteTodoUseCase

# 2. Data
/create-entity TodoEntity
/create-mapper TodoEntity
/create-repository TodoRepository

# 3. DI (manual update of service_locator.dart)

# 4. Presentation
/create-bloc TodoBloc
/create-widget TodoCard
/create-widget TodoListItem
```

---

## Command Best Practices

### 1. Always Provide Arguments

```bash
✅ GOOD: /create-usecase GetTodosUseCase
❌ AVOID: /create-usecase (then waiting for prompt)
```

### 2. Follow Naming Conventions

```bash
✅ GOOD: GetTodosUseCase, TodoBloc, TodoEntity
❌ BAD: getTodos, todo_bloc, TodoModel
```

### 3. Respect Generation Order

```bash
✅ GOOD: Domain → Data → DI → Presentation
❌ BAD: Creating BLoC before UseCase exists
```

### 4. Review Generated Code

Always review generated code before committing:
```bash
git diff
flutter analyze
dart format lib/
```

### 5. Run Tests After Generation

```bash
flutter test
# Fix any issues
```

---

## Troubleshooting

### "Command not found"

**Issue:** `/create-usecase` doesn't work

**Solution:** Ensure you're using Claude Code with access to custom slash commands.

### "Missing dependencies"

**Issue:** Generated code has import errors

**Solution:** Follow the correct generation order (Domain → Data → DI → Presentation).

### "File already exists"

**Issue:** Command fails because file exists

**Solution:** Either:
- Delete the existing file
- Use a different name
- Manually edit the existing file

### "Wrong naming convention"

**Issue:** File names don't match expected pattern

**Solution:** Always use PascalCase for component names. Claude converts to snake_case automatically.

---

## Related Documentation

- [CLAUDE.md](../CLAUDE.md) - Essential rules and quick reference
- [Architecture Guide](flutter_architecture.md) - Clean Architecture theory
- [Common Mistakes](common_mistakes.md) - What to avoid
- [Git Workflow](git_workflow.md) - Commit and PR guidelines

---

**Version:** 1.0
**Last Updated:** 2024
