# Module-Based Dependency Injection

Organize dependency injection by feature modules for better scalability and maintainability in large Flutter applications.

> **Quick Reference:** See [CLAUDE.md](../CLAUDE.md) for essential rules
> **Setup Guide:** See `/setup-di` for basic DI patterns

---

## Table of Contents
1. [Why Module-Based DI](#why-module-based-di)
2. [Module Structure](#module-structure)
3. [Implementation](#implementation)
4. [Testing with Modules](#testing-with-modules)
5. [Best Practices](#best-practices)

---

## Why Module-Based DI

### Problems with Single service_locator.dart

**As app grows:**
- ❌ Single file becomes 500+ lines
- ❌ Hard to find specific registrations
- ❌ Merge conflicts in team development
- ❌ Difficult to test individual features
- ❌ Unclear dependencies between features

**With modules:**
- ✅ Each feature owns its DI setup
- ✅ Easy to find and modify registrations
- ✅ Fewer merge conflicts
- ✅ Isolated feature testing
- ✅ Clear dependency boundaries

---

## Module Structure

### Project Organization

```
lib/
├── core/
│   └── di/
│       ├── service_locator.dart        # Main coordinator
│       ├── modules/
│       │   ├── core_module.dart        # Core dependencies (Dio, Isar, etc.)
│       │   └── network_module.dart     # Network-specific setup
│       └── test/
│           └── test_di.dart            # Test DI setup
│
├── features/
│   ├── todo/
│   │   ├── di/
│   │   │   └── todo_module.dart        # Todo feature DI
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   │
│   ├── user/
│   │   ├── di/
│   │   │   └── user_module.dart        # User feature DI
│   │   ├── domain/
│   │   ├── data/
│   │   └── presentation/
│   │
│   └── settings/
│       ├── di/
│       │   └── settings_module.dart    # Settings feature DI
│       ├── domain/
│       ├── data/
│       └── presentation/
```

---

## Implementation

### Core Module

```dart
// core/di/modules/core_module.dart
import 'package:get_it/get_it.dart';
import 'package:isar/isar.dart';

class CoreModule {
  static Future<void> register(GetIt getIt) async {
    // Database
    getIt.registerSingletonAsync<Isar>(
      () async {
        final isar = await Isar.open([
          TodoEntitySchema,
          UserEntitySchema,
        ]);
        return isar;
      },
    );

    // Shared Preferences
    getIt.registerSingletonAsync<SharedPreferences>(
      () async => SharedPreferences.getInstance(),
    );

    // Secure Storage
    getIt.registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    );

    await getIt.isReady<Isar>();
    await getIt.isReady<SharedPreferences>();
  }
}
```

### Network Module

```dart
// core/di/modules/network_module.dart
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';

class NetworkModule {
  static void register(GetIt getIt) {
    // Dio Client
    getIt.registerLazySingleton<Dio>(() {
      final dio = Dio(
        BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      // Add interceptors
      dio.interceptors.addAll([
        AuthInterceptor(getIt()),
        LoggingInterceptor(),
      ]);

      return dio;
    });

    // Token Storage
    getIt.registerLazySingleton<TokenStorage>(
      () => TokenStorageImpl(getIt<FlutterSecureStorage>()),
    );
  }
}
```

### Feature Module (Todo)

```dart
// features/todo/di/todo_module.dart
import 'package:get_it/get_it.dart';

class TodoModule {
  static Future<void> register(GetIt getIt) async {
    // Data Sources
    getIt.registerSingletonAsync<TodoLocalDataSource>(
      () async => TodoLocalDataSourceImpl(getIt<Isar>()),
      dependsOn: [Isar],
    );

    getIt.registerLazySingleton<TodoRemoteDataSource>(
      () => TodoRemoteDataSourceImpl(
        TodoApi(getIt<Dio>()),
      ),
    );

    // Repository
    getIt.registerSingletonWithDependencies<TodoRepository>(
      () => TodoRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
      dependsOn: [TodoLocalDataSource],
    );

    // Use Cases (Factory)
    getIt.registerFactory<GetTodosUseCase>(
      () => GetTodosUseCase(getIt()),
    );

    getIt.registerFactory<GetTodoByIdUseCase>(
      () => GetTodoByIdUseCase(getIt()),
    );

    getIt.registerFactory<AddTodoUseCase>(
      () => AddTodoUseCase(getIt()),
    );

    getIt.registerFactory<UpdateTodoUseCase>(
      () => UpdateTodoUseCase(getIt()),
    );

    getIt.registerFactory<DeleteTodoUseCase>(
      () => DeleteTodoUseCase(getIt()),
    );

    // BLoC (Factory)
    getIt.registerFactory<TodoBloc>(
      () => TodoBloc(
        getTodosUseCase: getIt(),
        getTodoByIdUseCase: getIt(),
        addTodoUseCase: getIt(),
        updateTodoUseCase: getIt(),
        deleteTodoUseCase: getIt(),
      ),
    );

    await getIt.isReady<TodoRepository>();
  }
}
```

### Feature Module (User)

```dart
// features/user/di/user_module.dart
import 'package:get_it/get_it.dart';

class UserModule {
  static Future<void> register(GetIt getIt) async {
    // Data Sources
    getIt.registerSingletonAsync<UserLocalDataSource>(
      () async => UserLocalDataSourceImpl(getIt<Isar>()),
      dependsOn: [Isar],
    );

    getIt.registerLazySingleton<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(
        UserApi(getIt<Dio>()),
      ),
    );

    // Repository
    getIt.registerSingletonWithDependencies<UserRepository>(
      () => UserRepositoryImpl(
        localDataSource: getIt(),
        remoteDataSource: getIt(),
      ),
      dependsOn: [UserLocalDataSource],
    );

    // Use Cases (Factory)
    getIt.registerFactory<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(getIt()),
    );

    getIt.registerFactory<UpdateUserProfileUseCase>(
      () => UpdateUserProfileUseCase(getIt()),
    );

    getIt.registerFactory<LoginUseCase>(
      () => LoginUseCase(getIt()),
    );

    getIt.registerFactory<LogoutUseCase>(
      () => LogoutUseCase(getIt()),
    );

    // BLoC (Factory)
    getIt.registerFactory<UserProfileBloc>(
      () => UserProfileBloc(
        getCurrentUserUseCase: getIt(),
        updateUserProfileUseCase: getIt(),
      ),
    );

    getIt.registerFactory<AuthBloc>(
      () => AuthBloc(
        loginUseCase: getIt(),
        logoutUseCase: getIt(),
      ),
    );

    await getIt.isReady<UserRepository>();
  }
}
```

### Main Service Locator

```dart
// core/di/service_locator.dart
import 'package:get_it/get_it.dart';
import 'modules/core_module.dart';
import 'modules/network_module.dart';
import '../../features/todo/di/todo_module.dart';
import '../../features/user/di/user_module.dart';
import '../../features/settings/di/settings_module.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // 1. Core dependencies (database, storage)
  await CoreModule.register(getIt);

  // 2. Network dependencies (Dio, interceptors)
  NetworkModule.register(getIt);

  // 3. Feature modules
  await TodoModule.register(getIt);
  await UserModule.register(getIt);
  await SettingsModule.register(getIt);

  // 4. Wait for all async dependencies
  await getIt.allReady();
}
```

---

## Testing with Modules

### Test DI Setup

```dart
// core/di/test/test_di.dart
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

// Mock classes
class MockTodoRepository extends Mock implements TodoRepository {}
class MockUserRepository extends Mock implements UserRepository {}
class MockIsar extends Mock implements Isar {}

class TestDI {
  static final getIt = GetIt.instance;

  /// Setup mocks for all features
  static void setupMocks() {
    getIt.reset();

    // Core mocks
    getIt.registerSingleton<Isar>(MockIsar());

    // Feature mocks
    setupTodoMocks();
    setupUserMocks();
  }

  /// Setup only Todo feature mocks
  static void setupTodoMocks() {
    if (!getIt.isRegistered<TodoRepository>()) {
      getIt.reset();
    }

    // Only register Todo dependencies
    final mockRepository = MockTodoRepository();
    getIt.registerSingleton<TodoRepository>(mockRepository);

    // Use Cases
    getIt.registerFactory<GetTodosUseCase>(
      () => GetTodosUseCase(getIt()),
    );

    getIt.registerFactory<AddTodoUseCase>(
      () => AddTodoUseCase(getIt()),
    );

    // BLoC
    getIt.registerFactory<TodoBloc>(
      () => TodoBloc(
        getTodosUseCase: getIt(),
        addTodoUseCase: getIt(),
      ),
    );
  }

  /// Setup only User feature mocks
  static void setupUserMocks() {
    if (!getIt.isRegistered<UserRepository>()) {
      getIt.reset();
    }

    final mockRepository = MockUserRepository();
    getIt.registerSingleton<UserRepository>(mockRepository);

    // Use Cases
    getIt.registerFactory<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(getIt()),
    );

    // BLoC
    getIt.registerFactory<UserProfileBloc>(
      () => UserProfileBloc(
        getCurrentUserUseCase: getIt(),
      ),
    );
  }

  static void reset() {
    getIt.reset();
  }
}
```

### Usage in Tests

```dart
// test/features/todo/bloc/todo_bloc_test.dart
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late TodoBloc bloc;
  late MockTodoRepository repository;

  setUp(() {
    // Setup only Todo feature dependencies
    TestDI.setupTodoMocks();

    repository = getIt<TodoRepository>() as MockTodoRepository;
    bloc = getIt<TodoBloc>();
  });

  tearDown(() {
    bloc.close();
    TestDI.reset(); // Defensive cleanup - ensures clean state between tests
  });

  group('TodoBloc', () {
    test('initial state is TodoInitial', () {
      expect(bloc.state, TodoInitial());
    });

    // More tests...
  });
}
```

---

## Environment-Based Registration

### When to Use Each Approach

**Use `kDebugMode`:**
- Simple debug/release distinction
- Basic logging toggles
- Development tools

**Use `AppConfig` enum:**
- Multiple environments (dev/staging/prod)
- Complex configuration with many settings
- Team collaboration with different backend URLs

### Development vs Production

```dart
// core/di/modules/network_module.dart
import 'package:flutter/foundation.dart';

class NetworkModule {
  static void register(GetIt getIt) {
    getIt.registerLazySingleton<Dio>(() {
      final dio = Dio(
        BaseOptions(
          // Different base URL per environment
          baseUrl: kDebugMode
              ? 'https://dev-api.example.com'
              : 'https://api.example.com',
          connectTimeout: const Duration(seconds: 30),
        ),
      );

      // Only log in debug mode
      if (kDebugMode) {
        dio.interceptors.add(LoggingInterceptor());
      }

      // Always add auth interceptor
      dio.interceptors.add(AuthInterceptor(getIt()));

      return dio;
    });
  }
}
```

### Flavors (Dev/Staging/Prod)

```dart
// core/config/environment.dart
enum Environment { development, staging, production }

class AppConfig {
  static Environment currentEnvironment = Environment.development;

  static String get baseUrl {
    switch (currentEnvironment) {
      case Environment.development:
        return 'https://dev-api.example.com';
      case Environment.staging:
        return 'https://staging-api.example.com';
      case Environment.production:
        return 'https://api.example.com';
    }
  }

  static bool get enableLogging {
    return currentEnvironment != Environment.production;
  }
}

// Usage in NetworkModule
class NetworkModule {
  static void register(GetIt getIt) {
    getIt.registerLazySingleton<Dio>(() {
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 30),
        ),
      );

      if (AppConfig.enableLogging) {
        dio.interceptors.add(LoggingInterceptor());
      }

      return dio;
    });
  }
}
```

---

## Conditional Registration

### Feature Flags

```dart
// core/config/feature_flags.dart
class FeatureFlags {
  static bool enableOfflineMode = true;
  static bool enableAnalytics = false;
  static bool enableCrashReporting = true;
}

// In module
class TodoModule {
  static Future<void> register(GetIt getIt) async {
    // Always register remote data source
    getIt.registerLazySingleton<TodoRemoteDataSource>(
      () => TodoRemoteDataSourceImpl(TodoApi(getIt())),
    );

    // Conditionally register local data source
    if (FeatureFlags.enableOfflineMode) {
      getIt.registerSingletonAsync<TodoLocalDataSource>(
        () async => TodoLocalDataSourceImpl(getIt()),
        dependsOn: [Isar],
      );

      // Repository with offline support
      getIt.registerSingletonWithDependencies<TodoRepository>(
        () => TodoRepositoryImpl(
          localDataSource: getIt(),
          remoteDataSource: getIt(),
        ),
        dependsOn: [TodoLocalDataSource],
      );
    } else {
      // Repository without offline support
      getIt.registerSingletonWithDependencies<TodoRepository>(
        () => TodoRepositoryImpl(
          remoteDataSource: getIt(),
        ),
        dependsOn: [TodoRemoteDataSource],
      );
    }

    // Note: TodoRepositoryImpl constructor must support optional localDataSource:
    // class TodoRepositoryImpl implements TodoRepository {
    //   final TodoLocalDataSource? localDataSource;  // Optional
    //   final TodoRemoteDataSource remoteDataSource; // Required
    //   TodoRepositoryImpl({this.localDataSource, required this.remoteDataSource});
    // }

    // Rest of registrations...
  }
}
```

---

## GetIt Registration Methods

Understanding when to use each GetIt registration method:

| Method | Use When | Example |
|--------|----------|---------|
| `registerSingletonAsync` | Dependency requires async initialization | Opening database, reading files |
| `registerSingletonWithDependencies` | Sync creation but depends on async dependencies | Repository needing async DataSource |
| `registerLazySingleton` | Sync creation, no async dependencies | API client, utils, services |
| `registerFactory` | New instance needed each time | UseCases, BLoCs |

**Decision Flow:**
```
Need new instance each time? → registerFactory (UseCases, BLoCs)
  └─ No
      └─ Has async initialization? → registerSingletonAsync (Database, Storage)
          └─ No
              └─ Depends on async deps? → registerSingletonWithDependencies (Repository)
                  └─ No → registerLazySingleton (API client, Utils)
```

---

## Best Practices

### DO ✅

1. **One Module Per Feature**
   ```dart
   features/
   ├── todo/di/todo_module.dart
   ├── user/di/user_module.dart
   └── settings/di/settings_module.dart
   ```

2. **Clear Registration Order**
   ```dart
   // In module
   // 1. Data Sources
   // 2. Repositories
   // 3. Use Cases (Factory)
   // 4. BLoCs (Factory)
   ```

3. **Use dependsOn for Async Dependencies**
   ```dart
   // For async initialization with dependencies
   getIt.registerSingletonAsync<TodoLocalDataSource>(
     () async => TodoLocalDataSourceImpl(getIt<Isar>()),
     dependsOn: [Isar], // Wait for Isar to be ready
   );

   // For sync initialization depending on async deps
   getIt.registerSingletonWithDependencies<TodoRepository>(
     () => TodoRepositoryImpl(getIt()),
     dependsOn: [TodoLocalDataSource], // Wait for DataSource
   );
   ```

4. **Factory for UseCases and BLoCs**
   ```dart
   getIt.registerFactory<GetTodosUseCase>(() => GetTodosUseCase(getIt()));
   getIt.registerFactory<TodoBloc>(() => TodoBloc(getIt()));
   ```

5. **Test Modules Separately**
   ```dart
   TestDI.setupTodoMocks(); // Only Todo dependencies
   ```

### DON'T ❌

1. **Don't Mix Feature Dependencies**
   ```dart
   // ❌ BAD: Todo module registers User dependencies
   class TodoModule {
     static Future<void> register(GetIt getIt) async {
       getIt.registerSingleton<UserRepository>(...); // WRONG!
     }
   }
   ```

2. **Don't Register UseCases as Singleton**
   ```dart
   // ❌ BAD
   getIt.registerSingleton<GetTodosUseCase>(GetTodosUseCase(getIt()));

   // ✅ GOOD
   getIt.registerFactory<GetTodosUseCase>(() => GetTodosUseCase(getIt()));
   ```

3. **Don't Forget await for Async**
   ```dart
   // ❌ BAD
   TodoModule.register(getIt); // Missing await

   // ✅ GOOD
   await TodoModule.register(getIt);
   ```

4. **Don't Hardcode Dependencies**
   ```dart
   // ❌ BAD
   getIt.registerFactory<TodoBloc>(
     () => TodoBloc(GetTodosUseCase(getIt())), // Hardcoded UseCase
   );

   // ✅ GOOD
   getIt.registerFactory<TodoBloc>(
     () => TodoBloc(getIt<GetTodosUseCase>()), // Resolved from DI
   );
   ```

---

## Migration Guide

### From Single File to Modules

**Before:**
```dart
// di/service_locator.dart (500+ lines)
Future<void> setupDependencies() async {
  // All registrations in one file
  getIt.registerSingleton<TodoRepository>(...);
  getIt.registerSingleton<UserRepository>(...);
  getIt.registerFactory<GetTodosUseCase>(...);
  getIt.registerFactory<GetUsersUseCase>(...);
  // ... 100+ more registrations
}
```

**After:**
```dart
// di/service_locator.dart (30 lines)
Future<void> setupDependencies() async {
  await CoreModule.register(getIt);
  await NetworkModule.register(getIt);
  await TodoModule.register(getIt);
  await UserModule.register(getIt);
  await getIt.allReady();
}

// features/todo/di/todo_module.dart (50 lines)
class TodoModule {
  static Future<void> register(GetIt getIt) async {
    // Only Todo registrations
  }
}

// features/user/di/user_module.dart (50 lines)
class UserModule {
  static Future<void> register(GetIt getIt) async {
    // Only User registrations
  }
}
```

---

## Checklist

- ✅ Core module created for shared dependencies
- ✅ Network module created for API setup
- ✅ Each feature has its own module
- ✅ Modules registered in correct order
- ✅ UseCases registered as Factory
- ✅ BLoCs registered as Factory
- ✅ Repositories use dependsOn for async deps
- ✅ Test DI setup created
- ✅ await used for all async registrations
- ✅ getIt.allReady() called at end

---

## Related Documentation

- [Setup DI Command](../.claude/commands/setup-di.md) - Basic DI patterns
- [Architecture Guide](flutter_architecture.md) - Dependency injection principles
- [Common Mistakes](common_mistakes.md) - DI anti-patterns
- [CLAUDE.md](../CLAUDE.md) - Essential rules

---

**Version:** 1.0.0
**Last Updated:** 2025-11-01
