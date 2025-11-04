---
name: Navigation with GoRouter
description: Declarative routing with nested navigation and bottom tabs (deep links optional)
version: 1.0.0
---

# Navigation with GoRouter

Type-safe, declarative navigation using GoRouter with support for nested routes and bottom navigation. Deep linking is optional and only included when explicitly requested.

## Dependencies

```yaml
dependencies:
  go_router: ^14.0.0
```

## Basic Setup

```dart
// presentation/router/app_router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    routes: [
      // Routes defined here
    ],
    errorBuilder: (context, state) => ErrorPage(error: state.error),
  );
}

// presentation/router/app_routes.dart
class AppRoutes {
  static const String home = '/';
  static const String todos = '/todos';
  static const String todoDetail = '/todos/:id';
  static const String profile = '/profile';
  static const String settings = '/settings';
}
```

## Route Structure

### Simple Routes

```dart
GoRoute(
  path: AppRoutes.home,
  name: 'home',
  builder: (context, state) => const HomePage(),
),

GoRoute(
  path: AppRoutes.todos,
  name: 'todos',
  builder: (context, state) => const TodosPage(),
),
```

### Routes with Parameters

```dart
GoRoute(
  path: AppRoutes.todoDetail, // '/todos/:id'
  name: 'todoDetail',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    return TodoDetailPage(todoId: id);
  },
),

// Navigation
context.push('/todos/123');
// or
context.pushNamed('todoDetail', pathParameters: {'id': '123'});
```

### Routes with Query Parameters

```dart
GoRoute(
  path: AppRoutes.search, // '/search'
  name: 'search',
  builder: (context, state) {
    final query = state.uri.queryParameters['q'] ?? '';
    final filter = state.uri.queryParameters['filter'] ?? 'all';
    return SearchPage(query: query, filter: filter);
  },
),

// Navigation
context.push('/search?q=flutter&filter=active');
// or
context.pushNamed('search', queryParameters: {
  'q': 'flutter',
  'filter': 'active',
});
```

## Nested Navigation

### Parent-Child Routes

```dart
GoRoute(
  path: '/todos',
  name: 'todos',
  builder: (context, state) => const TodosPage(),
  routes: [
    // Child route: /todos/:id
    GoRoute(
      path: ':id',
      name: 'todoDetail',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TodoDetailPage(todoId: id);
      },
      routes: [
        // Nested child: /todos/:id/edit
        GoRoute(
          path: 'edit',
          name: 'todoEdit',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return TodoEditPage(todoId: id);
          },
        ),
      ],
    ),
  ],
),
```

### ShellRoute for Persistent UI

Use `ShellRoute` to maintain a persistent UI element (like bottom navigation) across routes:

```dart
// presentation/router/app_router.dart
static final GoRouter router = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.todos,
          name: 'todos',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: TodosPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          name: 'profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfilePage(),
          ),
        ),
      ],
    ),
    // Routes outside shell (fullscreen)
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
  ],
);
```

## Bottom Navigation with Nested Routes

### StatefulShellRoute (Recommended for Bottom Tabs)

```dart
// presentation/router/app_router.dart
static final GoRouter router = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return BottomNavScaffold(navigationShell: navigationShell);
      },
      branches: [
        // Home Branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: 'home',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: HomePage(),
              ),
              routes: [
                GoRoute(
                  path: 'details/:id',
                  name: 'homeDetail',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return HomeDetailPage(id: id);
                  },
                ),
              ],
            ),
          ],
        ),
        // Todos Branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.todos,
              name: 'todos',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: TodosPage(),
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  name: 'todoDetail',
                  builder: (context, state) {
                    final id = state.pathParameters['id']!;
                    return TodoDetailPage(todoId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        // Profile Branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              name: 'profile',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ProfilePage(),
              ),
              routes: [
                GoRoute(
                  path: 'settings',
                  name: 'settings',
                  builder: (context, state) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
```

### Bottom Navigation Scaffold

```dart
// presentation/widgets/bottom_nav_scaffold.dart
class BottomNavScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BottomNavScaffold({
    required this.navigationShell,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box),
            label: 'Todos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

## Deep Linking (Optional - Only if Requested)

**⚠️ Skip this section unless deep linking is explicitly required**

Deep links allow external sources (web, emails, other apps) to open specific pages in your app.

### When to Use Deep Links

- Opening app from marketing emails/push notifications
- Sharing content between users
- Integration with web version
- OAuth/social login callbacks

### Android Setup

```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest>
  <application>
    <activity>
      <!-- Deep Links -->
      <intent-filter>
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />

        <!-- App Links (verified) -->
        <data
          android:scheme="https"
          android:host="myapp.com"
          android:pathPrefix="/todos" />

        <!-- Custom scheme -->
        <data
          android:scheme="myapp"
          android:host="todos" />
      </intent-filter>
    </activity>
  </application>
