---
name: Setup Clean Architecture
description: Initialize Clean Architecture structure in a Flutter project with proper layer separation.
version: 1.0.0
---

# Setup Clean Architecture

Initialize Clean Architecture structure in a Flutter project with proper layer separation.

## Purpose

Create the complete folder structure, base files, and dependencies for a Clean Architecture Flutter app following the 3-layer model (Domain → Data → Presentation) with Core utilities for shared functionality.

## User Configuration

**ALWAYS ask the user these questions first:**

1. **Include local datasource/Isar?** (yes/no)
   - If yes: Add `data/datasource/local/` structure, Isar dependencies, entity generation
   - If no: Skip local storage setup (only remote)

2. **Include example feature?** (yes/no)
   - If yes: Generate a "Todo" example feature across all layers
   - If no: Create empty folder structure only

3. **Project name** (for imports)
   - Extract from pubspec.yaml if exists
   - Ask user if not found

## Folder Structure to Create

```
lib/
├── core/
│   ├── error/
│   │   └── app_error.dart
│   ├── util/
│   │   └── result.dart
│   └── di/
│       └── injection.dart
├── domain/
│   ├── model/
│   ├── repository/
│   └── use_case/
├── data/
│   ├── datasource/
│   │   ├── entity/          # Isar entities
│   │   │   └── mappers/     # Extension mappers (Entity ↔ Domain)
│   │   ├── local/           # LocalDataSource interface & impl (if user selected)
│   │   └── remote/          # RemoteDataSource interface & impl
│   └── repository/
└── presentation/
    ├── feature/[feature]/   # [feature] = placeholder (e.g., todo, user, settings)
    │   ├── bloc/            # BLoC, Events, States
    │   ├── page/            # Pages/Screens
    │   └── widgets/         # Feature-specific widgets
    └── resources/
        ├── colors/
        │   └── app_colors.dart
        ├── dimens/
        │   └── app_dimens.dart
        ├── icons/
        │   └── app_icons.dart
        ├── strings/
        │   └── app_strings.dart
        └── typography/
            └── text_styles.dart
```

## Base Files to Generate

### 1. core/error/app_error.dart

```dart
/// Base error class for application errors
abstract class AppError {
  final String message;
  final String? code;

  const AppError({
    required this.message,
    this.code,
  });

  @override
  String toString() => 'AppError{message: $message, code: $code}';
}

/// Network-related errors
class NetworkError extends AppError {
  const NetworkError({
    required super.message,
    super.code,
  });
}

/// Server-related errors
class ServerError extends AppError {
  final int? statusCode;

  const ServerError({
    required super.message,
    super.code,
    this.statusCode,
  });
}

/// Local storage errors
class StorageError extends AppError {
  const StorageError({
    required super.message,
    super.code,
  });
}

/// Validation errors
class ValidationError extends AppError {
  const ValidationError({
    required super.message,
    super.code,
  });
}

/// Unknown/unexpected errors
class UnknownError extends AppError {
  const UnknownError({
    required super.message,
    super.code,
  });
}
```

### 2. core/util/result.dart

```dart
/// Result type for error handling
/// Success = successful result type
/// Failure = error type (usually AppError)
sealed class Result<Success, Failure> {
  const Result();
}

/// Success case
class Success<S, F> extends Result<S, F> {
  final S value;
  const Success(this.value);
}

/// Failure case
class Failure<S, F> extends Result<S, F> {
  final F error;
  const Failure(this.error);
}

/// Extensions for Result
extension ResultExtensions<S, F> on Result<S, F> {
  /// Fold the result into a single value
  T fold<T>({
    required T Function(S success) onSuccess,
    required T Function(F failure) onFailure,
  }) {
    return switch (this) {
      Success(value: final value) => onSuccess(value),
      Failure(error: final error) => onFailure(error),
    };
  }

  /// Map the success value
  Result<T, F> map<T>(T Function(S) transform) {
    return switch (this) {
      Success(value: final value) => Success(transform(value)),
      Failure(error: final error) => Failure(error),
    };
  }

  /// FlatMap for chaining Results
  Result<T, F> flatMap<T>(Result<T, F> Function(S) transform) {
    return switch (this) {
      Success(value: final value) => transform(value),
      Failure(error: final error) => Failure(error),
    };
  }

  /// Check if result is success
  bool isSuccess() => this is Success<S, F>;

  /// Check if result is failure
  bool isFailure() => this is Failure<S, F>;

  /// Get success value or null
  S? getOrNull() {
    return switch (this) {
      Success(value: final value) => value,
      Failure() => null,
    };
  }

  /// Get success value or default
  S getOrDefault(S defaultValue) {
    return switch (this) {
      Success(value: final value) => value,
      Failure() => defaultValue,
    };
  }
}
```

