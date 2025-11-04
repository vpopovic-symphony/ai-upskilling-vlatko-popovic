---
name: Mappers (Extension Methods)
description: Transform data between layers using extensions
version: 1.2.0
accepts_arguments: true
arguments:
  - name: entity_name
    description: Name of the Entity/Model to create mappers for (e.g., TodoEntity, UserEntity)
    required: false
    type: string
---

# Mappers with Extensions

Use extension methods for clean, layer-specific data transformations.

## Command Usage

```
/create-mapper TodoEntity
/create-mapper TodoUI
/create-mapper TodoApi
```

**Without argument:** `/create-mapper` → Claude will prompt for the mapper context

**Auto-generated files:**
- `data/datasource/entity/mappers/[snake_case_name]_mapper.dart` (Entity mappers)
- `presentation/bloc/mappers/[snake_case_name]_ui_mapper.dart` (UI mappers)
- `data/datasource/model/mappers/[snake_case_name]_api_mapper.dart` (API mappers)

## Mapping Boundaries

```
Presentation ────────────────────────────────┐
                                             │
BLoC → UI Model / Domain Model               │
                                             │
Domain ──────────────────────────────────────┤
                                             │
UseCase → Repository (Domain Params)         │
                                             │
Data ────────────────────────────────────────┤
                                             │
Entity → Domain Model                        │
API Model → Entity                           │
```

## Entity → Domain Mapper

```dart
// data/datasource/entity/mappers/todo_mapper.dart
extension TodoMapper on TodoEntity {
  /// Convert local entity to domain model
  Todo toDomain() {
    return Todo(
      id: id.toString(),
      title: title,
      isCompleted: isCompleted,
      createdAt: createdAt,
    );
  }
}

extension TodoListMapper on List<TodoEntity> {
  List<Todo> toDomainList() => map((e) => e.toDomain()).toList();
}
```

## API Model → Entity Mapper

```dart
// data/datasource/model/mappers/todo_api_mapper.dart
extension TodoApiMapper on TodoApiModel {
  /// Convert API response to local entity
  TodoEntity toEntity() {
    return TodoEntity(
      id: null, // Will be auto-generated
      title: title,
      isCompleted: completed,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
```

## Domain → UI Model Mapper

```dart
// presentation/bloc/mappers/todo_ui_mapper.dart
extension TodoUIMapper on Todo {
  /// Convert domain model to UI model for display
  TodoUIModel toUIModel({bool isSelected = false}) {
    return TodoUIModel(
      id: id,
      title: title,
      isCompleted: isCompleted,
      isSelected: isSelected,
      isLoading: false,
    );
  }
}

extension TodoListUIMapper on List<Todo> {
  List<TodoUIModel> toUIModelList() {
    return map((e) => e.toUIModel()).toList();
  }
}
```

## Usage in Repository

```dart
// data/repository/todo_repository_impl.dart
@override
Future<Result<List<Todo>, AppError>> getTodos() async {
  try {
    final entities = await _datasource.getTodos();
    // Mapper applied here
    return Result.success(entities.map((e) => e.toDomain()).toList());
  } catch (e) {
    return Result.failure(AppError.database('$e'));
  }
}
```

## Usage in BLoC

```dart
// presentation/bloc/todo_bloc.dart
Future<void> _onGetTodos(GetTodosEvent event, Emitter<TodoState> emit) async {
  emit(TodoLoading());

  final result = await _getTodosUseCase.call();

  result.fold(
    onSuccess: (todos) {
      // Mapper applied here
      final uiModels = todos.map((t) => t.toUIModel()).toList();
      emit(TodoLoaded(todos: uiModels));
    },
    onFailure: (error) => emit(TodoError(error.message)),
  );
}
```

## Mapper Naming Convention

| Mapper Type | Method Name | From | To | Location |
|-------------|------------|------|----|----|
| Entity → Domain | `toDomain()` | TodoEntity | Todo | `data/.../mappers/` |
| Domain → UI | `toUIModel()` | Todo | TodoUIModel | `presentation/bloc/mappers/` |
| API → Entity | `toEntity()` | TodoApiModel | TodoEntity | `data/.../mappers/` |
| Domain Params → Entity | (in Repository) | AddTodoParams | TodoEntity | (inline) |

## Checklist

- ✅ Always use extension methods, not class methods
- ✅ Data layer mappers: Entity → Domain
- ✅ Presentation layer mappers: Domain → UI Model
- ✅ API layer mappers: API Model → Entity
- ✅ Keep mappers separate per layer
- ✅ Use consistent naming: `to[TargetType]()`
- ✅ Mappers only transform data, no business logic
