# Common Mistakes Guide

Categorized list of common mistakes when implementing Flutter Clean Architecture, with fixes and explanations.

> **Quick Reference:** See [CLAUDE.md](../CLAUDE.md) for essential rules
> **Architecture:** See [Architecture Guide](flutter_architecture.md) for patterns

---

## Table of Contents
1. [Dependency Injection Mistakes](#dependency-injection-mistakes)
2. [Architecture Layer Violations](#architecture-layer-violations)
3. [Error Handling Mistakes](#error-handling-mistakes)
4. [Mapping & Data Flow Mistakes](#mapping--data-flow-mistakes)
5. [Widget & UI Mistakes](#widget--ui-mistakes)
6. [Naming Convention Mistakes](#naming-convention-mistakes)
7. [Testing Mistakes](#testing-mistakes)

---

## Dependency Injection Mistakes

### ❌ Mistake 1: UseCase/BLoC Registered as Singleton

**Wrong:**
```dart
// ❌ BAD: Singleton causes state to persist between screens
getIt.registerSingleton<GetTodosUseCase>(
  GetTodosUseCase(getIt()),
);

getIt.registerSingleton<TodoBloc>(
  TodoBloc(getIt()),
);
```

**Correct:**
```dart
// ✅ GOOD: Factory creates new instance each time
getIt.registerFactory<GetTodosUseCase>(
  () => GetTodosUseCase(getIt()),
);

getIt.registerFactory<TodoBloc>(
  () => TodoBloc(getIt()),
);
```

**Why It Matters:**
- Singleton UseCases/BLoCs leak state between screens
- Multiple screens share the same instance
- State from previous screen affects current screen
- Memory leaks from retained old state

**How to Fix:**
1. Change `registerSingleton` to `registerFactory`
2. Use lambda `() =>` for lazy instantiation
3. Restart app after change

---

### ❌ Mistake 2: Forget `await getIt.allReady()`

**Wrong:**
```dart
// ❌ BAD: DataSources not initialized yet
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupDI(); // Missing await!
  runApp(const MyApp());
}
```

**Correct:**
```dart
// ✅ GOOD: Wait for all async dependencies
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDI(); // Wait for completion
  runApp(const MyApp());
}
```

**Why It Matters:**
- Isar database not initialized
- DataSources return null
- App crashes on first data access

**How to Fix:**
1. Add `await` before `setupDI()`
2. Ensure `setupDI()` returns `Future<void>`
3. Call `await getIt.allReady()` at end of `setupDI()`

---

### ❌ Mistake 3: Register Without `dependsOn`

**Wrong:**
```dart
// ❌ BAD: Repository registered before DataSource ready
getIt.registerSingletonAsync<Isar>(() async => ...);

getIt.registerSingleton<TodoRepository>(
  TodoRepositoryImpl(getIt()), // getIt<Isar>() not ready yet!
);
```

**Correct:**
```dart
// ✅ GOOD: Specify dependencies
getIt.registerSingletonAsync<Isar>(() async => ...);

getIt.registerSingletonWithDependencies<TodoRepository>(
  () => TodoRepositoryImpl(getIt()),
  dependsOn: [Isar], // Wait for Isar first
);
```

**Why It Matters:**
- Wrong initialization order
- Dependencies not ready when accessed
- Runtime errors

**How to Fix:**
1. Use `registerSingletonWithDependencies` for dependent services
2. List all dependencies in `dependsOn` array
3. Register in order: DataSource → Repository → UseCase → BLoC

---

## Architecture Layer Violations

### ❌ Mistake 4: Mappers in Domain Layer

**Wrong:**
```dart
// ❌ BAD: Mapper in domain/model/
// domain/model/todo.dart
class Todo {
  // ...

  TodoEntity toEntity() { // ❌ Domain should not know about Entity
    return TodoEntity(
      id: id,
      title: title,
    );
  }
}
```

**Correct:**
```dart
// ✅ GOOD: Mapper in data layer
// data/datasource/entity/mappers/todo_mapper.dart
extension TodoMapper on TodoEntity {
  Todo toDomain() {
    return Todo(
      id: id.toString(),
      title: title,
    );
  }
}
```

**Why It Matters:**
- Domain layer must be pure Dart (no dependencies)
- Domain should not know about infrastructure (entities)
- Violates dependency inversion principle

**How to Fix:**
1. Remove mapper methods from domain models
2. Create extension methods in data layer
3. Use `/create-mapper` command

---

### ❌ Mistake 5: Import Data Layer in Domain

**Wrong:**
```dart
// ❌ BAD: Domain importing from Data
// domain/repository/todo_repository.dart
import '../../data/datasource/entity/todo_entity.dart'; // ❌ WRONG

abstract interface class TodoRepository {
  Future<Result<List<TodoEntity>, AppError>> getTodos(); // ❌ Should return Todo, not TodoEntity
}
```

**Correct:**
```dart
// ✅ GOOD: Domain only knows domain models
// domain/repository/todo_repository.dart
import '../model/todo.dart';

abstract interface class TodoRepository {
  Future<Result<List<Todo>, AppError>> getTodos(); // ✅ Returns domain model
}
```

**Why It Matters:**
- Domain layer independence broken
- Cannot swap data layer implementations
- Circular dependencies

**How to Fix:**
1. Remove all data layer imports from domain
2. Domain repository returns domain models only
3. Data repository maps Entity → Domain before returning

---

### ❌ Mistake 6: Business Logic in Widget/BLoC

**Wrong:**
```dart
// ❌ BAD: Validation logic in BLoC
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    // ❌ Business logic in BLoC
    if (event.title.isEmpty) {
      emit(TodoError('Title cannot be empty'));
      return;
    }
    if (event.title.length < 3) {
      emit(TodoError('Title must be at least 3 characters'));
      return;
    }

    final result = await _addTodoUseCase.call(event.title);
    // ...
  }
}
```

**Correct:**
```dart
// ✅ GOOD: Validation in UseCase (domain logic)
// domain/use_case/add_todo_use_case.dart
class AddTodoUseCase {
  Future<Result<void, AppError>> call(AddTodoUseCaseParams params) async {
    // ✅ Validation in domain
    if (params.title.isEmpty) {
      return Result.failure(AppError.validation('Title cannot be empty'));
    }
    if (params.title.length < 3) {
      return Result.failure(AppError.validation('Title must be at least 3 characters'));
    }

    return _repository.addTodo(AddTodoParams(title: params.title));
  }
}

// BLoC just handles state
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final result = await _addTodoUseCase.call(AddTodoUseCaseParams(title: event.title));
    result.fold(
      onSuccess: (_) => emit(TodoAdded()),
      onFailure: (error) => emit(TodoError(error.message)),
    );
  }
}
```

**Why It Matters:**
- Business logic not reusable across platforms
- Cannot test logic independently
- BLoC becomes bloated

**How to Fix:**
1. Move all validation to UseCases
2. BLoC only emits states based on Result
3. Use `/create-usecase` command

---

## Error Handling Mistakes

### ❌ Mistake 7: Skip Error Handling in Repository

**Wrong:**
```dart
// ❌ BAD: No try-catch, exception propagates
@override
Future<Result<List<Todo>, AppError>> getTodos() async {
  final entities = await _datasource.getTodos(); // ❌ Can throw
  return Result.success(entities.map((e) => e.toDomain()).toList());
}
```

**Correct:**
```dart
// ✅ GOOD: Catch exceptions, return Result
@override
Future<Result<List<Todo>, AppError>> getTodos() async {
  try {
    final entities = await _datasource.getTodos();
    return Result.success(entities.map((e) => e.toDomain()).toList());
  } on IsarError catch (e) {
    return Result.failure(AppError.database('Failed to fetch todos: $e'));
  } catch (e) {
    return Result.failure(AppError.unknown('Unexpected error: $e'));
  }
}
```

**Why It Matters:**
- Exceptions crash the app
- No way to show error message to user
- Cannot handle different error types

**How to Fix:**
1. Wrap all repository operations in try-catch
2. Return `Result.failure()` with appropriate AppError
3. Handle specific exceptions (IsarError, NetworkError, etc.)

---

### ❌ Mistake 8: Try-Catch in BLoC

**Wrong:**
```dart
// ❌ BAD: BLoC handling exceptions
Future<void> _onGetTodos(GetTodosEvent event, Emitter<TodoState> emit) async {
  emit(TodoLoading());
  try {
    final todos = await _getTodosUseCase.call(); // ❌ Can throw
    emit(TodoLoaded(todos: todos));
  } catch (e) {
    emit(TodoError(e.toString()));
  }
}
```

**Correct:**
```dart
// ✅ GOOD: BLoC uses Result.fold()
Future<void> _onGetTodos(GetTodosEvent event, Emitter<TodoState> emit) async {
  emit(TodoLoading());
  final result = await _getTodosUseCase.call();
  result.fold(
    onSuccess: (todos) => emit(TodoLoaded(todos: todos)),
    onFailure: (error) => emit(TodoError(error.message)),
  );
}
```

**Why It Matters:**
- UseCase should never throw
- BLoC shouldn't handle exceptions directly
- Result pattern provides type-safe error handling

**How to Fix:**
1. UseCase/Repository always return Result
2. BLoC always use `.fold()` to handle Result
3. See [Result Skill](../.claude/skills/result/Skill.md)

---

## Mapping & Data Flow Mistakes

### ❌ Mistake 9: Wrong Params Type

**Wrong:**
```dart
// ❌ BAD: Passing domain params to UseCase
context.read<TodoBloc>().add(
  AddTodoEvent(AddTodoParams(title: 'Buy milk')), // ❌ Should use UseCaseParams
);

// ❌ BAD: UseCase directly receives domain params
class AddTodoUseCase {
  Future<Result<void, AppError>> call(AddTodoParams params) async { // ❌ Should use UseCaseParams
    return _repository.addTodo(params);
  }
}
```

**Correct:**
```dart
// ✅ GOOD: Three-tier params system
// 1. BLoC → UseCase (UseCaseParams)
context.read<TodoBloc>().add(
  AddTodoEvent('Buy milk'), // Just the string
);

// 2. UseCase
class AddTodoUseCase {
  Future<Result<void, AppError>> call(AddTodoUseCaseParams params) async {
    // Convert UseCaseParams → Domain Params
    return _repository.addTodo(AddTodoParams(title: params.title));
  }
}

class AddTodoUseCaseParams {
  final String title;
  AddTodoUseCaseParams({required this.title});
}
```

**Why It Matters:**
- Tight coupling between layers
- Cannot change domain without breaking presentation
- Harder to test

**How to Fix:**
1. Use three-tier params: UseCaseParams → Domain Params → Entity
2. UseCaseParams in use case file
3. Domain Params in domain/model/
4. See `/create-usecase` command

---

### ❌ Mistake 10: Skip Mapping Layers

**Wrong:**
```dart
// ❌ BAD: Repository returns Entity directly
@override
Future<Result<List<TodoEntity>, AppError>> getTodos() async {
  try {
    final entities = await _datasource.getTodos();
    return Result.success(entities); // ❌ Should map to domain model
  } catch (e) {
    return Result.failure(AppError.database('$e'));
  }
}
```

**Correct:**
```dart
// ✅ GOOD: Always map Entity → Domain
@override
Future<Result<List<Todo>, AppError>> getTodos() async {
  try {
    final entities = await _datasource.getTodos();
    return Result.success(entities.map((e) => e.toDomain()).toList());
  } catch (e) {
    return Result.failure(AppError.database('$e'));
  }
}
```

**Why It Matters:**
- Domain layer contaminated with infrastructure types
- Cannot swap database without changing domain
- Tight coupling

**How to Fix:**
1. Always map Entity → Domain in repository
2. Use extension methods from `/create-mapper`
3. Never expose Entity outside data layer

---

## Widget & UI Mistakes

### ❌ Mistake 11: Hardcoded Colors/Dimens/Strings

**Wrong:**
```dart
// ❌ BAD: Hardcoded values everywhere
Container(
  padding: const EdgeInsets.all(16.0),
  decoration: BoxDecoration(
    color: const Color(0xFF6200EE),
    borderRadius: BorderRadius.circular(8.0),
  ),
  child: const Text(
    'Add Todo',
    style: TextStyle(fontSize: 16, color: Colors.white),
  ),
)
```

**Correct:**
```dart
// ✅ GOOD: Centralized resources
Container(
  padding: const EdgeInsets.all(AppDimens.spacing16),
  decoration: BoxDecoration(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(AppDimens.radiusMedium),
  ),
  child: Text(
    AppStrings.addTodo,
    style: AppTextStyles.button.copyWith(color: AppColors.textOnPrimary),
  ),
)
```

**Why It Matters:**
- Cannot change theme easily
- Inconsistent spacing/colors
- Hard to maintain

**How to Fix:**
1. Create resources in `presentation/resources/`
2. Use `AppColors`, `AppDimens`, `AppStrings`, `AppIcons`
3. See [Architecture Guide](flutter_architecture.md#resources--design-system)

---

### ❌ Mistake 12: UI Models for Simple Display

**Wrong:**
```dart
// ❌ BAD: Creating UI model just to display data
class TodoUIModel {
  final String id;
  final String title;
  final bool isCompleted;

  TodoUIModel({required this.id, required this.title, required this.isCompleted});
}

// Then mapping domain → UI for no reason
final uiModels = todos.map((t) => TodoUIModel(
  id: t.id,
  title: t.title,
  isCompleted: t.isCompleted,
)).toList();
```

**Correct:**
```dart
// ✅ GOOD: Use domain model directly for simple display
// BLoC
emit(TodoLoaded(todos: todos)); // Just use List<Todo>

// Widget
ListView.builder(
  itemCount: state.todos.length,
  itemBuilder: (context, index) {
    final todo = state.todos[index]; // Use Todo directly
    return ListTile(
      title: Text(todo.title),
      leading: Checkbox(value: todo.isCompleted),
    );
  },
)
```

**Why It Matters:**
- Unnecessary mapping overhead
- More code to maintain
- No benefit

**When to Use UI Models:**
- Per-item state needed (selection, loading, expansion)
- UI-specific computed properties
- See [UI Models Skill](../.claude/skills/ui-models/Skill.md)

---

## Naming Convention Mistakes

### ❌ Mistake 13: Wrong File Naming

**Wrong:**
```dart
// ❌ BAD: PascalCase for files
GetTodosUseCase.dart
TodoBloc.dart
TodoEntity.dart
```

**Correct:**
```dart
// ✅ GOOD: snake_case for files
get_todos_use_case.dart
todo_bloc.dart
todo_entity.dart
```

**How to Fix:**
1. Always use snake_case for file names
2. Let `/create-*` commands generate correct names
3. See [Naming Skill](../.claude/skills/naming/Skill.md)

---

### ❌ Mistake 14: UseCaseParams in Separate File

**Wrong:**
```dart
// ❌ BAD: Separate file for UseCaseParams
// domain/model/add_todo_use_case_params.dart
class AddTodoUseCaseParams {
  final String title;
  AddTodoUseCaseParams({required this.title});
}
```

**Correct:**
```dart
// ✅ GOOD: UseCaseParams inside use case file
// domain/use_case/add_todo_use_case.dart
class AddTodoUseCase {
  // ...
}

// In same file
class AddTodoUseCaseParams {
  final String title;
  AddTodoUseCaseParams({required this.title});
}
```

**Why:**
- UseCaseParams are internal to the UseCase
- Domain Params go in domain/model/ (different!)
- See `/create-usecase` command

---

## Testing Mistakes

### ❌ Mistake 15: Not Mocking Dependencies

**Wrong:**
```dart
// ❌ BAD: Using real repository in UseCase test
test('should return todos', () async {
  final repository = TodoRepositoryImpl(getIt()); // ❌ Real implementation
  final useCase = GetTodosUseCase(repository);

  final result = await useCase.call();
  // ...
});
```

**Correct:**
```dart
// ✅ GOOD: Mock repository
class MockTodoRepository extends Mock implements TodoRepository {}

test('should return todos', () async {
  final repository = MockTodoRepository();
  when(() => repository.getTodos()).thenAnswer(
    (_) async => Result.success([mockTodo]),
  );

  final useCase = GetTodosUseCase(repository);
  final result = await useCase.call();

  expect(result.isSuccess(), true);
});
```

**Why It Matters:**
- Tests should be isolated
- Should not depend on database/network
- Faster tests

**How to Fix:**
1. Use mocktail or mockito
2. Mock all dependencies
3. Test each layer independently

---

## Related Documentation

- [CLAUDE.md](../CLAUDE.md) - Essential rules
- [Architecture Guide](flutter_architecture.md) - Patterns and theory
- [Commands Guide](commands_guide.md) - How to use commands
- [Git Workflow](git_workflow.md) - Commit guidelines

---

**Version:** 1.0
**Last Updated:** 2024