### 3. core/di/injection.dart

```dart
import 'package:get_it/get_it.dart';
// Uncomment if using local datasource:
// import 'package:isar/isar.dart';
// import 'package:path_provider/path_provider.dart';

final getIt = GetIt.instance;

/// Initialize dependency injection
/// Call this before runApp()
Future<void> setupDI() async {
  // Register Isar (if local datasource selected)
  // getIt.registerSingletonAsync<Isar>(
  //   () async {
  //     final dir = await getApplicationDocumentsDirectory();
  //     return await Isar.open(
  //       [TodoEntitySchema], // Add your entity schemas here
  //       directory: dir.path,
  //     );
  //   },
  // );

  // Register Local DataSource (if user selected)
  // getIt.registerSingletonAsync<TodoLocalDataSource>(
  //   () async => TodoLocalDataSourceImpl(getIt<Isar>()),
  //   dependsOn: [Isar],
  // );

  // Register Remote DataSource
  // getIt.registerLazySingleton<TodoRemoteDataSource>(
  //   () => TodoRemoteDataSourceImpl(),
  // );

  // Register Repositories (Singleton with dependencies)
  // Note: Adjust constructor parameters based on your setup (local+remote or remote-only)
  // getIt.registerSingletonWithDependencies<TodoRepository>(
  //   () => TodoRepositoryImpl(
  //     localDataSource: getIt<TodoLocalDataSource>(),
  //     remoteDataSource: getIt<TodoRemoteDataSource>(),
  //   ),
  //   dependsOn: [TodoLocalDataSource], // Remote is lazy-loaded, no async wait needed
  // );

  // Register UseCases (Factory - prevents state sharing)
  // getIt.registerFactory<GetTodosUseCase>(
  //   () => GetTodosUseCase(getIt<TodoRepository>()),
  // );

  // Register BLoCs (Factory - one per screen)
  // getIt.registerFactory<TodoBloc>(
  //   () => TodoBloc(
  //     getTodosUseCase: getIt<GetTodosUseCase>(),
  //   ),
  // );

  // Wait for all async dependencies to be ready
  await getIt.allReady();
}
```

### 4. presentation/resources/colors/app_colors.dart

```dart
import 'package:flutter/material.dart';

/// Centralized color definitions
/// NEVER hardcode colors in widgets - always reference these
abstract class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF6200EE);
  static const Color primaryVariant = Color(0xFF3700B3);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color secondaryVariant = Color(0xFF018786);

  // Background colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);

  // Text colors
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textHint = Color(0xFF999999);

  // Status colors
  static const Color error = Color(0xFFB00020);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // UI element colors
  static const Color divider = Color(0xFFE0E0E0);
  static const Color border = Color(0xFFCCCCCC);
  static const Color disabled = Color(0xFFBDBDBD);
}
```

### 5. presentation/resources/dimens/app_dimens.dart

```dart
/// Centralized dimension definitions
/// NEVER hardcode sizes in widgets - always reference these
abstract class AppDimens {
  // Spacing scale (8pt grid)
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;
  static const double spacing64 = 64.0;

  // Border radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 16.0;
  static const double radiusRound = 999.0;

  // Icon sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconExtraLarge = 48.0;

  // Button heights
  static const double buttonHeightSmall = 32.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;

  // Elevation
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
}
```

### 6. presentation/resources/icons/app_icons.dart