</manifest>
```

### iOS Setup

```xml
<!-- ios/Runner/Info.plist -->
<dict>
  <key>CFBundleURLTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeRole</key>
      <string>Editor</string>
      <key>CFBundleURLName</key>
      <string>com.example.myapp</string>
      <key>CFBundleURLSchemes</key>
      <array>
        <string>myapp</string>
      </array>
    </dict>
  </array>
</dict>
```

### Handling Deep Links in Router

```dart
// presentation/router/app_router.dart
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      // This route handles: https://myapp.com/todos/123
      // or: myapp://todos/123
      GoRoute(
        path: '/todos/:id',
        name: 'todoDetail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          // Extract query parameters if needed
          final source = state.uri.queryParameters['source'] ?? 'app';
          return TodoDetailPage(todoId: id, source: source);
        },
      ),
    ],
    // Handle invalid deep links
    redirect: (context, state) {
      // Example: Redirect to login if not authenticated
      final isAuthenticated = getIt<AuthService>().isAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLoginRoute) {
        return '/login?redirect=${state.matchedLocation}';
      }

      return null; // No redirect
    },
  );
}
```

### Testing Deep Links

```bash
# Android
adb shell am start -W -a android.intent.action.VIEW \
  -d "myapp://todos/123" com.example.myapp

# iOS Simulator
xcrun simctl openurl booted "myapp://todos/123"
```

## Navigation Guards & Redirects

### Authentication Guard

```dart
static final GoRouter router = GoRouter(
  initialLocation: AppRoutes.home,
  refreshListenable: authNotifier, // Rebuild router on auth changes
  redirect: (context, state) {
    final isAuthenticated = getIt<AuthService>().isAuthenticated;
    final isLoginRoute = state.matchedLocation == '/login';

    // Redirect to login if not authenticated
    if (!isAuthenticated && !isLoginRoute) {
      return '/login?redirect=${Uri.encodeComponent(state.matchedLocation)}';
    }

    // Redirect to home if authenticated and on login page
    if (isAuthenticated && isLoginRoute) {
      final redirect = state.uri.queryParameters['redirect'];
      return redirect ?? AppRoutes.home;
    }

    return null;
  },
  routes: [...],
);
```

### Route-Level Guards

```dart
GoRoute(
  path: '/admin',
  name: 'admin',
  redirect: (context, state) {
    final isAdmin = getIt<AuthService>().isAdmin;
    if (!isAdmin) {
      return AppRoutes.home;
    }
    return null;
  },
  builder: (context, state) => const AdminPage(),
),
```

## Navigation Methods

### Push Navigation

```dart
// Push route (adds to stack)
context.push('/todos/123');
context.pushNamed('todoDetail', pathParameters: {'id': '123'});

// Push and replace current route
context.pushReplacement('/todos/123');
context.pushReplacementNamed('todoDetail', pathParameters: {'id': '123'});
```

### Go Navigation

```dart
// Navigate to route (clears stack)
context.go('/todos/123');
context.goNamed('todoDetail', pathParameters: {'id': '123'});
```

### Pop Navigation

```dart
// Go back
context.pop();

// Go back with result
context.pop<String>('result');

// Pop until specific route
while (context.canPop()) {
  context.pop();
}
```

### Programmatic Navigation

```dart
// Get router instance
final router = GoRouter.of(context);

// Check if can pop
if (router.canPop()) {
  router.pop();
}

// Get current location
final currentLocation = GoRouterState.of(context).matchedLocation;
```

## Custom Page Transitions

```dart
GoRoute(
  path: '/todos/:id',
  name: 'todoDetail',
  pageBuilder: (context, state) {
    final id = state.pathParameters['id']!;

    return CustomTransitionPage(
      key: state.pageKey,
      child: TodoDetailPage(todoId: id),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Slide transition
        return SlideTransition(
          position: animation.drive(
            Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeInOut)),
          ),
          child: child,
        );
      },
    );
  },
),

// Fade transition
pageBuilder: (context, state) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: const TodosPage(),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
},

// No transition
pageBuilder: (context, state) {
  return NoTransitionPage(
    key: state.pageKey,
    child: const HomePage(),
  );
},
```

## Dependency Injection

```dart
// di/service_locator.dart
void setupDependencies() {
  // Register as Singleton
  getIt.registerSingleton<GoRouter>(AppRouter.router);
}

