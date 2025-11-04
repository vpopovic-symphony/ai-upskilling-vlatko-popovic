---
name: Feature Generation
description: Generate complete CRUD feature across all layers (Domain → Data → DI → Presentation)
version: 1.0.0
accepts_arguments: true
arguments:
  - name: feature_name
    description: Name of the feature to create (e.g., Todo, User, Product)
    required: false
    type: string
  - name: crud
    description: CRUD operations scope (basic, full, custom)
    required: false
    type: string
---

# Complete Feature Generation

Generate a full-stack feature with all layers: Domain models, UseCases, Repository, Entity, Mappers, BLoC, and Pages.

## Command Usage

```
/create-feature Todo
/create-feature User --with-api
/create-feature Product --crud=full
```

**Without argument:** `/create-feature` → Claude will prompt for the feature name

**Options:**
- `--crud=full` - Generate all CRUD operations (Create, Read, Update, Delete)
- `--crud=read` - Only read operations (Get, GetById)
- `--with-api` - Include remote data source for API integration
- `--with-tests` - Generate test files for all components

## What Gets Generated

For `/create-feature Todo --crud=full`, the following structure is created:

```
lib/
├── domain/
│   ├── model/
│   │   ├── todo.dart                       # Domain model
│   │   ├── add_todo_params.dart            # Domain params
│   │   └── update_todo_params.dart
│   ├── repository/
│   │   └── todo_repository.dart            # Repository interface
│   └── use_case/
│       ├── get_todos_use_case.dart         # List all
│       ├── get_todo_by_id_use_case.dart    # Get single
│       ├── add_todo_use_case.dart          # Create
│       ├── update_todo_use_case.dart       # Update
│       └── delete_todo_use_case.dart       # Delete
│
├── data/
│   ├── datasource/
│   │   ├── entity/
│   │   │   ├── todo_entity.dart            # Isar entity
│   │   │   └── mappers/
│   │   │       └── todo_mapper.dart        # Entity ↔ Domain
│   │   ├── todo_local_datasource.dart      # Interface
│   │   └── todo_local_datasource_impl.dart # Implementation
│   └── repository/
│       └── todo_repository_impl.dart       # Repository implementation
│
└── presentation/
    └── feature/
        └── todo/
            ├── bloc/
            │   ├── todo_bloc.dart          # BLoC logic
            │   ├── todo_event.dart         # Sealed events
            │   └── todo_state.dart         # Sealed states
            ├── page/
            │   ├── todo_list_page.dart     # List view
            │   ├── todo_details_page.dart  # Details view
            │   └── todo_form_page.dart     # Add/Edit form
            └── widgets/
                ├── todo_card.dart          # List item
                └── todo_form_fields.dart   # Form inputs
```

Plus:
- DI registration in `lib/core/di/service_locator.dart`
- Router updates in `lib/core/router/app_router.dart`
- Test files if `--with-tests` specified

## Generation Order

Follows Clean Architecture dependency flow: **Domain → Data → DI → Presentation**

### Step 1: Domain Layer (Pure Dart)

#### domain/model/todo.dart
```dart
class Todo {
  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Todo({
    required this.id,
    required this.title,
    this.description,
    required this.isCompleted,
    required this.createdAt,
    this.updatedAt,
  });

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
```

#### domain/repository/todo_repository.dart
```dart
abstract interface class TodoRepository {
  Future<Result<List<Todo>, AppError>> getTodos();
  Future<Result<Todo, AppError>> getTodoById(String id);
  Future<Result<void, AppError>> addTodo(AddTodoParams params);
  Future<Result<void, AppError>> updateTodo(UpdateTodoParams params);
  Future<Result<void, AppError>> deleteTodo(String id);
}
```

#### domain/use_case/get_todos_use_case.dart
```dart
class GetTodosUseCase {
  final TodoRepository _repository;

  GetTodosUseCase(this._repository);

  Future<Result<List<Todo>, AppError>> call() async {
    return _repository.getTodos();
  }
}
```

