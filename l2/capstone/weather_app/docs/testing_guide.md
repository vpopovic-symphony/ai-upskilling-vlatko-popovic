# Testing Guide

Comprehensive guide to testing Flutter Clean Architecture applications with unit, BLoC, widget, and integration tests.

> **Quick Reference:** See [CLAUDE.md](../CLAUDE.md) for essential rules
> **Architecture:** See [Architecture Guide](flutter_architecture.md) for layer patterns
> **Commands:** Use `/create-test` to generate test files

---

## Table of Contents
1. [Testing Philosophy](#testing-philosophy)
2. [Test Organization](#test-organization)
3. [Unit Tests](#unit-tests)
4. [BLoC Tests](#bloc-tests)
5. [Widget Tests](#widget-tests)
6. [Integration Tests](#integration-tests)
7. [Test Utilities](#test-utilities)
8. [Coverage](#coverage)
9. [Best Practices](#best-practices)

---

## Testing Philosophy

### Core Principles

**Test Behavior, Not Implementation**
- Focus on what the code does, not how
- Tests should survive refactoring
- Black-box testing preferred

**Fast, Isolated, Repeatable**
- Tests run in milliseconds
- No external dependencies (network, database)
- Same result every time

**Arrange-Act-Assert Pattern**
```dart
test('description', () {
  // Arrange: Set up test data and mocks
  final repository = MockRepository();
  when(() => repository.getData()).thenReturn(testData);

  // Act: Execute the code under test
  final result = await useCase.call();

  // Assert: Verify the outcome
  expect(result, expectedValue);
});
```

**Test Coverage Goals**
- 80%+ overall coverage
- 100% coverage for domain layer (business logic)
- 90%+ coverage for data layer
- 70%+ coverage for presentation layer (UI)

---

## Test Organization

### Directory Structure

```
test/
├── unit/                           # Unit tests
│   ├── domain/
│   │   ├── model/
│   │   │   └── todo_test.dart
│   │   └── use_case/
│   │       ├── get_todos_use_case_test.dart
│   │       └── add_todo_use_case_test.dart
│   └── data/
│       ├── datasource/
│       │   └── todo_datasource_impl_test.dart
│       └── repository/
│           └── todo_repository_impl_test.dart
├── bloc/                           # BLoC tests
│   └── todo_bloc_test.dart
├── widget/                         # Widget tests
│   ├── todo_page_test.dart
│   └── widgets/
│       └── todo_card_test.dart
├── integration/                    # Integration tests
│   └── todo_flow_test.dart
└── helpers/                        # Test utilities
    ├── test_di.dart                # Test DI setup
    ├── mock_repositories.dart      # Mock classes
    ├── mock_datasources.dart
    ├── test_data.dart              # Test data builders
    └── pump_app.dart               # Widget test helpers
```

### Naming Conventions

| Component | Test File | Test Class |
|-----------|-----------|------------|
| **UseCase** | `get_todos_use_case_test.dart` | `GetTodosUseCaseTest` |
| **Repository** | `todo_repository_impl_test.dart` | `TodoRepositoryImplTest` |
| **BLoC** | `todo_bloc_test.dart` | `TodoBlocTest` |
| **Widget** | `todo_card_test.dart` | `TodoCardTest` |

---

## Unit Tests

### Testing UseCases

UseCases contain business logic and should have 100% coverage.

#### Example: GetTodosUseCase Test

```dart
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  late GetTodosUseCase useCase;
  late MockTodoRepository repository;

  setUp(() {
    repository = MockTodoRepository();
    useCase = GetTodosUseCase(repository);
  });

  tearDown(() {
    // Cleanup if needed
  });

  group('GetTodosUseCase', () {
    final testTodos = [
      Todo(
        id: '1',
        title: 'Test Todo',
        isCompleted: false,
        createdAt: DateTime(2024, 1, 1),
      ),
      Todo(
        id: '2',
        title: 'Another Todo',
        isCompleted: true,
        createdAt: DateTime(2024, 1, 2),
      ),
    ];

    test('should return list of todos on success', () async {
      // Arrange
      when(() => repository.getTodos())
          .thenAnswer((_) async => Result.success(testTodos));

      // Act
      final result = await useCase.call();

      // Assert
      expect(result, isA<Result<List<Todo>, AppError>>());
      result.fold(
        onSuccess: (todos) {
          expect(todos, testTodos);
          expect(todos.length, 2);
        },
        onFailure: (_) => fail('Should not fail'),
      );
      verify(() => repository.getTodos()).called(1);
    });

    test('should return error on repository failure', () async {
      // Arrange
      final error = AppError.database('Database error');
      when(() => repository.getTodos())
          .thenAnswer((_) async => Result.failure(error));

      // Act
      final result = await useCase.call();

      // Assert
      result.fold(
        onSuccess: (_) => fail('Should not succeed'),
        onFailure: (err) {
          expect(err, error);
          expect(err.message, 'Database error');
        },
      );
    });

    test('should call repository exactly once', () async {
      // Arrange
      when(() => repository.getTodos())
          .thenAnswer((_) async => Result.success([]));

      // Act
      await useCase.call();

      // Assert
      verify(() => repository.getTodos()).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
```

#### Example: AddTodoUseCase with Validation

```dart
void main() {
  late AddTodoUseCase useCase;
  late MockTodoRepository repository;

  setUp(() {
    repository = MockTodoRepository();
    useCase = AddTodoUseCase(repository);
  });

  group('AddTodoUseCase', () {
    const validTitle = 'Valid Todo';

    test('should add todo successfully with valid input', () async {
      // Arrange
      final params = AddTodoUseCaseParams(title: validTitle);
      when(() => repository.addTodo(any()))
          .thenAnswer((_) async => Result.success(null));

      // Act
      final result = await useCase.call(params);

      // Assert
      expect(result.isSuccess, true);
      verify(() => repository.addTodo(any())).called(1);
    });

    test('should return validation error when title is empty', () async {
      // Arrange
      final params = AddTodoUseCaseParams(title: '');

      // Act
      final result = await useCase.call(params);

      // Assert
      result.fold(
        onSuccess: (_) => fail('Should not succeed'),
        onFailure: (error) {
          expect(error, isA<ValidationError>());
          expect(error.message, contains('empty'));
        },
      );
      verifyNever(() => repository.addTodo(any()));
    });

    test('should return validation error when title is too short', () async {
      // Arrange
      final params = AddTodoUseCaseParams(title: 'ab');

      // Act
      final result = await useCase.call(params);

      // Assert
      result.fold(
        onSuccess: (_) => fail('Should not succeed'),
        onFailure: (error) {
          expect(error, isA<ValidationError>());
          expect(error.message, contains('3 characters'));
        },
      );
    });

    test('should propagate repository errors', () async {
      // Arrange
      final params = AddTodoUseCaseParams(title: validTitle);
      final dbError = AppError.database('Connection failed');
      when(() => repository.addTodo(any()))
          .thenAnswer((_) async => Result.failure(dbError));

      // Act
      final result = await useCase.call(params);

      // Assert
      result.fold(
        onSuccess: (_) => fail('Should not succeed'),
        onFailure: (error) => expect(error, dbError),
      );
    });
  });
}
```

### Testing Repositories

Repositories handle data access and error mapping.

#### Example: TodoRepositoryImpl Test

```dart
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockTodoLocalDataSource extends Mock implements TodoLocalDataSource {}

void main() {
  late TodoRepositoryImpl repository;
  late MockTodoLocalDataSource dataSource;

  setUp(() {
    dataSource = MockTodoLocalDataSource();
    repository = TodoRepositoryImpl(dataSource);
  });

  group('TodoRepositoryImpl', () {
    group('getTodos', () {
      final testEntities = [
        TodoEntity()
          ..id = 1
          ..title = 'Test Todo'
          ..isCompleted = false
          ..createdAt = DateTime(2024, 1, 1),
      ];

      test('should return mapped todos on success', () async {
        // Arrange
        when(() => dataSource.getTodos())
            .thenAnswer((_) async => testEntities);

        // Act
        final result = await repository.getTodos();

        // Assert
        result.fold(
          onSuccess: (todos) {
            expect(todos, isA<List<Todo>>());
            expect(todos.length, 1);
            expect(todos[0].title, 'Test Todo');
          },
          onFailure: (_) => fail('Should not fail'),
        );
      });

      test('should return database error on IsarError', () async {
        // Arrange
        when(() => dataSource.getTodos())
            .thenThrow(IsarError('Database corrupted'));

        // Act
        final result = await repository.getTodos();

        // Assert
        result.fold(
          onSuccess: (_) => fail('Should not succeed'),
          onFailure: (error) {
            expect(error, isA<DatabaseError>());
            expect(error.message, contains('Database corrupted'));
          },
        );
      });

      test('should return unknown error on unexpected exception', () async {
        // Arrange
        when(() => dataSource.getTodos())
            .thenThrow(Exception('Unexpected'));

        // Act
        final result = await repository.getTodos();

        // Assert
        result.fold(
          onSuccess: (_) => fail('Should not succeed'),
          onFailure: (error) {
            expect(error, isA<UnknownError>());
          },
        );
      });
    });

    group('addTodo', () {
      final params = AddTodoParams(title: 'New Todo');

      setUpAll(() {
        registerFallbackValue(TodoEntity());
      });

      test('should add todo successfully', () async {
        // Arrange
        when(() => dataSource.insert(any()))
            .thenAnswer((_) async => {});

        // Act
        final result = await repository.addTodo(params);

        // Assert
        expect(result.isSuccess, true);
        verify(() => dataSource.insert(any())).called(1);
      });

      test('should map params to entity correctly', () async {
        // Arrange
        TodoEntity? capturedEntity;
        when(() => dataSource.insert(any())).thenAnswer((invocation) async {
          capturedEntity = invocation.positionalArguments[0] as TodoEntity;
        });

        // Act
        await repository.addTodo(params);

        // Assert
        expect(capturedEntity, isNotNull);
        expect(capturedEntity!.title, 'New Todo');
        expect(capturedEntity!.isCompleted, false);
      });
    });
  });
}
```

---

## BLoC Tests

Use `bloc_test` package for clean BLoC testing.

### Setup

```yaml
dev_dependencies:
  bloc_test: ^9.1.0
  mocktail: ^1.0.0
```

### Example: TodoBloc Test

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockGetTodosUseCase extends Mock implements GetTodosUseCase {}
class MockAddTodoUseCase extends Mock implements AddTodoUseCase {}
class MockDeleteTodoUseCase extends Mock implements DeleteTodoUseCase {}

void main() {
  late TodoBloc bloc;
  late MockGetTodosUseCase getTodosUseCase;
  late MockAddTodoUseCase addTodoUseCase;
  late MockDeleteTodoUseCase deleteTodoUseCase;

  setUp(() {
    getTodosUseCase = MockGetTodosUseCase();
    addTodoUseCase = MockAddTodoUseCase();
    deleteTodoUseCase = MockDeleteTodoUseCase();
    bloc = TodoBloc(getTodosUseCase, addTodoUseCase, deleteTodoUseCase);
  });

  tearDown(() {
    bloc.close();
  });

  group('TodoBloc', () {
    final testTodos = [
      Todo(
        id: '1',
        title: 'Test Todo',
        isCompleted: false,
        createdAt: DateTime(2024, 1, 1),
      ),
    ];

    test('initial state is TodoInitial', () {
      expect(bloc.state, TodoInitial());
    });

    blocTest<TodoBloc, TodoState>(
      'emits [Loading, Loaded] when GetTodosEvent succeeds',
      build: () {
        when(() => getTodosUseCase.call())
            .thenAnswer((_) async => Result.success(testTodos));
        return bloc;
      },
      act: (bloc) => bloc.add(GetTodosEvent()),
      expect: () => [
        TodoLoading(),
        TodoLoaded(todos: testTodos),
      ],
      verify: (_) {
        verify(() => getTodosUseCase.call()).called(1);
      },
    );

    blocTest<TodoBloc, TodoState>(
      'emits [Loading, Error] when GetTodosEvent fails',
      build: () {
        when(() => getTodosUseCase.call()).thenAnswer(
          (_) async => Result.failure(AppError.database('Failed')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(GetTodosEvent()),
      expect: () => [
        TodoLoading(),
        TodoError('Failed'),
      ],
    );

    blocTest<TodoBloc, TodoState>(
      'emits [Loading, Loaded] after AddTodoEvent succeeds',
      build: () {
        when(() => addTodoUseCase.call(any()))
            .thenAnswer((_) async => Result.success(null));
        when(() => getTodosUseCase.call())
            .thenAnswer((_) async => Result.success(testTodos));
        return bloc;
      },
      act: (bloc) => bloc.add(AddTodoEvent('New Todo')),
      expect: () => [
        TodoLoading(),
        TodoLoaded(todos: testTodos),
      ],
      verify: (_) {
        verify(() => addTodoUseCase.call(any())).called(1);
        verify(() => getTodosUseCase.call()).called(1);
      },
    );

    blocTest<TodoBloc, TodoState>(
      'emits [Error] when AddTodoEvent fails',
      build: () {
        when(() => addTodoUseCase.call(any())).thenAnswer(
          (_) async => Result.failure(AppError.validation('Title too short')),
        );
        return bloc;
      },
      seed: () => TodoLoaded(todos: testTodos),
      act: (bloc) => bloc.add(AddTodoEvent('ab')),
      expect: () => [
        TodoError('Title too short'),
      ],
      verify: (_) {
        verifyNever(() => getTodosUseCase.call());
      },
    );

    blocTest<TodoBloc, TodoState>(
      'handles multiple events in sequence',
      build: () {
        when(() => getTodosUseCase.call())
            .thenAnswer((_) async => Result.success(testTodos));
        when(() => addTodoUseCase.call(any()))
            .thenAnswer((_) async => Result.success(null));
        return bloc;
      },
      act: (bloc) => bloc
        ..add(GetTodosEvent())
        ..add(AddTodoEvent('New Todo'))
        ..add(GetTodosEvent()),
      expect: () => [
        TodoLoading(),
        TodoLoaded(todos: testTodos),
        TodoLoading(),
        TodoLoaded(todos: testTodos),
        TodoLoading(),
        TodoLoaded(todos: testTodos),
      ],
    );
  });

  group('TodoBloc with seed state', () {
    final initialTodos = [
      Todo(
        id: '1',
        title: 'Existing Todo',
        isCompleted: false,
        createdAt: DateTime(2024, 1, 1),
      ),
    ];

    blocTest<TodoBloc, TodoState>(
      'deletes todo from loaded state',
      build: () {
        when(() => deleteTodoUseCase.call(any()))
            .thenAnswer((_) async => Result.success(null));
        when(() => getTodosUseCase.call())
            .thenAnswer((_) async => Result.success([]));
        return bloc;
      },
      seed: () => TodoLoaded(todos: initialTodos),
      act: (bloc) => bloc.add(DeleteTodoEvent('1')),
      expect: () => [
        TodoLoading(),
        TodoLoaded(todos: []),
      ],
    );
  });
}
```

---

## Widget Tests

Test UI behavior and layout without running on a device.

### Example: TodoPage Widget Test

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockTodoBloc extends MockBloc<TodoEvent, TodoState> implements TodoBloc {}

void main() {
  late MockTodoBloc mockBloc;

  setUp(() {
    mockBloc = MockTodoBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<TodoBloc>.value(
        value: mockBloc,
        child: TodoPage(),
      ),
    );
  }

  group('TodoPage', () {
    testWidgets('displays loading indicator when state is Loading',
        (tester) async {
      // Arrange
      when(() => mockBloc.state).thenReturn(TodoLoading());

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays todos when state is Loaded', (tester) async {
      // Arrange
      final testTodos = [
        Todo(
          id: '1',
          title: 'Buy milk',
          isCompleted: false,
          createdAt: DateTime(2024, 1, 1),
        ),
        Todo(
          id: '2',
          title: 'Walk dog',
          isCompleted: true,
          createdAt: DateTime(2024, 1, 2),
        ),
      ];
      when(() => mockBloc.state).thenReturn(TodoLoaded(todos: testTodos));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Walk dog'), findsOneWidget);
      expect(find.byType(Checkbox), findsNWidgets(2));
    });

    testWidgets('displays error message when state is Error', (tester) async {
      // Arrange
      when(() => mockBloc.state).thenReturn(TodoError('Something went wrong'));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('triggers GetTodosEvent on initial load', (tester) async {
      // Arrange
      when(() => mockBloc.state).thenReturn(TodoInitial());
      when(() => mockBloc.add(any())).thenReturn(null);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      verify(() => mockBloc.add(GetTodosEvent())).called(1);
    });

    testWidgets('triggers AddTodoEvent when add button is pressed',
        (tester) async {
      // Arrange
      when(() => mockBloc.state).thenReturn(TodoLoaded(todos: []));
      when(() => mockBloc.add(any())).thenReturn(null);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Enter text in dialog
      await tester.enterText(find.byType(TextField), 'New Todo');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Assert
      verify(() => mockBloc.add(AddTodoEvent('New Todo'))).called(1);
    });

    testWidgets('checkbox toggles todo completion', (tester) async {
      // Arrange
      final todo = Todo(
        id: '1',
        title: 'Test Todo',
        isCompleted: false,
        createdAt: DateTime(2024, 1, 1),
      );
      when(() => mockBloc.state).thenReturn(TodoLoaded(todos: [todo]));
      when(() => mockBloc.add(any())).thenReturn(null);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      // Assert
      verify(() => mockBloc.add(ToggleTodoEvent('1'))).called(1);
    });
  });

  group('TodoPage accessibility', () {
    testWidgets('has semantic labels', (tester) async {
      // Arrange
      when(() => mockBloc.state).thenReturn(TodoLoaded(todos: []));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(
        find.bySemanticsLabel('Add todo'),
        findsOneWidget,
      );
    });
  });
}
```

### Example: TodoCard Widget Test

```dart
void main() {
  group('TodoCard', () {
    final testTodo = Todo(
      id: '1',
      title: 'Test Todo',
      isCompleted: false,
      createdAt: DateTime(2024, 1, 1),
    );

    testWidgets('displays todo title', (tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoCard(todo: testTodo, onToggle: (_) {}, onDelete: (_) {}),
          ),
        ),
      );

      // Assert
      expect(find.text('Test Todo'), findsOneWidget);
    });

    testWidgets('checkbox reflects completion state', (tester) async {
      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoCard(todo: testTodo, onToggle: (_) {}, onDelete: (_) {}),
          ),
        ),
      );

      // Assert
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, false);
    });

    testWidgets('calls onToggle when checkbox is tapped', (tester) async {
      // Arrange
      String? toggledId;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoCard(
              todo: testTodo,
              onToggle: (id) => toggledId = id,
              onDelete: (_) {},
            ),
          ),
        ),
      );
      await tester.tap(find.byType(Checkbox));

      // Assert
      expect(toggledId, '1');
    });

    testWidgets('calls onDelete when delete button is pressed',
        (tester) async {
      // Arrange
      String? deletedId;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoCard(
              todo: testTodo,
              onToggle: (_) {},
              onDelete: (id) => deletedId = id,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.delete));

      // Assert
      expect(deletedId, '1');
    });

    testWidgets('applies completed style when todo is completed',
        (tester) async {
      // Arrange
      final completedTodo = Todo(
        id: '1',
        title: 'Completed Todo',
        isCompleted: true,
        createdAt: DateTime(2024, 1, 1),
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoCard(
              todo: completedTodo,
              onToggle: (_) {},
              onDelete: (_) {},
            ),
          ),
        ),
      );

      // Assert
      final text = tester.widget<Text>(find.text('Completed Todo'));
      expect(
        text.style?.decoration,
        TextDecoration.lineThrough,
      );
    });
  });
}
```

---

## Integration Tests

Test complete user flows.

### Example: Todo Flow Integration Test

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Todo Flow', () {
    testWidgets('complete todo CRUD flow', (tester) async {
      // Start app
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Verify initial state
      expect(find.text('No todos'), findsOneWidget);

      // Add first todo
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Buy milk');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Verify todo was added
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('No todos'), findsNothing);

      // Add second todo
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Walk dog');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Verify both todos exist
      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Walk dog'), findsOneWidget);

      // Toggle completion
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      // Verify completion
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox).first);
      expect(checkbox.value, true);

      // Delete todo
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();

      // Verify deletion
      expect(find.text('Buy milk'), findsNothing);
      expect(find.text('Walk dog'), findsOneWidget);
    });

    testWidgets('validation prevents empty todo', (tester) async {
      await tester.pumpWidget(MyApp());
      await tester.pumpAndSettle();

      // Try to add empty todo
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Verify error message
      expect(find.text('Title cannot be empty'), findsOneWidget);
    });
  });
}
```

---

## Test Utilities

### Test Data Builders

```dart
// test/helpers/test_data.dart

class TodoBuilder {
  String _id = '1';
  String _title = 'Test Todo';
  bool _isCompleted = false;
  DateTime _createdAt = DateTime(2024, 1, 1);

  TodoBuilder withId(String id) {
    _id = id;
    return this;
  }

  TodoBuilder withTitle(String title) {
    _title = title;
    return this;
  }

  TodoBuilder completed() {
    _isCompleted = true;
    return this;
  }

  TodoBuilder incompleted() {
    _isCompleted = false;
    return this;
  }

  TodoBuilder withCreatedAt(DateTime date) {
    _createdAt = date;
    return this;
  }

  Todo build() => Todo(
        id: _id,
        title: _title,
        isCompleted: _isCompleted,
        createdAt: _createdAt,
      );

  List<Todo> buildList(int count) {
    return List.generate(
      count,
      (index) => TodoBuilder()
          .withId('$index')
          .withTitle('Todo $index')
          .build(),
    );
  }
}

// Usage
final todo = TodoBuilder()
    .withTitle('Buy milk')
    .completed()
    .build();

final todos = TodoBuilder().buildList(10);
```

### Mock Repository Base

```dart
// test/helpers/mock_repositories.dart

import 'package:mocktail/mocktail.dart';

class MockTodoRepository extends Mock implements TodoRepository {}
class MockUserRepository extends Mock implements UserRepository {}

// Common setup
void setupMockTodoRepository(MockTodoRepository repository) {
  when(() => repository.getTodos())
      .thenAnswer((_) async => Result.success([]));
}
```

### Test DI Setup

```dart
// test/helpers/test_di.dart

class TestDI {
  static final getIt = GetIt.instance;

  static void setupMocks() {
    getIt.reset();

    // Register mocks
    getIt.registerFactory<TodoRepository>(() => MockTodoRepository());
    getIt.registerFactory<GetTodosUseCase>(
      () => GetTodosUseCase(getIt()),
    );
    getIt.registerFactory<TodoBloc>(() => TodoBloc(getIt(), getIt()));
  }

  static void reset() {
    getIt.reset();
  }
}

// Usage in tests
setUp(() {
  TestDI.setupMocks();
});

tearDown(() {
  TestDI.reset();
});
```

### Widget Test Helper

```dart
// test/helpers/pump_app.dart

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget) {
    return pumpWidget(
      MaterialApp(
        home: widget,
      ),
    );
  }

  Future<void> pumpAppWithBloc<B extends BlocBase<S>, S>({
    required B bloc,
    required Widget child,
  }) {
    return pumpWidget(
      MaterialApp(
        home: BlocProvider<B>.value(
          value: bloc,
          child: child,
        ),
      ),
    );
  }
}

// Usage
await tester.pumpApp(TodoPage());
await tester.pumpAppWithBloc(bloc: mockBloc, child: TodoPage());
```

---

## Coverage

### Generate Coverage Report

```bash
# Run tests with coverage
flutter test --coverage

# Generate HTML report (requires lcov)
genhtml coverage/lcov.info -o coverage/html

# Open report
open coverage/html/index.html  # macOS
xdg-open coverage/html/index.html  # Linux
```

### Coverage Goals

| Layer | Target Coverage | Priority |
|-------|----------------|----------|
| **Domain** | 100% | Critical |
| **Data** | 90%+ | High |
| **Presentation** | 70%+ | Medium |
| **Overall** | 80%+ | High |

### Excluding Files from Coverage

```dart
// coverage:ignore-file
// Entire file excluded

// coverage:ignore-start
// Code excluded
// coverage:ignore-end

// coverage:ignore-line
```

### CI Integration

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: flutter test --coverage
      - name: Check coverage threshold
        run: |
          COVERAGE=$(lcov --summary coverage/lcov.info | grep lines | awk '{print $2}' | sed 's/%//')
          if (( $(echo "$COVERAGE < 80" | bc -l) )); then
            echo "Coverage $COVERAGE% is below 80%"
            exit 1
          fi
      - uses: codecov/codecov-action@v3
        with:
          files: ./coverage/lcov.info
```

---

## Best Practices

### ✅ DO

1. **Test Behavior, Not Implementation**
   ```dart
   ✅ GOOD: Verify state changes and outputs
   test('should emit TodoLoaded when todos are fetched', () {
     // Test what happens, not how
   });

   ❌ BAD: Test internal implementation
   test('should call _emitLoadedState() method', () {
     // Too coupled to implementation
   });
   ```

2. **Use Descriptive Test Names**
   ```dart
   ✅ GOOD:
   test('should return validation error when title is empty', () {});

   ❌ BAD:
   test('test1', () {});
   test('should work', () {});
   ```

3. **One Assertion Per Test (Prefer)**
   ```dart
   ✅ GOOD:
   test('should return todos', () {
     expect(result, expectedTodos);
   });

   test('should call repository once', () {
     verify(() => repository.getTodos()).called(1);
   });

   ✅ ACCEPTABLE (related assertions):
   test('should return correct todo structure', () {
     expect(todo.id, '1');
     expect(todo.title, 'Test');
     expect(todo.isCompleted, false);
   });
   ```

4. **Use setUp and tearDown**
   ```dart
   setUp(() {
     // Initialize mocks and test objects
   });

   tearDown(() {
     // Clean up resources
   });
   ```

5. **Mock External Dependencies**
   ```dart
   ✅ Always mock repositories, data sources, APIs
   ❌ Never use real database or network in unit tests
   ```

6. **Test Edge Cases**
   ```dart
   // Empty lists
   test('should handle empty todo list', () {});

   // Null values
   test('should handle null response', () {});

   // Large datasets
   test('should handle 1000+ todos', () {});

   // Error conditions
   test('should handle network timeout', () {});
   ```

### ❌ DON'T

1. **Don't Test Framework Code**
   ```dart
   ❌ BAD: Testing Flutter's StatefulWidget lifecycle
   ❌ BAD: Testing BLoC package functionality
   ```

2. **Don't Use Real Dependencies**
   ```dart
   ❌ BAD: Real database
   ❌ BAD: Real HTTP client
   ❌ BAD: Real file system
   ```

3. **Don't Share State Between Tests**
   ```dart
   ❌ BAD:
   final todos = <Todo>[]; // Shared mutable state

   test('test 1', () {
     todos.add(todo);
   });

   test('test 2', () {
     // Depends on test 1
     expect(todos.length, 1);
   });
   ```

4. **Don't Skip Tests**
   ```dart
   ❌ BAD:
   test('flaky test', () {}, skip: true);

   ✅ GOOD: Fix the test instead
   ```

5. **Don't Test Private Methods Directly**
   ```dart
   ❌ BAD: Testing _privateMethod()
   ✅ GOOD: Test public methods that use _privateMethod()
   ```

---

## Quick Reference

### Test Types Cheat Sheet

| Test Type | What to Test | Example | Speed |
|-----------|--------------|---------|-------|
| **Unit** | Business logic, data access | UseCases, Repositories | Fast (ms) |
| **BLoC** | State management | Events → States | Fast (ms) |
| **Widget** | UI behavior | Button clicks, text display | Medium (100ms) |
| **Integration** | User flows | Complete CRUD operations | Slow (seconds) |

### Common Test Patterns

```dart
// Arrange-Act-Assert
test('pattern', () {
  // Arrange
  final input = ...;

  // Act
  final result = ...;

  // Assert
  expect(result, ...);
});

// Given-When-Then
test('pattern', () {
  // Given
  when(() => mock.method()).thenReturn(value);

  // When
  final result = await useCase.call();

  // Then
  expect(result, expectedValue);
});
```

---

## Related Documentation

- [CLAUDE.md](../CLAUDE.md) - Essential rules
- [Architecture Guide](flutter_architecture.md) - Layer patterns
- [Common Mistakes](common_mistakes.md) - Testing anti-patterns
- [Git Workflow](git_workflow.md) - Pre-commit testing

---

**Version:** 1.0
**Last Updated:** 2025-11-01
