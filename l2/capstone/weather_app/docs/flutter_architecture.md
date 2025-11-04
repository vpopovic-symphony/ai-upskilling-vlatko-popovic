# Architecture Guide

Clean Architecture principles, layer responsibilities, and data flow patterns for Flutter projects.

> **Quick rules:** See [CLAUDE.md](../CLAUDE.md)
> **Commands:** See [Slash Commands](../CLAUDE.md#-architecture-guide--slash-commands) for discrete components
> **Reference Skills:** See [Skills](../.claude/skills/) for patterns and guidelines

---

## Table of Contents
1. [Clean Architecture Overview](#clean-architecture-overview)
2. [Project Structure](#project-structure)
3. [Layer Principles](#layer-principles)
4. [Data Flow & Mapping](#data-flow--mapping)
5. [Complete Feature Generation Order](#complete-feature-generation-order)
6. [Naming Conventions](#naming-conventions)
7. [Resources & Design System](#resources--design-system)
8. [Implementation References](#implementation-references)

---

## Clean Architecture Overview

Clean Architecture separates code into independent, testable layers with clear boundaries and responsibilities.

### Architecture Diagram

```
        UI Layer (Presentation)
              ↓
        BLoC/State Management
              ↓
        Use Cases (Domain)
              ↓
        Repositories (Domain)
              ↓
        Data Sources (Data)
```

### Benefits

- **Testable layers** - Each layer can be tested in isolation
- **Clear separation** - Business logic independent of UI and frameworks
- **Easy to scale** - Add features without affecting existing code
- **Reusable domain logic** - Same business rules across platforms

### Layer Responsibilities

| Layer | Responsibility | Dependencies | Constraints |
|-------|---------------|--------------|-------------|
| **Presentation** | UI, widgets, BLoCs, state management | Domain | Can import from Domain only |
| **Domain** | Business logic, use cases, entities | None | **Pure Dart** - NO Flutter, NO external libs |
| **Data** | Data sources, repositories, API/DB access | Domain | Implements Domain interfaces |

---

## Project Structure

```
lib/
├── core/                    # Error handling, DI, utilities
│   ├── error/               # Result, AppError
│   ├── di/                  # service_locator.dart
│   └── utils/
│
├── domain/                  # Pure Dart business logic
│   ├── model/               # Domain models, params
│   ├── repository/          # Repository interfaces
│   └── usecase/             # Use cases
│
├── data/                    # Repositories, entities, datasources
│   ├── datasource/
│   │   ├── entity/          # Isar entities + mappers
│   │   ├── local/           # LocalDataSource interface & impl
│   │   └── remote/          # RemoteDataSource interface & impl
│   └── repository/          # Repository implementations
│
└── presentation/            # UI, BLoCs, resources
    ├── feature/[feature]/
    │   ├── bloc/            # BLoC, Events, States, UI Models
    │   ├── page/            # Pages/Screens
    │   └── widgets/         # Feature-specific widgets
    └── resources/           # AppColors, AppDimens, AppStrings, etc.
```

---

## Layer Principles

### Domain Layer

**Pure business logic - NO Flutter, NO external libs, NO imports from Data or Presentation**

- Domain models (business entities)
- Repository interfaces (abstract contracts)
- Use cases (business operations)
- Domain params (passed to repository)
- Result/Error types (Success/Failure)

See: `/create-usecase` command, [Result](../.claude/skills/result/Skill.md) skill, [Naming](../.claude/skills/naming/Skill.md) skill

### Domain Layer Independence

The domain layer is completely independent—it should **never import** from Data or Presentation layers.

**Dependency flow (one-way upward only):**

```
Presentation Layer
       ↓ (uses)
Use Cases (Domain)
       ↓ (uses)
Repositories (Domain - abstract only)
       ↓ (implemented by)
Data Layer
```

**Key principle:** Domain defines contracts (interfaces), Data implements them. Other layers depend on Domain, never the reverse.

---

### Data Layer

**Connect domain to data sources (API, Database) with all mapping and error handling**

- Entities (local storage - Isar)
- API Models (remote structures)
- Mappers (Entity → Domain, Params → Entity)
- DataSources (local/remote implementations)
- Repositories (implement domain interfaces, catch exceptions → Result<Success, AppError>)

See: `/create-repository`, `/create-entity`, `/create-mapper` commands

---

### Presentation Layer

**UI, state management, and user interactions with centralized resources**

- BLoCs with sealed States/Events (Initial, Loading, Loaded, Error)
- UI Models (optional - only if UI-specific state needed)
- UI Mappers (Domain → UI)
- Widgets & Pages (const constructors, use centralized resources)
- Resources (AppColors, AppDimens, AppStrings, AppIcons - centralized)

See: `/create-bloc` command, [UI Models](../.claude/skills/ui-models/Skill.md) skill

---

## Data Flow & Mapping

### The Contract: Domain Models as Shared Interface

**Key Rule:** Domain models are the ONLY shared contract across layers. Presentation and Data layers depend *on Domain*, never on each other.

```
┌──────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  - User interactions                                         │
│  - Input models (form data, UI state)                        │
│  - Converts: Input → UseCaseParams → Domain Params           │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ↓ (Domain Params)
                       │
        ┌──────────────────────────────────────┐
        │      DOMAIN LAYER (Pure Logic)       │
        │  - Business rules                    │
        │  - UseCases                          │
        │  - Domain Models (shared contract)   │
        │  - Repository interfaces             │
        │  - Params (input types)              │
        └──────────────────────────────────────┘
                       │
                       ↓ (Domain Params)
                       │
┌──────────────────────┴───────────────────────────────────────┐
│                     DATA LAYER                               │
│  - Repository implementations                                │
│  - DataSources (local, remote)                               │
│  - Converts: Params → Request/Entity → Domain Model          │
│  - Owns all mapping responsibility                           │
└──────────────────────────────────────────────────────────────┘
```

### Mapping Responsibility by Layer

| Layer | Responsibility | Example | Reference |
|-------|---|---|---|
| **Presentation** | Input → UseCaseParams | Form data → AddTodoUseCaseParams | `/create-usecase` |
| **Domain** | UseCaseParams → Domain Params | AddTodoUseCaseParams → AddTodoParams | `/create-usecase` |
| **Data** | Domain Params → Infrastructure | AddTodoParams → TodoEntity/TodoRequest | `/create-mapper` |

**Three-Tier Params System:**

```
┌────────────────────────────────────────┐
│ PRESENTATION → USE CASE                │
│ AddTodoUseCaseParams                   │
│ (in use case file)                     │
└────────────────────────────────────────┘
              ↓ converts to
┌────────────────────────────────────────┐
│ USE CASE → REPOSITORY                  │
│ AddTodoParams                          │
│ (in domain/model/)                     │
└────────────────────────────────────────┘
              ↓ maps to
┌────────────────────────────────────────┐
│ REPOSITORY → DATASOURCE                │
│ TodoEntity / TodoRequest               │
│ (in data/datasource/.../entity/)       │
└────────────────────────────────────────┘
```

**Summary:** Map at layer boundaries. Presentation: Input → UseCaseParams | Domain: UseCaseParams → Params | Data: Params → Request/Entity.

---

## Complete Feature Generation Order

Generate features in this order to avoid dependency errors: **Domain → Data → DI → Presentation**

### 1️⃣ Domain Layer (Pure Dart)

Create in this order:
```
domain/
├── model/
│   ├── todo.dart                    # Domain model
│   └── add_todo_params.dart         # Domain params
├── repository/
│   └── todo_repository.dart         # Interface (abstract)
└── usecase/
    ├── get_todos_usecase.dart       # GetTodosUseCase + GetTodosUseCaseParams
    └── add_todo_usecase.dart        # AddTodoUseCase + AddTodoUseCaseParams
```

**Key:** No Flutter imports, no external dependencies

```dart
// domain/model/todo.dart
class Todo {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  const Todo({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.createdAt,
  });
}

// domain/repository/todo_repository.dart
abstract interface class TodoRepository {
  Future<Result<List<Todo>, AppError>> getTodos();
  Future<Result<void, AppError>> addTodo(AddTodoParams params);
}

// domain/usecase/get_todos_usecase.dart
class GetTodosUseCase {
  final TodoRepository _repository;

  GetTodosUseCase(this._repository);

  Future<Result<List<Todo>, AppError>> call() async {
    return _repository.getTodos();
  }
}
```

Use `/create-usecase` command for detailed patterns.

### 2️⃣ Data Layer (Infrastructure)

Create in this order:
```
data/
├── datasource/
│   ├── entity/
│   │   ├── todo_entity.dart                 # @collection Isar entity
│   │   └── mappers/
│   │       └── todo_mapper.dart             # Entity → Domain
│   ├── todo_datasource.dart                 # Interface
│   └── todo_datasource_impl.dart            # Implementation
└── repository/
    └── todo_repository_impl.dart            # Implements domain interface
```

```dart
// data/datasource/entity/todo_entity.dart
@collection
class TodoEntity {
  Id? id;
  late String title;
  late bool isCompleted;
  late DateTime createdAt;
}

// data/datasource/entity/mappers/todo_mapper.dart
extension TodoMapper on TodoEntity {
  Todo toDomain() => Todo(...);
}

// data/datasource/todo_datasource_impl.dart
class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final Isar _isar;

  @override
  Future<List<TodoEntity>> getTodos() async {
    return _isar.todoEntitys.where().findAll();
  }

  @override
  Future<void> insert(TodoEntity entity) async {
    await _isar.writeTxn(() => _isar.todoEntitys.put(entity));
  }
}

// data/repository/todo_repository_impl.dart
class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource _datasource;

  @override
  Future<Result<List<Todo>, AppError>> getTodos() async {
    try {
      final entities = await _datasource.getTodos();
      return Result.success(entities.map((e) => e.toDomain()).toList());
    } catch (e) {
      return Result.failure(AppError.database('$e'));
    }
  }
}
```

Use `/create-entity`, `/create-mapper`, `/create-repository` commands for detailed patterns.

### 3️⃣ Dependency Injection

Register in order:
```dart
// di/service_locator.dart
Future<void> setupDependencies() async {
  // 1. DataSource (async init)
  getIt.registerSingletonAsync<Isar>(...);
  getIt.registerSingletonAsync<TodoLocalDataSource>(...);

  // 2. Repository (depends on DataSource)
  getIt.registerSingletonWithDependencies<TodoRepository>(
    () => TodoRepositoryImpl(getIt()),
    dependsOn: [TodoLocalDataSource],
  );

  // 3. UseCases (factory)
  getIt.registerFactory(() => GetTodosUseCase(getIt()));
  getIt.registerFactory(() => AddTodoUseCase(getIt()));

  // 4. BLoCs (factory)
  getIt.registerFactory<TodoBloc>(
    () => TodoBloc(getIt(), getIt()),
  );

  await getIt.allReady();
}
```

Use `/setup-di` command for detailed patterns and why Factory is critical for UseCases/BLoCs.

### 4️⃣ Presentation Layer (UI)

Create in this order:
```
└── presentation/            # UI, BLoCs, resources
    ├── feature/[feature]/
    │   ├── bloc/            # BLoC, Events, States, UI Models
    │   ├── page/            # Pages/Screens
    │   └── widgets/         # Feature-specific widgets
```

```dart
// presentation/bloc/todo_state.dart
sealed class TodoState {}

class TodoInitial extends TodoState {}
class TodoLoading extends TodoState {}
class TodoLoaded extends TodoState {
  final List<Todo> todos;
  TodoLoaded({required this.todos});
}
class TodoError extends TodoState {
  final String message;
  TodoError(this.message);
}

// presentation/bloc/todo_event.dart
sealed class TodoEvent {}

class GetTodosEvent extends TodoEvent {}
class AddTodoEvent extends TodoEvent {
  final String title;
  AddTodoEvent(this.title);
}

// presentation/bloc/todo_bloc.dart
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUseCase _getTodosUseCase;
  final AddTodoUseCase _addTodoUseCase;

  TodoBloc(this._getTodosUseCase, this._addTodoUseCase)
      : super(TodoInitial()) {
    on<GetTodosEvent>(_onGetTodos);
    on<AddTodoEvent>(_onAddTodo);
  }

  Future<void> _onGetTodos(GetTodosEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final result = await _getTodosUseCase.call();
    result.fold(
      onSuccess: (todos) => emit(TodoLoaded(todos: todos)),
      onFailure: (error) => emit(TodoError(error.message)),
    );
  }
}

// presentation/page/todo_page.dart
class TodoPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<TodoBloc>()..add(GetTodosEvent()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Todos')),
        body: BlocBuilder<TodoBloc, TodoState>(
          builder: (context, state) {
            return switch (state) {
              TodoInitial() => const SizedBox.shrink(),
              TodoLoading() => const Center(child: CircularProgressIndicator()),
              TodoLoaded(:final todos) => ListView.builder(
                itemCount: todos.length,
                itemBuilder: (context, index) => ListTile(
                  title: Text(todos[index].title),
                ),
              ),
              TodoError(:final message) => Center(child: Text(message)),
            };
          },
        ),
      ),
    );
  }
}
```

Use `/create-bloc` and `/create-widget` commands for detailed patterns.

### Verification Checklist

**Domain Layer:**
- ✅ No Flutter imports
- ✅ No external packages except Result/AppError
- ✅ Models are immutable (const constructors)
- ✅ Repository interface defined

**Data Layer:**
- ✅ Entity has @collection annotation
- ✅ Mappers convert Entity → Domain
- ✅ DataSource handles DB operations
- ✅ Repository catches exceptions → Result
- ✅ All methods return Result<T, AppError>

**Presentation Layer:**
- ✅ Sealed State and Event classes
- ✅ BLoC uses emit() for state changes
- ✅ All Results handled with fold()
- ✅ BLocProvider wraps page
- ✅ BLocBuilder listens to state changes

**DI:**
- ✅ DataSources registered async
- ✅ Repositories registered with dependencies
- ✅ UseCases registered as Factory
- ✅ BLoCs registered as Factory
- ✅ await getIt.allReady() before runApp()

### Key Principles

1. **Bottom-up dependency:** Domain ← Data ← Presentation
2. **Always return Result:** No exceptions leak out of data layer
3. **Immutability:** const constructors, final fields, sealed classes
4. **Single responsibility:** Each layer has one job
5. **Testability:** All classes injectable via DI

---

## Naming Conventions

Consistent naming across all layers ensures clarity and maintainability.

### File and Class Naming Reference

| Component | Class Name | File Name | Location |
|-----------|-----------|-----------|----------|
| **Domain Model** | `Todo` | `todo.dart` | `domain/model/` |
| **Domain Params** | `AddTodoParams` | `add_todo_params.dart` | `domain/model/` |
| **Repository Interface** | `TodoRepository` | `todo_repository.dart` | `domain/repository/` |
| **Repository Impl** | `TodoRepositoryImpl` | `todo_repository_impl.dart` | `data/repository/` |
| **UseCase** | `GetTodosUseCase` | `get_todos_use_case.dart` | `domain/use_case/` |
| **UseCaseParams** | `AddTodoUseCaseParams` | (inside use case file) | (inside use case file) |
| **Entity** | `TodoEntity` | `todo_entity.dart` | `data/datasource/entity/` |
| **BLoC** | `TodoBloc` | `todo_bloc.dart` | `presentation/feature/[name]/bloc/` |
| **State** | `TodoState` (sealed) | `todo_state.dart` | `presentation/feature/[name]/bloc/` |
| **Event** | `TodoEvent` (sealed) | `todo_event.dart` | `presentation/feature/[name]/bloc/` |
| **UI Model** | `TodoUIModel` | `todo_ui_model.dart` | `presentation/feature/[name]/bloc/` |
| **Widget** | `PrimaryButton` | `primary_button.dart` | `presentation/feature/[name]/widgets/` |
| **Page** | `TodoListPage` | `todo_list_page.dart` | `presentation/feature/[name]/page/` |

### Key Naming Rules

1. **PascalCase** for class names: `GetTodosUseCase`, `TodoBloc`
2. **snake_case** for file names: `get_todos_use_case.dart`, `todo_bloc.dart`
3. **Suffix patterns:**
   - Repository implementations: `*RepositoryImpl`
   - Entities: `*Entity`
   - Use cases: `*UseCase`
   - BLoCs: `*Bloc`
   - UI Models: `*UIModel`
   - Pages: `*Page`
4. **UseCaseParams location:** Always inside the use case file, not in separate file
5. **Domain Params location:** Always in `domain/model/` as separate file

See [Naming Skill](../.claude/skills/naming/Skill.md) for additional patterns and edge cases.

---

## Resources & Design System

All design tokens must be centralized in `presentation/resources/` to avoid hardcoding values throughout the app.

### Resource Structure

```
presentation/resources/
├── colors/
│   └── app_colors.dart          # Semantic color names
├── dimens/
│   └── app_dimens.dart          # Spacing scale, sizes
├── icons/
│   └── app_icons.dart           # Icon constants
├── strings/
│   └── app_strings.dart         # All user-facing text
└── typography/
    └── text_styles.dart         # Text style definitions
```

### AppColors (Semantic Naming)

```dart
abstract class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF6200EE);
  static const Color secondary = Color(0xFF03DAC6);

  // Semantic colors
  static const Color error = Color(0xFFB00020);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);

  // Text colors
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
}
```

### AppDimens (8pt Grid System)

```dart
abstract class AppDimens {
  // Spacing scale
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;

  // Border radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 16.0;

  // Icon sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
}
```

### AppStrings (Internationalization Ready)

```dart
abstract class AppStrings {
  static const String appName = 'App Name';
  static const String errorNetwork = 'Network error. Please check your connection.';
  static const String emptyListMessage = 'No items found';
}
```

### AppIcons (Centralized Icons)

```dart
abstract class AppIcons {
  static const IconData add = Icons.add;
  static const IconData delete = Icons.delete;
  static const IconData edit = Icons.edit;
}
```

### Usage in Widgets

```dart
// ✅ CORRECT: Use centralized resources
Container(
  padding: const EdgeInsets.all(AppDimens.spacing16),
  decoration: BoxDecoration(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
  ),
  child: Text(
    AppStrings.appName,
    style: AppTextStyles.heading1,
  ),
)

// ❌ WRONG: Hardcoded values
Container(
  padding: const EdgeInsets.all(16.0),
  decoration: BoxDecoration(
    color: Color(0xFF6200EE),
    borderRadius: BorderRadius.circular(8.0),
  ),
  child: Text(
    'App Name',
    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
  ),
)
```

**Benefits:**
- Single source of truth for design tokens
- Easy theme switching (light/dark mode)
- Consistent spacing and colors across app
- Easy to sync with Figma using `/sync-figma`

See `/create-widget` and `/sync-figma` commands for generating and syncing resources.

---

## Implementation References

See [CLAUDE.md Slash Commands & Reference Skills](../CLAUDE.md#-slash-commands--reference-skills) for all action commands and reference skills.

**Action Commands:**
- `/create-bloc` - BLoC state management
- `/create-usecase` - UseCase business logic
- `/create-repository` - Repository data access
- `/create-entity` - Isar entities
- `/create-mapper` - Extension method mappers
- `/setup-di` - GetIt dependency injection
- `/create-widget` - Reusable widgets
- `/setup-navigation` - GoRouter configuration
- `/sync-figma` - Figma design token sync

**Reference Skills:**
- [Result](../.claude/skills/result/Skill.md) - Result<A, B> error handling
- [UI Models](../.claude/skills/ui-models/Skill.md) - UI vs domain models decision
- [Naming](../.claude/skills/naming/Skill.md) - Naming conventions

---

**Version:** 2.1 (Complete feature generation guide merged)
**Last Updated:** 2024