#### domain/use_case/add_todo_use_case.dart
```dart
class AddTodoUseCase {
  final TodoRepository _repository;

  AddTodoUseCase(this._repository);

  Future<Result<void, AppError>> call(AddTodoUseCaseParams params) async {
    // Validation
    if (params.title.trim().isEmpty) {
      return Result.failure(AppError.validation('Title cannot be empty'));
    }

    if (params.title.length < 3) {
      return Result.failure(
        AppError.validation('Title must be at least 3 characters'),
      );
    }

    // Convert to domain params
    final domainParams = AddTodoParams(
      title: params.title.trim(),
      description: params.description?.trim(),
    );

    return _repository.addTodo(domainParams);
  }
}

class AddTodoUseCaseParams {
  final String title;
  final String? description;

  AddTodoUseCaseParams({
    required this.title,
    this.description,
  });
}
```

### Step 2: Data Layer

#### data/datasource/entity/todo_entity.dart
```dart
import 'package:isar/isar.dart';

part 'todo_entity.g.dart';

@collection
class TodoEntity {
  Id? id;

  late String title;

  String? description;

  late bool isCompleted;

  late DateTime createdAt;

  DateTime? updatedAt;

  TodoEntity();
}
```

#### data/datasource/entity/mappers/todo_mapper.dart
```dart
extension TodoEntityMapper on TodoEntity {
  Todo toDomain() {
    return Todo(
      id: id.toString(),
      title: title,
      description: description,
      isCompleted: isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension TodoDomainMapper on Todo {
  TodoEntity toEntity() {
    return TodoEntity()
      ..id = int.tryParse(id)
      ..title = title
      ..description = description
      ..isCompleted = isCompleted
      ..createdAt = createdAt
      ..updatedAt = updatedAt;
  }
}

extension AddTodoParamsMapper on AddTodoParams {
  TodoEntity toEntity() {
    return TodoEntity()
      ..title = title
      ..description = description
      ..isCompleted = false
      ..createdAt = DateTime.now();
  }
}
```

#### data/datasource/todo_local_datasource_impl.dart
```dart
class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final Isar _isar;

  TodoLocalDataSourceImpl(this._isar);

  @override
  Future<List<TodoEntity>> getTodos() async {
    return _isar.todoEntitys.where().sortByCreatedAtDesc().findAll();
  }

  @override
  Future<TodoEntity?> getTodoById(int id) async {
    return _isar.todoEntitys.get(id);
  }

  @override
  Future<void> insert(TodoEntity entity) async {
    await _isar.writeTxn(() async {
      await _isar.todoEntitys.put(entity);
    });
  }

  @override
  Future<void> update(TodoEntity entity) async {
    await _isar.writeTxn(() async {
      entity.updatedAt = DateTime.now();
      await _isar.todoEntitys.put(entity);
    });
  }

  @override
  Future<void> delete(int id) async {
    await _isar.writeTxn(() async {
      await _isar.todoEntitys.delete(id);
    });
  }
}
```

#### data/repository/todo_repository_impl.dart
```dart
class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource _localDataSource;

  TodoRepositoryImpl(this._localDataSource);

  @override
  Future<Result<List<Todo>, AppError>> getTodos() async {
    try {
      final entities = await _localDataSource.getTodos();
      final todos = entities.map((e) => e.toDomain()).toList();
      return Result.success(todos);
    } on IsarError catch (e) {
      return Result.failure(AppError.database('Failed to fetch todos: $e'));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  @override
  Future<Result<Todo, AppError>> getTodoById(String id) async {
    try {
      final entityId = int.tryParse(id);
      if (entityId == null) {
        return Result.failure(AppError.validation('Invalid ID'));
      }

      final entity = await _localDataSource.getTodoById(entityId);
      if (entity == null) {
        return Result.failure(AppError.notFound('Todo not found'));
      }

      return Result.success(entity.toDomain());
    } on IsarError catch (e) {
      return Result.failure(AppError.database('Failed to fetch todo: $e'));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  @override
  Future<Result<void, AppError>> addTodo(AddTodoParams params) async {
    try {
      final entity = params.toEntity();
      await _localDataSource.insert(entity);
      return Result.success(null);
    } on IsarError catch (e) {
      return Result.failure(AppError.database('Failed to add todo: $e'));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  @override
  Future<Result<void, AppError>> updateTodo(UpdateTodoParams params) async {
    try {
      final entityId = int.tryParse(params.id);
      if (entityId == null) {
        return Result.failure(AppError.validation('Invalid ID'));
      }

      final existingEntity = await _localDataSource.getTodoById(entityId);
      if (existingEntity == null) {
        return Result.failure(AppError.notFound('Todo not found'));
      }

      existingEntity
        ..title = params.title
        ..description = params.description
        ..isCompleted = params.isCompleted;

      await _localDataSource.update(existingEntity);
      return Result.success(null);
    } on IsarError catch (e) {
      return Result.failure(AppError.database('Failed to update todo: $e'));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }

  @override
  Future<Result<void, AppError>> deleteTodo(String id) async {
    try {
      final entityId = int.tryParse(id);
      if (entityId == null) {
        return Result.failure(AppError.validation('Invalid ID'));
      }

      await _localDataSource.delete(entityId);
      return Result.success(null);
    } on IsarError catch (e) {
      return Result.failure(AppError.database('Failed to delete todo: $e'));
    } catch (e) {
      return Result.failure(AppError.unknown('Unexpected error: $e'));
    }
  }
}
```