```dart
import 'package:flutter/material.dart';

/// Centralized icon definitions
/// NEVER hardcode icons in widgets - always reference these
abstract class AppIcons {
  // Navigation
  static const IconData home = Icons.home;
  static const IconData back = Icons.arrow_back;
  static const IconData menu = Icons.menu;
  static const IconData close = Icons.close;

  // Actions
  static const IconData add = Icons.add;
  static const IconData edit = Icons.edit;
  static const IconData delete = Icons.delete;
  static const IconData save = Icons.save;
  static const IconData cancel = Icons.cancel;
  static const IconData check = Icons.check;
  static const IconData search = Icons.search;

  // Status
  static const IconData error = Icons.error;
  static const IconData warning = Icons.warning;
  static const IconData info = Icons.info;
  static const IconData success = Icons.check_circle;

  // Arrows
  static const IconData arrowForward = Icons.arrow_forward;
  static const IconData arrowDown = Icons.arrow_downward;
  static const IconData arrowUp = Icons.arrow_upward;

  // More
  static const IconData more = Icons.more_vert;
  static const IconData settings = Icons.settings;
}
```

### 7. presentation/resources/strings/app_strings.dart

```dart
/// Centralized string definitions
/// NEVER hardcode strings in widgets - always reference these
/// TODO: Consider using intl package for internationalization
abstract class AppStrings {
  // Common
  static const String appName = 'App Name';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String search = 'Search';

  // Errors
  static const String errorGeneric = 'Something went wrong';
  static const String errorNetwork = 'Network error. Please check your connection.';
  static const String errorServer = 'Server error. Please try again later.';
  static const String errorNotFound = 'Not found';

  // Empty states
  static const String emptyListMessage = 'No items found';

  // Validation
  static const String validationRequired = 'This field is required';
}
```

### 8. presentation/resources/typography/text_styles.dart

```dart
import 'package:flutter/material.dart';
import '../colors/app_colors.dart';

/// Centralized text style definitions
/// NEVER hardcode text styles in widgets - always reference these
abstract class AppTextStyles {
  // Headings
  static const TextStyle heading1 = TextStyle(
    fontSize: 32.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    height: 1.33,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // Body text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    height: 1.43,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.33,
  );

  // Captions
  static const TextStyle caption = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    height: 1.33,
  );

  // Buttons
  static const TextStyle button = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.0,
    letterSpacing: 0.5,
  );
}
```

## Dependencies to Add (pubspec.yaml)

### Always Add:
```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_bloc: ^8.1.3

  # Dependency Injection
  get_it: ^7.6.4

  # Navigation
  go_router: ^12.1.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
```

### If User Selected Local Datasource:
```yaml
dependencies:
  # Local Database
  isar: ^3.1.0+1
  isar_flutter_libs: ^3.1.0+1
  path_provider: ^2.1.1

dev_dependencies:
  build_runner: ^2.4.6
  isar_generator: ^3.1.0+1
```

## Architecture Layer Explanation

### Domain vs Data Models

**Domain Models** (`domain/model/`):
- Pure Dart business models
- No external dependencies (no Flutter, no Isar, no JSON)
- Represent business logic entities
- Example: `Todo` class with business rules

**Data Entities** (`data/datasource/entity/`):
- Database schemas (Isar annotations) or API DTOs
- External dependencies allowed (Isar, json_annotation)
- Represent data storage/transfer structure
- Example: `TodoEntity` with Isar annotations

**Mappers** (`data/datasource/entity/mappers/`):
- Extension methods to convert between layers
- Entity → Domain (from database/API to business logic)
- Domain → Entity (from business logic to database/API)
- Located in data layer, never in domain

**Interfaces vs Implementations:**
- **Repositories**: Interface in `domain/repository/`, implementation in `data/repository/` with `_impl` suffix
  - Allows domain to define contracts without depending on data layer
- **DataSources**: Interface and implementation in same file within `data/datasource/`
  - Implementation detail of data layer, not exposed to domain

---

## Example Feature (Optional)

If user selects "Include example feature", generate a "Todo" feature across all layers:

### Domain Layer:
- `domain/model/todo.dart` - Pure business model
- `domain/repository/todo_repository.dart` - Repository interface
- `domain/use_case/get_todos_use_case.dart` - Business logic

