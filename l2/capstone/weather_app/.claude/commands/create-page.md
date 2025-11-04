---
name: Page Generation
description: Generate complete pages/screens with BLoC integration and routing
version: 1.0.0
accepts_arguments: true
arguments:
  - name: page_name
    description: Name of the Page to create (e.g., TodoListPage, UserProfilePage)
    required: false
    type: string
---

# Page Generation

Generate complete Flutter pages with BLoC integration, routing setup, and proper state handling.

## Command Usage

```
/create-page TodoListPage
/create-page TodoDetailsPage --route=/todo/:id
/create-page UserProfilePage --with-bloc
```

**Without argument:** `/create-page` → Claude will prompt for the page name

**Options:**
- `--route` - Specify custom route path (default: kebab-case of page name)
- `--with-bloc` - Generate accompanying BLoC (if not exists)
- `--with-appbar` - Include AppBar scaffold
- `--with-fab` - Include FloatingActionButton

## Basic Page Structure

**Input:** `/create-page TodoListPage`

**Output:** `presentation/feature/todo/page/todo_list_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoListPage extends StatelessWidget {
  const TodoListPage({super.key});

  static const String routeName = '/todo-list';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<TodoBloc>()..add(GetTodosEvent()),
      child: const TodoListView(),
    );
  }
}

class TodoListView extends StatelessWidget {
  const TodoListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.todoListTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TodoBloc>().add(GetTodosEvent());
            },
          ),
        ],
      ),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          return switch (state) {
            TodoInitial() => const SizedBox.shrink(),
            TodoLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            TodoLoaded(:final todos) => todos.isEmpty
                ? _buildEmptyState()
                : _buildTodoList(context, todos),
            TodoError(:final message) => _buildErrorState(context, message),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTodoDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox,
            size: AppDimens.iconLarge * 2,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: AppDimens.spacing16),
          Text(
            AppStrings.noTodosMessage,
            style: AppTextStyles.body1.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(BuildContext context, List<Todo> todos) {
    return ListView.builder(
      padding: EdgeInsets.all(AppDimens.spacing16),
      itemCount: todos.length,
      itemBuilder: (context, index) {
        final todo = todos[index];
        return TodoCard(
          todo: todo,
          onToggle: (id) {
            context.read<TodoBloc>().add(ToggleTodoEvent(id));
          },
          onDelete: (id) {
            context.read<TodoBloc>().add(DeleteTodoEvent(id));
          },
          onTap: () {
            // Navigate to details
            GoRouter.of(context).push('/todo/${todo.id}');
          },
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: AppDimens.iconLarge * 2,
            color: AppColors.error,
          ),
          SizedBox(height: AppDimens.spacing16),
          Text(
            message,
            style: AppTextStyles.body1.copyWith(
              color: AppColors.error,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppDimens.spacing24),
          ElevatedButton(
            onPressed: () {
              context.read<TodoBloc>().add(GetTodosEvent());
            },
            child: Text(AppStrings.retry),
          ),
        ],
      ),
    );
  }

  void _showAddTodoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<TodoBloc>(),
        child: AddTodoDialog(),
      ),
    );
  }
}
```

## Page with Details/Parameters

**Input:** `/create-page TodoDetailsPage --route=/todo/:id`