### Step 3: Dependency Injection

#### Updates to core/di/service_locator.dart
```dart
Future<void> setupDependencies() async {
  // ... existing code

  // Todo Feature
  // DataSource
  getIt.registerSingletonAsync<TodoLocalDataSource>(
    () async => TodoLocalDataSourceImpl(getIt<Isar>()),
    dependsOn: [Isar],
  );

  // Repository
  getIt.registerSingletonWithDependencies<TodoRepository>(
    () => TodoRepositoryImpl(getIt()),
    dependsOn: [TodoLocalDataSource],
  );

  // UseCases (Factory)
  getIt.registerFactory(() => GetTodosUseCase(getIt()));
  getIt.registerFactory(() => GetTodoByIdUseCase(getIt()));
  getIt.registerFactory(() => AddTodoUseCase(getIt()));
  getIt.registerFactory(() => UpdateTodoUseCase(getIt()));
  getIt.registerFactory(() => DeleteTodoUseCase(getIt()));

  // BLoC (Factory)
  getIt.registerFactory<TodoBloc>(
    () => TodoBloc(
      getIt<GetTodosUseCase>(),
      getIt<GetTodoByIdUseCase>(),
      getIt<AddTodoUseCase>(),
      getIt<UpdateTodoUseCase>(),
      getIt<DeleteTodoUseCase>(),
    ),
  );

  await getIt.allReady();
}
```

### Step 4: Presentation Layer

#### presentation/feature/todo/bloc/todo_bloc.dart
```dart
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUseCase _getTodosUseCase;
  final GetTodoByIdUseCase _getTodoByIdUseCase;
  final AddTodoUseCase _addTodoUseCase;
  final UpdateTodoUseCase _updateTodoUseCase;
  final DeleteTodoUseCase _deleteTodoUseCase;

  TodoBloc(
    this._getTodosUseCase,
    this._getTodoByIdUseCase,
    this._addTodoUseCase,
    this._updateTodoUseCase,
    this._deleteTodoUseCase,
  ) : super(TodoInitial()) {
    on<GetTodosEvent>(_onGetTodos);
    on<GetTodoByIdEvent>(_onGetTodoById);
    on<AddTodoEvent>(_onAddTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<ToggleTodoEvent>(_onToggleTodo);
  }

  Future<void> _onGetTodos(
    GetTodosEvent event,
    Emitter<TodoState> emit,
  ) async {
    emit(TodoLoading());
    final result = await _getTodosUseCase.call();
    result.fold(
      onSuccess: (todos) => emit(TodoLoaded(todos: todos)),
      onFailure: (error) => emit(TodoError(error.message)),
    );
  }

  Future<void> _onAddTodo(
    AddTodoEvent event,
    Emitter<TodoState> emit,
  ) async {
    emit(TodoLoading());
    final result = await _addTodoUseCase.call(
      AddTodoUseCaseParams(
        title: event.title,
        description: event.description,
      ),
    );
    result.fold(
      onSuccess: (_) => add(GetTodosEvent()),
      onFailure: (error) => emit(TodoError(error.message)),
    );
  }

  // ... other event handlers
}
```

#### presentation/feature/todo/page/todo_list_page.dart
*[See /create-page documentation for complete page implementation]*

### Step 5: Router Integration

#### Updates to core/router/app_router.dart
```dart
final appRouter = GoRouter(
  routes: [
    // ... existing routes

    GoRoute(
      path: TodoListPage.routeName,
      builder: (context, state) => const TodoListPage(),
    ),
    GoRoute(
      path: TodoDetailsPage.routeName,
      builder: (context, state) {
        final todoId = state.pathParameters['id']!;
        return TodoDetailsPage(todoId: todoId);
      },
    ),
    GoRoute(
      path: TodoFormPage.routeName,
      builder: (context, state) {
        final todoId = state.uri.queryParameters['id'];
        return TodoFormPage(todoId: todoId);
      },
    ),
  ],
);
```

