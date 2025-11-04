---
name: Repository Pattern
description: Data access layer with error handling and mapper integration
version: 1.2.0
accepts_arguments: true
arguments:
  - name: repository_name
    description: Name of the Repository to create (e.g., TodoRepository, UserRepository)
    required: false
    type: string
---

# Repository Pattern

Interface in domain layer, implementation in data layer. Converts exceptions to Result.

## Command Usage

```
/create-repository TodoRepository
/create-repository UserRepository
/create-repository ProductRepository
```

**Without argument:** `/create-repository` → Claude will prompt for the Repository name

**Auto-generated files:**
- `domain/repository/[snake_case_name]_repository.dart` (interface)
- `data/repository/[snake_case_name]_repository_impl.dart` (implementation)
- `data/datasource/[snake_case_name]_local_datasource.dart` (data source interface & impl)

## Interface (Domain Layer)

```dart
// domain/repository/todo_repository.dart
abstract interface class TodoRepository {
  Future<Result<List<Todo>, AppError>> getTodos();
  Future<Result<void, AppError>> addTodo(AddTodoParams params);
  Future<Result<void, AppError>> deleteTodo(String id);
}
```

## Implementation (Data Layer)

```dart
// data/repository/todo_repository_impl.dart
class TodoRepositoryImpl implements TodoRepository {
  final TodoLocalDataSource _datasource;

  TodoRepositoryImpl({required TodoLocalDataSource datasource})
      : _datasource = datasource;

  @override
  Future<Result<List<Todo>, AppError>> getTodos() async {
    try {
      final entities = await _datasource.getTodos();
      return Result.success(entities.map((e) => e.toDomain()).toList());
    } catch (e) {
      return Result.failure(AppError.database('Failed to get todos: $e'));
    }
  }

  @override
  Future<Result<void, AppError>> addTodo(AddTodoParams params) async {
    try {
      final entity = TodoEntity(
        id: DateTime.now().toString(),
        title: params.title,
        isCompleted: false,
        createdAt: DateTime.now(),
      );
      await _datasource.insert(entity);
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppError.database('Failed to add todo: $e'));
    }
  }

  @override
  Future<Result<void, AppError>> deleteTodo(String id) async {
    try {
      await _datasource.delete(id);
      return Result.success(null);
    } catch (e) {
      return Result.failure(AppError.database('Failed to delete todo: $e'));
    }
  }
}
```

## Data Source (Internal)

```dart
// data/datasource/todo_local_datasource.dart
abstract interface class TodoLocalDataSource {
  Future<List<TodoEntity>> getTodos();
  Future<void> insert(TodoEntity entity);
  Future<void> delete(String id);
}

// data/datasource/todo_local_datasource_impl.dart
class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final Isar _isar;

  TodoLocalDataSourceImpl({required Isar isar}) : _isar = isar;

  @override
  Future<List<TodoEntity>> getTodos() async {
    return _isar.todoEntitys.where().findAll();
  }

  @override
  Future<void> insert(TodoEntity entity) async {
    await _isar.writeTxn(() => _isar.todoEntitys.put(entity));
  }

  @override
  Future<void> delete(String id) async {
    await _isar.writeTxn(() => _isar.todoEntitys.filter().idEqualTo(id).deleteAll());
  }
}
```

## Mapper (Extension)

```dart
// data/datasource/entity/mappers/todo_mapper.dart
extension TodoMapper on TodoEntity {
  Todo toDomain() {
    return Todo(
      id: id,
      title: title,
      isCompleted: isCompleted,
      createdAt: createdAt,
    );
  }
}
```

## DI Registration

```dart
// Singleton: depends on DataSource being ready
getIt.registerSingletonWithDependencies<TodoRepository>(
  () => TodoRepositoryImpl(datasource: getIt<TodoLocalDataSource>()),
  dependsOn: [TodoLocalDataSource],
);
```

## Checklist

- ✅ Interface in domain/, impl in data/
- ✅ All methods return Result<T, AppError>
- ✅ Catch exceptions, convert to AppError
- ✅ Use mappers to convert Entity → Domain
- ✅ DataSource handles low-level operations
- ✅ Repository handles business logic (error handling, mapping)
- ✅ Register as Singleton in DI
