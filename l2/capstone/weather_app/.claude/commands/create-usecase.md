---
name: UseCase Pattern
description: Business logic with three-tier params system and Result error handling
version: 1.2.0
accepts_arguments: true
arguments:
  - name: usecase_name
    description: Name of the UseCase to create (e.g., GetTodosUseCase, AddTodoUseCase)
    required: false
    type: string
---

# UseCase Pattern

Encapsulates business logic, receives params from BLoC, returns Result.

## Command Usage

```
/create-usecase GetTodosUseCase
/create-usecase AddTodoUseCase
/create-usecase DeleteTodoUseCase
```

**Without argument:** `/create-usecase` → Claude will prompt for the UseCase name

**Auto-generated files:**
- `domain/use_case/[snake_case_name]_use_case.dart` (with UseCase class)
- `domain/model/[snake_case_name]_params.dart` (if params needed)

## Three-Tier Params System

**Layer 1: Presentation (BLoC)**
```dart
// In BLoC event handler
context.read<TodoBloc>().add(AddTodoEvent('Buy milk'));
```

**Layer 2: UseCase (converts BLoC input)**
```dart
class AddTodoUseCase {
  final TodoRepository _repository;

  AddTodoUseCase(this._repository);

  // BLoC params → Domain params conversion
  Future<Result<void, AppError>> call(AddTodoUseCaseParams params) async {
    return _repository.addTodo(
      AddTodoParams(title: params.title), // Convert and pass to repository
    );
  }
}

// ⚠️ Important: Keep in use case file, not in domain/model/
class AddTodoUseCaseParams {
  final String title;
  AddTodoUseCaseParams({required this.title});
}
```

**Layer 3: Domain (repository contract)**
```dart
// In domain/model/add_todo_params.dart
class AddTodoParams {
  final String title;
  const AddTodoParams({required this.title});
}

// In domain/repository/
abstract interface class TodoRepository {
  Future<Result<void, AppError>> addTodo(AddTodoParams params);
}
```

## Complete UseCase Example

```dart
class GetTodosUseCase {
  final TodoRepository _repository;

  GetTodosUseCase(this._repository);

  Future<Result<List<Todo>, AppError>> call() async {
    try {
      return await _repository.getTodos();
    } catch (e) {
      return Result.failure(AppError.unknown(e.toString()));
    }
  }
}

class AddTodoUseCase {
  final TodoRepository _repository;

  AddTodoUseCase(this._repository);

  Future<Result<void, AppError>> call(AddTodoUseCaseParams params) async {
    try {
      return await _repository.addTodo(
        AddTodoParams(title: params.title),
      );
    } catch (e) {
      return Result.failure(AppError.unknown(e.toString()));
    }
  }
}

class AddTodoUseCaseParams {
  final String title;
  AddTodoUseCaseParams({required this.title});
}
```

## DI Registration

```dart
// Register as Factory (one per invocation)
getIt.registerFactory(() => GetTodosUseCase(getIt<TodoRepository>()));
getIt.registerFactory(() => AddTodoUseCase(getIt<TodoRepository>()));
```

## BLoC Usage

```dart
// In BLoC event handler
Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
  final result = await _addTodoUseCase.call(
    AddTodoUseCaseParams(title: event.title),
  );

  result.fold(
    onSuccess: (_) => add(GetTodosEvent()),
    onFailure: (error) => emit(TodoError(error.message)),
  );
}
```

## Checklist

- ✅ Three params: UseCaseParams (in file) → Domain Params (in model/) → Entity
- ✅ UseCase receives UseCaseParams from BLoC
- ✅ UseCase converts and passes Domain Params to Repository
- ✅ Returns Result<Output, AppError>
- ✅ Handles exceptions, catches and converts to AppError
- ✅ Register as Factory in DI
- ✅ Call pattern: useCase.call(params)
