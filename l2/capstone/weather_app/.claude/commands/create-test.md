---
name: Test Generation
description: Generate unit, BLoC, widget, or integration tests
version: 1.0.0
accepts_arguments: true
arguments:
  - name: target_name
    description: Name of the component to test (e.g., GetTodosUseCase, TodoBloc, TodoPage)
    required: false
    type: string
  - name: type
    description: Type of test (unit, bloc, widget, integration)
    required: false
    type: string
---

# Test Generation

Generate test files with proper structure, mocks, and assertions.

## Command Usage

```
/create-test GetTodosUseCase --type=unit
/create-test TodoBloc --type=bloc
/create-test TodoPage --type=widget
/create-test TodoFlow --type=integration
```

**Without type:** `/create-test GetTodosUseCase` → Claude will prompt for test type

**Test Types:**
- `unit` - Unit tests for UseCases, Repositories, Models
- `bloc` - BLoC tests with bloc_test package
- `widget` - Widget tests for UI components
- `integration` - Integration tests for user flows

## Unit Test Generation

For UseCases, Repositories, DataSources.

### Example: UseCase Test

**Input:** `/create-test GetTodosUseCase --type=unit`

**Output:** `test/unit/domain/use_case/get_todos_use_case_test.dart`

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

  group('GetTodosUseCase', () {
    final testTodos = [
      Todo(
        id: '1',
        title: 'Test Todo',
        isCompleted: false,
        createdAt: DateTime(2024, 1, 1),
      ),
    ];

    test('should return todos on success', () async {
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
          expect(todos.length, 1);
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

### Example: Repository Test

**Input:** `/create-test TodoRepositoryImpl --type=unit`

**Output:** `test/unit/data/repository/todo_repository_impl_test.dart`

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
    });
  });
}
```

## BLoC Test Generation

For state management testing.

**Input:** `/create-test TodoBloc --type=bloc`

**Output:** `test/bloc/todo_bloc_test.dart`

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockGetTodosUseCase extends Mock implements GetTodosUseCase {}
class MockAddTodoUseCase extends Mock implements AddTodoUseCase {}

void main() {
  late TodoBloc bloc;
  late MockGetTodosUseCase getTodosUseCase;
  late MockAddTodoUseCase addTodoUseCase;

  setUp(() {
    getTodosUseCase = MockGetTodosUseCase();
    addTodoUseCase = MockAddTodoUseCase();
    bloc = TodoBloc(getTodosUseCase, addTodoUseCase);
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
  });
}
```

## Widget Test Generation

For UI component testing.

**Input:** `/create-test TodoPage --type=widget`

**Output:** `test/widget/todo_page_test.dart`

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
      ];
      when(() => mockBloc.state).thenReturn(TodoLoaded(todos: testTodos));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Buy milk'), findsOneWidget);
    });

    testWidgets('displays error message when state is Error', (tester) async {
      // Arrange
      when(() => mockBloc.state).thenReturn(TodoError('Something went wrong'));

      // Act
      await tester.pumpWidget(createWidgetUnderTest());

      // Assert
      expect(find.text('Something went wrong'), findsOneWidget);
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
  });
}
```

## Integration Test Generation

For complete user flow testing.

**Input:** `/create-test TodoFlow --type=integration`

**Output:** `test/integration/todo_flow_test.dart`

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

## Test Structure

### File Organization

```
test/
├── unit/
│   ├── domain/use_case/[name]_test.dart
│   └── data/repository/[name]_test.dart
├── bloc/
│   └── [name]_bloc_test.dart
├── widget/
│   └── [name]_test.dart
└── integration/
    └── [name]_flow_test.dart
```

### Required Dependencies

```yaml
dev_dependencies:
  test: ^1.24.0
  mocktail: ^1.0.0
  bloc_test: ^9.1.0
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```

## Checklist

- ✅ Test file created in correct directory
- ✅ Imports include mocktail/test packages
- ✅ Mock classes created for dependencies
- ✅ setUp() initializes mocks and test objects
- ✅ tearDown() cleans up resources (BLoCs)
- ✅ Tests use Arrange-Act-Assert pattern
- ✅ Assertions verify expected behavior
- ✅ Mock interactions verified (called, called(1))
- ✅ Both success and error cases tested
- ✅ Edge cases included (empty, null, large datasets)

## Best Practices

**DO:**
- Test behavior, not implementation
- Use descriptive test names
- Mock external dependencies
- Test both success and error paths
- Verify mock interactions
- Keep tests fast and isolated

**DON'T:**
- Test framework code
- Use real dependencies (database, network)
- Share state between tests
- Skip tests
- Test private methods directly

## Related Documentation

- [Testing Guide](../docs/testing_guide.md) - Comprehensive testing patterns
- [Architecture Guide](../docs/flutter_architecture.md) - Layer structure
- [CLAUDE.md](../CLAUDE.md) - Essential rules

---

**Version:** 1.0.0
**Last Updated:** 2025-11-01