### Data Layer:
- `data/datasource/entity/todo_entity.dart` - Isar entity with annotations
- `data/datasource/entity/mappers/todo_entity_mapper.dart` - Extension mappers:
  ```dart
  extension TodoEntityMapper on TodoEntity {
    Todo toDomain() => Todo(...);
  }

  extension TodoDomainMapper on Todo {
    TodoEntity toEntity() => TodoEntity(...);
  }
  ```
- `data/datasource/local/todo_local_datasource.dart` - Local database interface & impl (if user selected local)
- `data/datasource/remote/todo_remote_datasource.dart` - Remote API interface & impl
- `data/repository/todo_repository_impl.dart` - Repository implementation (interface is in domain/repository/)

### Presentation Layer:
- `presentation/feature/todo/bloc/todo_event.dart`
- `presentation/feature/todo/bloc/todo_state.dart`
- `presentation/feature/todo/bloc/todo_bloc.dart`
- `presentation/feature/todo/page/todo_list_page.dart`

### DI Registration:
Update `core/di/injection.dart` with all Todo dependencies

## Execution Steps

1. **Ask user questions** (local datasource, example feature, project name)

2. **Check existing structure**
   - Use `ls lib/` to see what exists
   - Skip creating existing folders/files

3. **Create folder structure**
   - Use `mkdir -p` for all directories
   - Include `data/datasource/local/` only if user selected local

4. **Generate base files** in order:
   - core/error/app_error.dart
   - core/util/result.dart
   - core/di/injection.dart
   - All presentation/resources/ files

5. **Update pubspec.yaml**
   - Add dependencies based on user choices
   - Run `flutter pub get`

6. **Generate example feature** (if user selected)
   - Follow the feature generation pattern (domain → data → DI → presentation)
   - Reference `/create-feature` command as implementation guide
   - Generate in order:
     1. Domain models (business entities)
     2. Repository interfaces (domain/repository/)
     3. UseCases (business logic)
     4. Data entities (data/datasource/entity/)
     5. Mappers (data/datasource/entity/mappers/)
     6. DataSources (data/datasource/local/ and remote/)
     7. Repository implementations (data/repository/)
     8. BLoCs (presentation/feature/[feature]/bloc/)
     9. Pages (presentation/feature/[feature]/page/)

7. **Update main.dart** to call `setupDI()`
   ```dart
   Future<void> main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await setupDI();
     runApp(const MyApp());
   }
   ```

8. **Generate README section** explaining the architecture

## Success Criteria

✅ All folders created
✅ All base files generated
✅ pubspec.yaml updated with correct dependencies
✅ `flutter pub get` runs successfully
✅ `flutter analyze` shows no errors
✅ Example feature compiles and runs without errors (if included)
✅ DI initialized in main.dart

## Naming Conventions

**Folder names:**
- Use lowercase with underscores: `datasource/`, `use_case/`, `local/`, `remote/`
- Note: Folder `use_case/` contains classes with `UseCase` suffix (no underscore in class name)

**Class names:**
- Use PascalCase: `TodoLocalDataSource`, `TodoRepository`, `GetTodosUseCase`
- Follow suffix patterns: `*DataSource`, `*Repository`, `*UseCase`, `*Bloc`, `*Entity`

**File names:**
- Use snake_case: `todo_local_datasource.dart`, `get_todos_use_case.dart`
- Match the main class name: `TodoBloc` → `todo_bloc.dart`, `GetTodosUseCase` → `get_todos_use_case.dart`

---

## Notes

- Always check for existing files before creating
- Use project name from pubspec.yaml for cross-feature imports
- Relative imports are acceptable within `presentation/resources/` (tightly coupled files)
- Include README section explaining the architecture
- If local datasource selected, remind user to run `flutter pub run build_runner build`
- Follow all naming conventions from [Naming Skill](.claude/skills/naming/Skill.md)
- Ensure domain layer is pure Dart (no Flutter, no data layer, no presentation layer imports)
- DataSources: Use `registerSingletonAsync` (local with Isar) or `registerLazySingleton` (remote API)
- Repositories: Use `registerSingletonWithDependencies` to manage async datasource dependencies
- UseCases and BLoCs: Always use `registerFactory` to prevent state leaks
