---
name: Dependency Injection
description: GetIt setup with Singleton vs Factory registration
version: 1.1.0
---

# Dependency Injection with GetIt

## Registration Rules

| Component | Scope | Reason |
|-----------|-------|--------|
| **DataSource** | `registerSingletonAsync` | Single DB connection, initialize async |
| **Repository** | `registerSingletonWithDependencies` | Single instance, reusable |
| **UseCase** | `registerFactory` | New instance per request (prevents state leaks) |
| **BLoC** | `registerFactory` | New instance per screen |

## Complete Setup

```dart
// di/service_locator.dart
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // 1. DataSource - Singleton with async init
  getIt.registerSingletonAsync<Isar>(
    () async => Isar.open([TodoEntitySchema]),
  );

  getIt.registerSingletonAsync<TodoLocalDataSource>(
    () async => TodoLocalDataSourceImpl(isar: getIt<Isar>()),
  );

  // 2. Repository - Singleton with dependencies
  getIt.registerSingletonWithDependencies<TodoRepository>(
    () => TodoRepositoryImpl(datasource: getIt<TodoLocalDataSource>()),
    dependsOn: [TodoLocalDataSource],
  );

  // 3. UseCases - Factory (one per invocation)
  getIt.registerFactory(() => GetTodosUseCase(getIt<TodoRepository>()));
  getIt.registerFactory(() => AddTodoUseCase(getIt<TodoRepository>()));
  getIt.registerFactory(() => DeleteTodoUseCase(getIt<TodoRepository>()));

  // 4. BLoCs - Factory (one per screen)
  getIt.registerFactory<TodoBloc>(
    () => TodoBloc(
      getIt<GetTodosUseCase>(),
      getIt<AddTodoUseCase>(),
      getIt<DeleteTodoUseCase>(),
    ),
  );

  // Ensure async initialization is complete
  await getIt.allReady();
}
```

## In main.dart

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupDependencies();

  runApp(const MyApp());
}
```

## Usage in Widgets

```dart
// Get BLoC from service locator
BlocProvider(
  create: (context) => getIt<TodoBloc>()..add(GetTodosEvent()),
  child: const TodoPage(),
)

// Or inside widget
ElevatedButton(
  onPressed: () => context.read<TodoBloc>().add(GetTodosEvent()),
  child: const Text('Refresh'),
)
```

## Why Factory for UseCases?

```dart
// ❌ Singleton (WRONG - state leaks between calls)
getIt.registerSingleton<GetTodosUseCase>(...);

// ✅ Factory (CORRECT - fresh instance each time)
getIt.registerFactory<GetTodosUseCase>(...);
```

Singleton UseCase = same instance reused = state could leak between calls
Factory UseCase = new instance each time = clean state every call

## Why Factory for BLoCs?

```dart
// ❌ Singleton (WRONG - same BLoC shared across screens)
getIt.registerSingleton<TodoBloc>(...);

// ✅ Factory (CORRECT - each screen gets fresh BLoC)
getIt.registerFactory<TodoBloc>(...);
```

Singleton BLoC = state shared across multiple screens = bugs
Factory BLoC = new instance per screen = clean state per screen

## Checklist

- ✅ Call `await getIt.allReady()` before `runApp()`
- ✅ Register DataSources as `registerSingletonAsync`
- ✅ Register Repositories as `registerSingletonWithDependencies`
- ✅ Register UseCases as `registerFactory` (critical!)
- ✅ Register BLoCs as `registerFactory`
- ✅ Use `dependsOn` for dependency ordering
- ✅ Use `getIt<T>()` to retrieve instances
