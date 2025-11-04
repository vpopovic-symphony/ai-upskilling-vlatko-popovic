---
name: BLoC Pattern
description: State management with sealed States and Events
version: 1.2.0
accepts_arguments: true
arguments:
  - name: bloc_name
    description: Name of the BLoC to create (e.g., TodoBloc, UserBloc)
    required: false
    type: string
---

# BLoC Pattern

Business Logic Component manages state and events.

## Command Usage

```
/create-bloc TodoBloc
/create-bloc UserBloc
/create-bloc ProductBloc
```

**Without argument:** `/create-bloc` → Claude will prompt for the BLoC name

**Auto-generated files:**
- `presentation/bloc/[snake_case_name]_bloc.dart` (with states, events, and BLoC class)

## Structure

```dart
sealed class TodoState {}

class TodoInitial extends TodoState {}
class TodoLoading extends TodoState {}
class TodoLoaded extends TodoState {
  final List<Todo> todos;
  TodoLoaded(this.todos);
}
class TodoError extends TodoState {
  final String message;
  TodoError(this.message);
}

sealed class TodoEvent {}

class GetTodosEvent extends TodoEvent {}
class AddTodoEvent extends TodoEvent {
  final String title;
  AddTodoEvent(this.title);
}
class DeleteTodoEvent extends TodoEvent {
  final String id;
  DeleteTodoEvent(this.id);
}
```

## BLoC Implementation

```dart
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUseCase _getTodosUseCase;
  final AddTodoUseCase _addTodoUseCase;

  TodoBloc(this._getTodosUseCase, this._addTodoUseCase)
      : super(TodoInitial()) {
    on<GetTodosEvent>(_onGetTodos);
    on<AddTodoEvent>(_onAddTodo);
  }

  Future<void> _onGetTodos(GetTodosEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    final result = await _getTodosUseCase.call();
    result.fold(
      onSuccess: (todos) => emit(TodoLoaded(todos)),
      onFailure: (error) => emit(TodoError(error.message)),
    );
  }

  Future<void> _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) async {
    final result = await _addTodoUseCase.call(AddTodoParams(title: event.title));
    result.fold(
      onSuccess: (_) => add(GetTodosEvent()),
      onFailure: (error) => emit(TodoError(error.message)),
    );
  }
}
```

## UI Integration

```dart
// Provide BLoC
BlocProvider(
  create: (context) => getIt<TodoBloc>()..add(GetTodosEvent()),
  child: TodoPage(),
)

// Use in widget
BlocBuilder<TodoBloc, TodoState>(
  builder: (context, state) {
    return switch (state) {
      TodoInitial() => const SizedBox.shrink(),
      TodoLoading() => const CircularProgressIndicator(),
      TodoLoaded(:final todos) => ListView(
        children: todos.map((t) => Text(t.title)).toList(),
      ),
      TodoError(:final message) => Text(message),
    };
  },
)

// Dispatch events
ElevatedButton(
  onPressed: () => context.read<TodoBloc>().add(AddTodoEvent('New')),
  child: const Text('Add'),
)
```

## DI Registration

```dart
// Register as Factory (not Singleton)
getIt.registerFactory<TodoBloc>(
  () => TodoBloc(
    getIt<GetTodosUseCase>(),
    getIt<AddTodoUseCase>(),
  ),
);
```

## Checklist

- ✅ Sealed State classes (Initial, Loading, Loaded, Error)
- ✅ Sealed Event classes
- ✅ BLoC extends Bloc<Event, State>
- ✅ Register handlers with on<Event>()
- ✅ Use emit() for state changes
- ✅ Use result.fold() for error handling
- ✅ Register as Factory in DI
