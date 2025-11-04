---
name: UI Models Decision
description: When to use UI models vs domain models
version: 1.1.0
---

# UI Models vs Domain Models

## Decision Matrix

```
Is this simple data display? ──YES──► Use Domain Model directly
         │
         NO
         │
Do I need per-item state? ──NO──► Use Domain Model
(selection, loading, expansion)
         │
         YES
         │
    Use UI Model with copyWith()
```

## Use Domain Model When

```dart
// ✅ Simple display - no per-item interaction
class TodoLoaded extends TodoState {
  final List<Todo> todos;  // Domain model directly
  TodoLoaded({required this.todos});
}

// UI just displays, no selection/loading/expansion
ListView.builder(
  itemBuilder: (context, index) => Text(todos[index].title),
)
```

## Use UI Model When

```dart
// ❌ Need per-item state (selection, loading, expansion)
class TodoLoaded extends TodoState {
  final List<TodoUIModel> todos;  // UI model
  TodoLoaded({required this.todos});
}

// UI Model includes per-item state
class TodoUIModel {
  final String id;
  final String title;
  final bool isCompleted;

  // Per-item state
  final bool isSelected;      // ← selection
  final bool isLoading;       // ← loading
  final bool isExpanded;      // ← expansion

  TodoUIModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.isSelected = false,
    this.isLoading = false,
    this.isExpanded = false,
  });

  TodoUIModel copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    bool? isSelected,
    bool? isLoading,
    bool? isExpanded,
  }) {
    return TodoUIModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSelected: isSelected ?? this.isSelected,
      isLoading: isLoading ?? this.isLoading,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}
```

## Examples

### Example 1: Simple Todo List (Use Domain)

```dart
// Don't need UI model
class TodoLoaded extends TodoState {
  final List<Todo> todos;
  TodoLoaded({required this.todos});
}

// BLoC - domain model directly
emit(TodoLoaded(todos: result.getOrNull() ?? []));

// UI - just display
ListView.builder(
  itemCount: state.todos.length,
  itemBuilder: (context, index) => TodoItem(state.todos[index]),
)
```

### Example 2: Selectable Todo List (Use UI Model)

```dart
// Need per-item selection state
class TodoLoaded extends TodoState {
  final List<TodoUIModel> todos;
  TodoLoaded({required this.todos});
}

// BLoC - domain to UI mapper
emit(TodoLoaded(
  todos: todos.map((t) => t.toUIModel()).toList(),
));

// UI - handle selection
ListView.builder(
  itemBuilder: (context, index) {
    final item = state.todos[index];
    return CheckboxListTile(
      value: item.isSelected,
      onChanged: (value) {
        // BLoC updates this todo's isSelected
        context.read<TodoBloc>().add(
          ToggleTodoSelectionEvent(item.id, value ?? false),
        );
      },
      title: Text(item.title),
    );
  },
)

// BLoC event handler - update UI model state
Future<void> _onToggleSelection(
  ToggleTodoSelectionEvent event,
  Emitter<TodoState> emit,
) async {
  if (state is! TodoLoaded) return;

  final todos = (state as TodoLoaded).todos;
  final updated = todos.map((t) =>
    t.id == event.id ? t.copyWith(isSelected: event.value) : t
  ).toList();

  emit(TodoLoaded(todos: updated));
}
```

### Example 3: List with Inline Loading (Use UI Model)

```dart
// Per-item loading state
class TodoUIModel {
  // ... fields ...
  final bool isLoadingDelete;

  TodoUIModel copyWith({
    bool? isLoadingDelete,
    // ...
  }) {
    return TodoUIModel(
      isLoadingDelete: isLoadingDelete ?? this.isLoadingDelete,
      // ...
    );
  }
}

// BLoC - show loading on specific item
Future<void> _onDeleteTodo(
  DeleteTodoEvent event,
  Emitter<TodoState> emit,
) async {
  if (state is! TodoLoaded) return;

  // Show loading on this todo
  final todos = (state as TodoLoaded).todos;
  final withLoading = todos.map((t) =>
    t.id == event.id ? t.copyWith(isLoadingDelete: true) : t
  ).toList();

  emit(TodoLoaded(todos: withLoading));

  // Delete
  final result = await _deleteTodoUseCase.call(...);

  result.fold(
    onSuccess: (_) {
      // Remove from list
      final remaining = todos.where((t) => t.id != event.id).toList();
      emit(TodoLoaded(todos: remaining));
    },
    onFailure: (error) {
      // Remove loading, show error
      final restored = todos.map((t) =>
        t.id == event.id ? t.copyWith(isLoadingDelete: false) : t
      ).toList();
      emit(TodoLoaded(todos: restored));
    },
  );
}

// UI - show loading state
Row(
  children: [
    Expanded(child: Text(item.title)),
    if (item.isLoadingDelete)
      const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
    else
      IconButton(
        icon: const Icon(Icons.delete),
        onPressed: () => context.read<TodoBloc>().add(
          DeleteTodoEvent(item.id),
        ),
      ),
  ],
)
```

## Checklist

- ✅ Domain model for simple display
- ✅ UI model only when per-item state needed
- ✅ UI model has copyWith() for immutability
- ✅ BLoC maps domain → UI model
- ✅ UI model fields end with state type (isSelected, isLoading)
- ✅ Avoid UI models for performance reasons
