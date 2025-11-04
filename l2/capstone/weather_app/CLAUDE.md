# CLAUDE.md

> **Purpose:** Quick reference for Flutter code standards when generating code with Claude, Cursor, or AI assistants.
>
> **Who uses this:** AI assistants (Claude Code), developers, code reviewers
>
> **Project:** Weather App - Provides real-time weather updates, forecasts, and location-based insights using a free weather API. Built with Flutter following a modular clean architecture, focusing on performance, scalability, and clear separation of concerns.
>
> **How to Use:**
> 1. Review [Essential Rules](#-essential-rules) for your task
> 2. Check [Quick Decision Trees](#-quick-decision-trees) for common questions
> 3. Reference [Skills](#-documentation-system) for step-by-step implementation
> 4. Never auto-commit; always review changes first
>
> <details>
> <summary><b>For AI Assistants:</b></summary>
>
> - When using a command, ALWAYS announce it: "Using /command-name"
> - When following architecture methodology, reference the guide: "Following [Architecture Guide](docs/flutter_architecture.md)"
> - When using a reference skill, ALWAYS announce it: "Consulting [Skill Name] from .claude/skills/[skill-name]/Skill.md"
> - Commands accept arguments for the component name: `/create-bloc TodoBloc`, `/create-usecase GetTodosUseCase`
> - If no argument provided, prompt the user for the component name before generating
> - Example: "Using /create-bloc TodoBloc"
> - Example: "Following Architecture Guide from docs/flutter_architecture.md"
> - Example: "Consulting Result skill from .claude/skills/result/Skill.md"
>
> </details>

---

## ⚡ Essential Rules

### Scope (Mobile-Only)
✅ Only modify Flutter/Dart in `lib/`, `test/`, `pubspec.yaml` - no backend, web, or desktop

### Code Style
✅ `const` constructors, prefer `StatelessWidget`, methods <50 lines (guideline), no `print()` or hardcoded values

### Architecture
✅ Clean Architecture: Domain → Data → Presentation, Domain = Pure Dart (no Flutter dependencies - ensures business logic is framework-agnostic and testable) → See [Architecture Guide](docs/flutter_architecture.md)

### Error Handling
✅ Use `Result<Success, AppError>`, BLoC uses `.fold()` → See [Result Skill](.claude/skills/result/Skill.md)

### BLoC & State Management
✅ Sealed States/Events, always use `emit()` → See `/create-bloc`

### UseCases & Params
✅ Three-tier params, register as Factory, return Result → See `/create-usecase`

### Mappers
✅ Extension methods for all mapping (Entity→Domain, Domain→UI), NEVER in domain layer (data/presentation only) → See `/create-mapper`

### Dependency Injection (GetIt)
✅ DataSource/Repository: Singleton | UseCase/BLoC: Factory ⚠️ → See `/setup-di`

### Naming Conventions
✅ PascalCase classes, snake_case files, suffix patterns (*UseCase, *Bloc, *Entity) → See [Naming Skill](.claude/skills/naming/Skill.md) or [Architecture Guide](docs/flutter_architecture.md#naming-conventions)

### Widgets & UI
✅ `const` constructors, centralized resources, build for reusability → See `/create-widget` and [UI Models Skill](.claude/skills/ui-models/Skill.md)

### Resources & Design System
✅ Centralize all design tokens in `presentation/resources/` (colors, dimens, icons, strings, typography) → See [Architecture Guide](docs/flutter_architecture.md#resources--design-system) and `/sync-figma`

### Data & Storage
✅ Isar entities, Repository pattern (interface in domain, impl in data) → See `/create-entity` and `/create-repository`

### Testing
✅ Write tests for all new features (80%+ coverage), ensure all tests pass before commit → See [Testing Guide](docs/testing_guide.md) and `/create-test`

### Performance
✅ `ListView.builder()` for 20+ items (see decision tree for thresholds), cache images, never load all data at once → See [Performance Skill](.claude/skills/performance/Skill.md)

### Git & Commits
✅ Review `git diff`, use conventional commits (feat:, fix:), NEVER auto-commit or force push → See [Git Workflow](docs/git_workflow.md)

---

## 🎯 Quick Decision Trees

### "Do I need a UI Model?"
```
Simple display? → Use Domain Model
Per-item state (selection/loading)? → Use UI Model with copyWith()
Computed UI properties (formatted text)? → Use UI Model
```
See [UI Models Skill](.claude/skills/ui-models/Skill.md)

### "Singleton or Factory?"
```
DataSource/Repository → Singleton
UseCase/BLoC → Factory ⚠️ (prevents state leaks)
Utils/Services (stateless) → Singleton
```
See `/setup-di`

### "When to create new UseCase?"
```
New business operation? → Create UseCase
Just fetching data (no logic)? → Still create UseCase (maintains architectural consistency, easier to add logic later, uniform testing pattern)
Multiple repositories needed? → Create UseCase that coordinates them
Simple CRUD? → One UseCase per operation (Get, Add, Update, Delete)
```
See `/create-usecase`

### "When to split BLoCs?"
```
Simple feature (1-3 operations) → Single BLoC
Medium feature (4-6 operations) → Single BLoC with clear events
Complex feature (7+ operations) → Split by sub-feature
  Example: UserBloc → UserAuthBloc + UserProfileBloc
Shared state across features? → Consider separate BLoC
```
See `/create-bloc`

### "Testing Strategy?"
```
Testing Business Logic? → Unit test UseCase
Testing State Management? → BLoC test
Testing UI Layout? → Widget test
Testing User Flow? → Integration test
Testing Data Access? → Repository unit test
```
See [Testing Guide](docs/testing_guide.md)

### "List Performance?"
```
< 20 items → Column/ListView (acceptable)
20-100 items → ListView.builder (recommended)
100+ items → ListView.builder + pagination (required)
1000+ items → ListView.builder + virtualization + pagination (critical)
```
See [Performance Skill](.claude/skills/performance/Skill.md)

### "Mapping Flow"
```
Presentation → UseCaseParams → UseCase → Domain Params → Repository → Entity
Entity → Domain Model (return)
```
See `/create-mapper`

### "Params Types"
```
BLoC → UseCaseParams (in use case file)
UseCase → Domain Params (domain/model/)
Repository → Entity/Request
```
See `/create-usecase`

### "Error Handling?"
```
Repository catches exception? → Return Result.failure(AppError)
UseCase validates input? → Return Result.failure(ValidationError)
BLoC handles Result? → Use .fold() to emit states
Never throw exceptions from Repository/UseCase ⚠️
```
See [Result Skill](.claude/skills/result/Skill.md)

---


## 📚 Architecture Guide & Slash Commands

**Architecture Foundation:**
- [Architecture Guide](docs/flutter_architecture.md) - Complete feature generation order, theory + implementation (Domain → Data → DI → Presentation)

**When to use:**
- `/create-feature` - New features requiring all layers (Domain → Data → Presentation) at once
- Individual commands - Adding components to existing features or when you need granular control

**Action Commands (Generate discrete components):**
| Command | Purpose | Example |
|---------|---------|---------|
| `/create-feature` | **Complete CRUD feature** (all layers at once) | `/create-feature Todo --crud=full` |
| `/create-bloc` | State management with sealed States/Events | `/create-bloc TodoBloc` |
| `/create-usecase` | Business logic with three-tier params | `/create-usecase GetTodosUseCase` |
| `/create-repository` | Data access pattern | `/create-repository TodoRepository` |
| `/create-entity` | Isar entities and 4-layer models | `/create-entity TodoEntity` |
| `/create-mapper` | Extension method transformations | `/create-mapper TodoEntity` |
| `/create-page` | Complete pages with BLoC & routing | `/create-page TodoListPage` |
| `/create-widget` | Reusable widgets with resources | `/create-widget PrimaryButton` |
| `/create-test` | Unit/BLoC/Widget/Integration tests | `/create-test TodoBloc --type=bloc` |
| `/setup-navigation` | GoRouter with nested routes, bottom tabs (deep links optional) | `/setup-navigation` |
| `/setup-di` | GetIt dependency injection | `/setup-di` |
| `/sync-figma` | Sync design tokens from Figma to Flutter resources | `/sync-figma` |

**Reference Skills (Documentation/Guidelines):**
| Skill | Purpose |
|-------|---------|
| [Result](.claude/skills/result/Skill.md) | Result<A, B> error handling |
| [UI Models](.claude/skills/ui-models/Skill.md) | UI models vs domain models |
| [Naming](.claude/skills/naming/Skill.md) | Naming conventions |
| [Performance](.claude/skills/performance/Skill.md) | List builders, caching, optimization |
| [API Integration](.claude/skills/api-integration/Skill.md) | HTTP client, DTOs, authentication, error handling |

More details: [Architecture Guide](docs/flutter_architecture.md)

---

## 🔐 Critical Rules (Top 5)

1. **NEVER auto-commit** - Always review `git diff` first
2. **NEVER register UseCases/BLoCs as Singleton** - Always use Factory (prevents state leaks)
3. **NEVER skip error handling** - Always use Result<A, B>
4. **NEVER hardcode resources** - Use centralized colors/dimens/icons/strings
5. **ALWAYS follow Clean Architecture** - Domain → Data → Presentation

See [Architecture Guide](docs/flutter_architecture.md) for complete rules.

---

## 🚨 Top 3 Common Mistakes

1. **UseCase/BLoC registered as Singleton** → Always use Factory (prevents state leaks)
2. **Mappers in domain layer** → Put in data/presentation layers only
3. **Forgetting `await getIt.allReady()`** → Add before `runApp()`

See [Common Mistakes Guide](docs/common_mistakes.md) for complete list by category.

---

## ✅ Pre-Commit (Top 3)

1. `git diff` - **Review ALL changes**
2. `flutter analyze` - Check code quality
3. `flutter test` - Run tests

See [Git Workflow Guide](docs/git_workflow.md) for complete checklist and conventions.

---

## 🚀 Common Tasks

| Task | Command |
|------|---------|
| **Complete feature** | `/create-feature Todo --crud=full` or [Architecture Guide](docs/flutter_architecture.md#complete-feature-generation-order) |
| **Create Page** | `/create-page TodoListPage` |
| **Create BLoC** | `/create-bloc TodoBloc` |
| **Create UseCase** | `/create-usecase GetTodosUseCase` |
| **Create Repository** | `/create-repository TodoRepository` |
| **Create Entity** | `/create-entity TodoEntity` |
| **Create Widget** | `/create-widget PrimaryButton` |
| **Create Tests** | `/create-test TodoBloc --type=bloc` |
| **Setup DI** | `/setup-di` |
| **Setup Navigation** | `/setup-navigation` |
| **Sync Figma** | `/sync-figma` |

**More:** [Commands Guide](docs/commands_guide.md) | [Naming](.claude/skills/naming/Skill.md) | [UI Models](.claude/skills/ui-models/Skill.md) | [Result](.claude/skills/result/Skill.md)

---

## 💡 Before Generating Code

**Quick checks:**
1. ✅ Following Clean Architecture (Domain → Data → Presentation)?
2. ✅ Using correct params tier (UseCaseParams → Domain Params)?
3. ✅ Dependencies registered correctly (UseCase/BLoC = Factory)?
4. ✅ Error handling with Result<A, B>?
5. ✅ Using centralized resources (no hardcoded values)?

**If unsure:** Check [Decision Trees](#-quick-decision-trees) or [Architecture Guide](docs/flutter_architecture.md)

---

**Last Updated:** 2025-11-01
**Version:** 3.0 (Major improvements: Testing Guide, new commands /create-test, /create-page, /create-feature, Performance skill)
- AppError should be in Domain layer
- Result should always be placed into domain layer... and get the original Result from result skill