// Usage in widgets
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: getIt<GoRouter>(),
      title: 'My App',
    );
  }
}
```

## Testing Navigation

```dart
// test/presentation/router/app_router_test.dart
void main() {
  testWidgets('navigates to todo detail', (tester) async {
    final router = AppRouter.router;

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
      ),
    );

    // Navigate to detail
    router.push('/todos/123');
    await tester.pumpAndSettle();

    // Verify navigation
    expect(find.byType(TodoDetailPage), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/todos/123');
  });
}
```

## Common Patterns

### Modal/Dialog Navigation

```dart
// Show modal bottom sheet
await showModalBottomSheet(
  context: context,
  builder: (context) => const TodoFilterSheet(),
);

// Show dialog
await showDialog<String>(
  context: context,
  builder: (context) => const ConfirmDialog(),
);

// Navigate to fullscreen modal
GoRoute(
  path: '/add-todo',
  name: 'addTodo',
  pageBuilder: (context, state) {
    return MaterialPage(
      fullscreenDialog: true,
      child: const AddTodoPage(),
    );
  },
),
```

### Passing Complex Objects

```dart
// Using extra parameter
context.pushNamed(
  'todoEdit',
  pathParameters: {'id': '123'},
  extra: Todo(id: '123', title: 'Buy milk', isCompleted: false),
);

// Receiving in route
GoRoute(
  path: '/todos/:id/edit',
  name: 'todoEdit',
  builder: (context, state) {
    final todo = state.extra as Todo?;
    final id = state.pathParameters['id']!;
    return TodoEditPage(todo: todo, todoId: id);
  },
),
```

## File Structure

```
lib/
└── presentation/
    ├── router/
    │   ├── app_router.dart              # GoRouter configuration
    │   ├── app_routes.dart              # Route constants
    │   └── route_guards.dart            # Authentication/authorization guards
    ├── widgets/
    │   ├── bottom_nav_scaffold.dart     # Bottom navigation wrapper
    │   └── main_scaffold.dart           # ShellRoute wrapper
    └── pages/
        ├── home/
        │   └── home_page.dart
        ├── todos/
        │   ├── todos_page.dart
        │   └── todo_detail_page.dart
        └── profile/
            └── profile_page.dart
```

## Checklist

**Setup:**
- ✅ Add go_router dependency to pubspec.yaml
- ✅ Create AppRouter with GoRouter configuration
- ✅ Define route constants in AppRoutes
- ✅ Set initialLocation
- ✅ Register GoRouter in DI as Singleton
- ✅ Use MaterialApp.router with routerConfig

**Routes:**
- ✅ Use path parameters for IDs (:id)
- ✅ Use query parameters for optional filters
- ✅ Define named routes for type-safe navigation
- ✅ Add errorBuilder for 404 handling
- ✅ Use NoTransitionPage for bottom tab routes

**Nested Navigation:**
- ✅ Use ShellRoute for persistent UI
- ✅ Use StatefulShellRoute.indexedStack for bottom tabs
- ✅ Define nested routes in parent's routes array
- ✅ Each branch maintains independent navigation stack

**Deep Links (Optional - Only if Requested):**
- ⚠️ Configure AndroidManifest.xml with intent filters
- ⚠️ Configure Info.plist with URL schemes
- ⚠️ Test with adb/xcrun commands
- ⚠️ Handle query parameters in routes
- ⚠️ Implement redirect logic for invalid links

**Guards & Security:**
- ✅ Implement global redirect for authentication
- ✅ Use route-level redirects for authorization
- ✅ Use refreshListenable for dynamic guards
- ✅ Store redirect path for post-login navigation

**Best Practices:**
- ✅ Use context.go() for top-level navigation
- ✅ Use context.push() for stack-based navigation
- ✅ Avoid passing complex objects in URLs (use extra)
- ✅ Test all navigation flows
- ✅ Handle back button correctly
- ✅ Clear sensitive data on logout/navigation

## Common Mistakes

| ❌ Mistake | ✅ Fix | Why It Matters |
|-----------|--------|----------------|
| Using go() instead of push() | Use push() for details | Maintains navigation stack |
| Hardcoding routes | Use route constants | Type safety, refactoring |
| Passing objects in path params | Use extra parameter | Path params are strings only |
| Forgetting NoTransitionPage | Add for tab routes | Prevents animation between tabs |
| Using ShellRoute for tabs | Use StatefulShellRoute.indexedStack | Preserves tab state |
| Registering GoRouter as Factory | Register as Singleton | Router must be shared |
| Not handling deep link errors (if using deep links) | Add redirect logic | Graceful error handling |

## Debug Tips

```dart
// Enable debug logging
GoRouter(
  debugLogDiagnostics: true,
  // ...
);

// Print current route
print(GoRouterState.of(context).matchedLocation);
```

**Deep Link Testing (Optional):**

Only use these if you've implemented deep linking:

```bash
# Test deep links on Android
adb shell am start -W -a android.intent.action.VIEW \
  -d "myapp://todos/123" com.example.myapp

# Test deep links on iOS Simulator
xcrun simctl openurl booted "myapp://todos/123"
```
