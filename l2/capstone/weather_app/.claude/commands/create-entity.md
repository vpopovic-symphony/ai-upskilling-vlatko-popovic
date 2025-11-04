---
name: Entity Pattern
description: Isar data models with proper annotations
version: 1.2.0
accepts_arguments: true
arguments:
  - name: entity_name
    description: Name of the Entity to create (e.g., TodoEntity, UserEntity)
    required: false
    type: string
---

# Entity Pattern

Local storage models using Isar ORM with 4-layer separation.

## Command Usage

```
/create-entity TodoEntity
/create-entity UserEntity
/create-entity ProductEntity
```

**Without argument:** `/create-entity` → Claude will prompt for the Entity name

**Auto-generated files:**
- `data/datasource/entity/[snake_case_name]_entity.dart` (with @collection annotations)
- `domain/model/[snake_case_name].dart` (domain layer model)
- Mappers for Entity → Domain conversion

## Complete Entity Example

```dart
// data/datasource/entity/todo_entity.dart
import 'package:isar/isar.dart';

part 'todo_entity.g.dart'; // Generated file

@collection
class TodoEntity {
  Id? id;

  @Index()
  late String title;

  late bool isCompleted;

  late DateTime createdAt;

  TodoEntity({
    this.id,
    required this.title,
    required this.isCompleted,
    required this.createdAt,
  });
}
```

## 4-Layer Model Separation

**Layer 1: Domain Model** (Pure Dart, no DB annotations)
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
```

**Layer 2: Entity** (Isar model, DB storage)
```dart
// data/datasource/entity/todo_entity.dart
@collection
class TodoEntity {
  Id? id;
  late String title;
  late bool isCompleted;
  late DateTime createdAt;
}
```

**Layer 3: API Model** (Optional, for remote data)
```dart
// data/datasource/model/todo_api_model.dart
class TodoApiModel {
  final String id;
  final String title;
  final bool completed;
  final String createdAt;

  TodoApiModel({
    required this.id,
    required this.title,
    required this.completed,
    required this.createdAt,
  });

  factory TodoApiModel.fromJson(Map<String, dynamic> json) {
    return TodoApiModel(
      id: json['id'],
      title: json['title'],
      completed: json['completed'],
      createdAt: json['created_at'],
    );
  }
}
```

**Layer 4: UI Model** (Optional, for per-item state)
```dart
// presentation/bloc/todo_ui_model.dart
class TodoUIModel {
  final String id;
  final String title;
  final bool isCompleted;
  final bool isSelected; // ← per-item state
  final bool isLoading;

  TodoUIModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.isSelected = false,
    this.isLoading = false,
  });

  TodoUIModel copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    bool? isSelected,
    bool? isLoading,
  }) {
    return TodoUIModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSelected: isSelected ?? this.isSelected,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
```

## Mappers Between Layers

```dart
// data/datasource/entity/mappers/todo_entity_mapper.dart
extension TodoEntityMapper on TodoEntity {
  Todo toDomain() {
    return Todo(
      id: id.toString(),
      title: title,
      isCompleted: isCompleted,
      createdAt: createdAt,
    );
  }
}

// presentation/bloc/mappers/todo_ui_mapper.dart
extension TodoUIMapper on Todo {
  TodoUIModel toUIModel() {
    return TodoUIModel(
      id: id,
      title: title,
      isCompleted: isCompleted,
    );
  }
}
```

## Setup Isar

```dart
// main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Isar
  final isar = await Isar.open([TodoEntitySchema]);

  // Register in DI
  getIt.registerSingleton<Isar>(isar);

  await setupDependencies();
  runApp(const MyApp());
}
```

## Checklist

- ✅ Entity has @collection annotation
- ✅ Id field: `Id? id;` (nullable for auto-increment)
- ✅ Indexes on frequently searched fields: `@Index()`
- ✅ 4 layers: Domain → Entity → API Model → UI Model
- ✅ Keep mappers separate per layer
- ✅ Domain model has no Isar imports
- ✅ Build runner: `dart run build_runner build`