**Output:** `presentation/feature/todo/page/todo_details_page.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoDetailsPage extends StatelessWidget {
  const TodoDetailsPage({
    super.key,
    required this.todoId,
  });

  final String todoId;

  static const String routeName = '/todo/:id';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<TodoDetailsBloc>()
        ..add(LoadTodoDetailsEvent(todoId)),
      child: const TodoDetailsView(),
    );
  }
}

class TodoDetailsView extends StatelessWidget {
  const TodoDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.todoDetails),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEdit(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: BlocBuilder<TodoDetailsBloc, TodoDetailsState>(
        builder: (context, state) {
          return switch (state) {
            TodoDetailsInitial() => const SizedBox.shrink(),
            TodoDetailsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            TodoDetailsLoaded(:final todo) => _buildDetailsContent(todo),
            TodoDetailsError(:final message) => Center(
                child: Text(message),
              ),
          };
        },
      ),
    );
  }

  Widget _buildDetailsContent(Todo todo) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(AppDimens.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: todo.isCompleted,
                onChanged: (value) {
                  // Handle toggle
                },
              ),
              Expanded(
                child: Text(
                  todo.title,
                  style: AppTextStyles.heading2.copyWith(
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimens.spacing24),
          _buildInfoRow(
            AppStrings.createdAt,
            _formatDate(todo.createdAt),
          ),
          if (todo.description != null) ...[
            SizedBox(height: AppDimens.spacing16),
            Text(
              AppStrings.description,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: AppDimens.spacing8),
            Text(
              todo.description!,
              style: AppTextStyles.body1,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.body2,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _navigateToEdit(BuildContext context) {
    // Navigate to edit page
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.confirmDelete),
        content: Text(AppStrings.confirmDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<TodoDetailsBloc>().add(DeleteTodoEvent());
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              AppStrings.delete,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Router Integration

When creating a page, also update the router configuration:

**File:** `lib/core/router/app_router.dart`

```dart
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: TodoListPage.routeName,
      builder: (context, state) => const TodoListPage(),
    ),
    GoRoute(
      path: TodoDetailsPage.routeName,
      builder: (context, state) {
        final todoId = state.pathParameters['id']!;
        return TodoDetailsPage(todoId: todoId);
      },
    ),
  ],
);
```

## Page with TabBar

**Input:** `/create-page TodoTabsPage --with-tabs`

```dart
import 'package:flutter/material.dart';

class TodoTabsPage extends StatelessWidget {
  const TodoTabsPage({super.key});

  static const String routeName = '/todos';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.todos),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All', icon: Icon(Icons.list)),
              Tab(text: 'Active', icon: Icon(Icons.check_box_outline_blank)),
              Tab(text: 'Completed', icon: Icon(Icons.check_box)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AllTodosTab(),
            ActiveTodosTab(),
            CompletedTodosTab(),
          ],
        ),
      ),
    );
  }
}
```

## Page with Bottom Navigation

**Input:** `/create-page MainPage --with-bottom-nav`

```dart
import 'package:flutter/material.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  static const String routeName = '/main';

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final _pages = const [
    HomePage(),
    TodosPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Todos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

## Page Templates

### 1. List Page Template
- List of items with ListView.builder
- Pull-to-refresh
- FloatingActionButton for add
- Empty state
- Error state with retry

### 2. Details Page Template
- Single item display
- Edit/Delete actions
- Confirmation dialogs
- Back navigation

### 3. Form Page Template
- Form with validation
- TextFields with controllers
- Submit button
- Loading state during submission

### 4. Settings Page Template
- List of settings options
- Switches, dropdowns
- Sections with headers
- Save/Reset buttons

## Checklist

- ✅ Page created in `presentation/feature/[name]/page/`
- ✅ StatelessWidget with const constructor
- ✅ BlocProvider wraps view
- ✅ BLoC initialized with GetIt
- ✅ Initial event triggered
- ✅ BlocBuilder handles all states (Initial, Loading, Loaded, Error)
- ✅ Empty state implemented
- ✅ Error state with retry implemented
- ✅ Uses centralized resources (AppColors, AppDimens, AppStrings)
- ✅ Router updated with new route
- ✅ Route name constant defined
- ✅ Navigation properly integrated

## Best Practices

**DO:**
- Separate page (BlocProvider) from view (UI)
- Use const constructors
- Handle all BLoC states
- Use centralized resources
- Add semantic labels for accessibility
- Implement empty and error states
- Use switch expressions for state handling

**DON'T:**
- Put business logic in pages
- Hardcode strings, colors, dimensions
- Forget to handle error states
- Create BLoC inside build method
- Forget to dispose BLoC (handled by BlocProvider)

## File Structure

```
presentation/feature/todo/
├── bloc/
│   ├── todo_bloc.dart
│   ├── todo_event.dart
│   └── todo_state.dart
├── page/
│   ├── todo_list_page.dart        # List view
│   ├── todo_details_page.dart     # Details view
│   └── todo_form_page.dart        # Add/Edit form
└── widgets/
    ├── todo_card.dart
    └── add_todo_dialog.dart
```

## Related Documentation

- [Architecture Guide](../docs/flutter_architecture.md) - Page structure patterns
- [/create-bloc](create-bloc.md) - Generate BLoC for the page
- [/create-widget](create-widget.md) - Generate reusable widgets
- [/setup-navigation](setup-navigation.md) - Router configuration
- [CLAUDE.md](../CLAUDE.md) - Essential rules

---

**Version:** 1.0.0
**Last Updated:** 2025-11-01