## Feature Options

### Read-Only Feature

```
/create-feature Todo --crud=read
```

Generates only:
- Domain: GetTodosUseCase, GetTodoByIdUseCase
- Data: Repository with get methods
- Presentation: List and Details pages (no forms)

### Full CRUD Feature

```
/create-feature Todo --crud=full
```

Generates:
- All CRUD operations (Create, Read, Update, Delete)
- Form pages for add/edit
- Delete confirmation dialogs
- Complete BLoC with all events

### Feature with API

```
/create-feature Todo --with-api
```

Generates additional:
- `todo_remote_datasource.dart` (interface)
- `todo_remote_datasource_impl.dart` (HTTP implementation)
- API models in `data/datasource/remote/model/`
- Repository combines local + remote data sources

### Feature with Tests

```
/create-feature Todo --with-tests
```

Generates test files:
- `test/unit/domain/use_case/*_test.dart`
- `test/unit/data/repository/*_test.dart`
- `test/bloc/todo_bloc_test.dart`
- `test/widget/todo_page_test.dart`

## Verification Checklist

After generation, verify:

**Domain Layer:**
- ✅ No Flutter imports in domain/
- ✅ Domain models are immutable (const constructors)
- ✅ Repository interface defined with Result return types
- ✅ UseCases have validation logic
- ✅ UseCaseParams defined in use case file
- ✅ Domain Params defined in domain/model/

**Data Layer:**
- ✅ Entity has @collection annotation
- ✅ Mappers convert Entity ↔ Domain
- ✅ DataSource handles database operations
- ✅ Repository implements domain interface
- ✅ All methods wrapped in try-catch
- ✅ Errors mapped to AppError

**DI:**
- ✅ DataSource registered as Singleton (async)
- ✅ Repository registered with dependsOn
- ✅ UseCases registered as Factory
- ✅ BLoC registered as Factory
- ✅ await getIt.allReady() called

**Presentation:**
- ✅ Sealed States (Initial, Loading, Loaded, Error)
- ✅ Sealed Events
- ✅ BLoC uses emit() for state changes
- ✅ All Results handled with fold()
- ✅ Pages use BlocProvider
- ✅ Pages use centralized resources
- ✅ Router updated with new routes

**Testing:**
- ✅ Test files generated (if --with-tests)
- ✅ Mocks created for all dependencies
- ✅ Both success and failure cases covered

## Post-Generation Steps

1. **Run Code Generation:**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

2. **Fix Any Imports:**
   ```bash
   dart fix --apply
   ```

3. **Format Code:**
   ```bash
   dart format lib/ test/
   ```

4. **Run Tests:**
   ```bash
   flutter test
   ```

5. **Verify Build:**
   ```bash
   flutter analyze
   flutter build apk --debug
   ```

## Common Customizations

After generation, you may want to:

1. **Add custom fields** to domain model and entity
2. **Add computed properties** to domain model
3. **Add custom validation** in UseCases
4. **Customize UI** in pages and widgets
5. **Add search/filter** functionality
6. **Add pagination** for large lists
7. **Add offline sync** if using API

## Checklist

- ✅ All layers generated (Domain → Data → Presentation)
- ✅ DI registered in correct order
- ✅ Router updated
- ✅ Follows naming conventions
- ✅ Uses Result pattern for errors
- ✅ BLoC uses Factory registration
- ✅ Code generation run successfully
- ✅ All tests pass
- ✅ flutter analyze shows no issues

## Related Documentation

- [Architecture Guide](../docs/flutter_architecture.md#complete-feature-generation-order) - Feature generation theory
- [/create-usecase](create-usecase.md) - Individual UseCase generation
- [/create-bloc](create-bloc.md) - Individual BLoC generation
- [/create-entity](create-entity.md) - Individual Entity generation
- [/create-repository](create-repository.md) - Individual Repository generation
- [/setup-di](setup-di.md) - DI patterns
- [CLAUDE.md](../CLAUDE.md) - Essential rules

---

**Version:** 1.0.0
**Last Updated:** 2025-11-01
