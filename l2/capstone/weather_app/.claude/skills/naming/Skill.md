---
name: Naming Conventions
description: File and class naming patterns across all layers
version: 1.1.0
---

# Naming Conventions

Consistent naming across all layers for easy navigation.

## Domain Layer

| Item | Pattern | Example | Location |
|------|---------|---------|----------|
| **Model** | Singular, PascalCase | `Todo` | `domain/model/todo.dart` |
| **Params** | [Action] + "Params", PascalCase | `AddTodoParams` | `domain/model/add_todo_params.dart` |
| **Repository Interface** | [Model] + "Repository" | `TodoRepository` | `domain/repository/todo_repository.dart` |
| **UseCase** | [Action] + [Model] + "UseCase" | `GetTodosUseCase` | `domain/usecase/get_todos_usecase.dart` |

## Data Layer

| Item | Pattern | Example | Location |
|------|---------|---------|----------|
| **Entity** | [Model] + "Entity" | `TodoEntity` | `data/datasource/entity/todo_entity.dart` |
| **DataSource Interface** | [Model] + "DataSource" | `TodoDataSource` | `data/datasource/todo_datasource.dart` |
| **DataSource Impl** | [Model] + "DataSourceImpl" | `TodoDataSourceImpl` | `data/datasource/todo_datasource_impl.dart` |
| **Repository Impl** | [Model] + "RepositoryImpl" | `TodoRepositoryImpl` | `data/repository/todo_repository_impl.dart` |
| **Mapper** | [Model] + "Mapper" (extension) | `TodoMapper` | `data/datasource/entity/mappers/todo_mapper.dart` |
| **API Model** | [Model] + "ApiModel" | `TodoApiModel` | `data/datasource/model/todo_api_model.dart` |

## Presentation Layer

| Item | Pattern | Example | Location |
|------|---------|---------|----------|
| **State** | [Model] + "State" (sealed) | `TodoState` | `presentation/bloc/todo_state.dart` |
| **Event** | [Action] + [Model] + "Event" | `AddTodoEvent` | `presentation/bloc/todo_event.dart` |
| **BLoC** | [Model] + "Bloc" | `TodoBloc` | `presentation/bloc/todo_bloc.dart` |
| **UI Model** | [Model] + "UIModel" | `TodoUIModel` | `presentation/bloc/todo_ui_model.dart` |
| **UI Mapper** | [Model] + "UIMapper" (extension) | `TodoUIMapper` | `presentation/bloc/mappers/todo_ui_mapper.dart` |
| **Page** | [Model] + "Page" | `TodoPage` | `presentation/page/todo_page.dart` |
| **Widget** | [Purpose] + "Widget" or just [Purpose] | `TodoItem`, `PrimaryButton` | `presentation/widgets/todo_item.dart` |

## UseCase Params Naming

```dart
// ❌ Wrong - UseCaseParams in domain/model/
// domain/model/add_todo_params.dart
class AddTodoParams { }

// ✅ Correct - UseCaseParams in use case file
// domain/usecase/add_todo_usecase.dart
class AddTodoUseCase {
  // ...
}

class AddTodoUseCaseParams {  // Keep in same file
  final String title;
  AddTodoUseCaseParams({required this.title});
}
```

## File Naming

| Pattern | Example |
|---------|---------|
| Snake case for files | `todo_bloc.dart`, `add_todo_usecase.dart` |
| Snake case for folders | `presentation/`, `data/datasource/` |
| PascalCase for classes | `class TodoBloc` |
| camelCase for variables | `final String title` |
| SCREAMING_SNAKE_CASE for constants | `const String API_ENDPOINT = 'https://...'` |

## Complete Example

```
lib/
├── domain/
│   ├── model/
│   │   ├── todo.dart              # Domain model (singular)
│   │   └── add_todo_params.dart   # Domain params
│   ├── repository/
│   │   └── todo_repository.dart   # Interface
│   └── usecase/
│       ├── get_todos_usecase.dart # GetTodosUseCase + GetTodosUseCaseParams
│       └── add_todo_usecase.dart  # AddTodoUseCase + AddTodoUseCaseParams
│
├── data/
│   ├── datasource/
│   │   ├── entity/
│   │   │   ├── todo_entity.dart
│   │   │   └── mappers/
│   │   │       └── todo_mapper.dart
│   │   ├── model/
│   │   │   └── todo_api_model.dart
│   │   ├── todo_datasource.dart
│   │   └── todo_datasource_impl.dart
│   └── repository/
│       └── todo_repository_impl.dart
│
└── presentation/
    ├── bloc/
    │   ├── mappers/
    │   │   └── todo_ui_mapper.dart
    │   ├── todo_bloc.dart
    │   ├── todo_event.dart
    │   ├── todo_state.dart
    │   └── todo_ui_model.dart
    ├── page/
    │   └── todo_page.dart
    └── widgets/
        ├── todo_item.dart
        └── primary_button.dart
```

## Checklist

- ✅ Domain models singular: `Todo` not `Todos`
- ✅ Repository singular: `TodoRepository` not `TodosRepository`
- ✅ Files snake_case: `todo_bloc.dart`
- ✅ Classes PascalCase: `class TodoBloc`
- ✅ UseCaseParams in use case file
- ✅ Domain Params in `model/` folder
- ✅ Entities end with `Entity`
- ✅ Mappers as extensions
