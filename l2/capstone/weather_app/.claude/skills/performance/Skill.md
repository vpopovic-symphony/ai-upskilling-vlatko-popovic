---
name: Performance Optimization
description: Flutter performance patterns - list builders, caching, memory management, and optimization techniques
version: 1.0.0
---

# Performance Optimization

Best practices for Flutter performance: efficient list rendering, image caching, memory management, and common optimization patterns.

## Core Principles

### 1. Measure Before Optimizing

```dart
// Use Performance Overlay
MaterialApp(
  showPerformanceOverlay: true,  // Shows FPS
  home: MyApp(),
);

// Use Timeline
import 'dart:developer' as developer;

developer.Timeline.startSync('ExpensiveOperation');
// Your code here
developer.Timeline.finishSync();
```

### 2. Target 60 FPS (16ms per frame)

- Build method < 16ms
- Animations smooth (no jank)
- Scrolling buttery smooth

---

## List Performance

### ❌ WRONG: Build All Items at Once

```dart
// BAD: Builds ALL widgets immediately
// Memory explosion for 10,000+ items
Column(
  children: todos.map((todo) => TodoCard(todo)).toList(),
)
```

**Impact:**
- High memory usage
- Slow initial render
- UI freezes
- App crash for large lists

### ✅ CORRECT: Use ListView.builder

```dart
// GOOD: Lazy loading, only builds visible items
ListView.builder(
  itemCount: todos.length,
  itemBuilder: (context, index) {
    return TodoCard(todos[index]);
  },
)
```

**When to Use:**
- 20+ items → Always use builder
- 50+ items → Critical
- 1000+ items → Absolutely required

### Optimized List with Keys

```dart
ListView.builder(
  itemCount: todos.length,
  // ✅ Use keys for stable identity
  itemBuilder: (context, index) {
    return TodoCard(
      key: ValueKey(todos[index].id),
      todo: todos[index],
    );
  },
  // ✅ Set cache extent for smoother scrolling
  cacheExtent: 100.0,
)
```

### Grid Performance

```dart
// ✅ Use GridView.builder for grids
GridView.builder(
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    childAspectRatio: 0.75,
  ),
  itemCount: products.length,
  itemBuilder: (context, index) {
    return ProductCard(products[index]);
  },
)
```

### Infinite Scroll / Pagination

```dart
class InfiniteListView extends StatefulWidget {
  @override
  State<InfiniteListView> createState() => _InfiniteListViewState();
}

class _InfiniteListViewState extends State<InfiniteListView> {
  final ScrollController _scrollController = ScrollController();
  List<Item> _items = [];
  bool _isLoading = false;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent * 0.9 &&
        !_isLoading) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final newItems = await _fetchItems(_page);

    setState(() {
      _items.addAll(newItems);
      _page++;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      itemCount: _items.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _items.length) {
          return const Center(child: CircularProgressIndicator());
        }
        return ItemCard(_items[index]);
      },
    );
  }
}
```

---

## Widget Optimization

### Use const Constructors

```dart
// ❌ BAD: Widget rebuilt every time
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),  // Created every build
      child: Text('Hello'),             // Created every build
    );
  }
}

// ✅ GOOD: const widgets cached
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),  // Cached
      child: Text('Hello'),             // Cached
    );
  }
}
```

### Extract Static Widgets

```dart
// ❌ BAD: Header rebuilt with list
class TodoPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Rebuilt every time list changes
        Container(
          padding: EdgeInsets.all(16.0),
          child: Text('My Todos'),
        ),
        Expanded(
          child: BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              // List rebuilds, header also rebuilds unnecessarily
              return ListView.builder(...);
            },
          ),
        ),
      ],
    );
  }
}

// ✅ GOOD: Header const, only list rebuilds
class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _Header(),  // const: never rebuilds
        Expanded(
          child: BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              // Only this rebuilds
              return ListView.builder(...);
            },
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: const Text('My Todos'),
    );
  }
}
```

### Avoid Rebuilding Entire Screen

```dart
// ❌ BAD: Entire screen rebuilds
BlocBuilder<TodoBloc, TodoState>(
  builder: (context, state) {
    return Scaffold(
      appBar: AppBar(title: Text('Todos')),  // Rebuilds unnecessarily
      body: ListView.builder(...),            // Rebuilds
      floatingActionButton: FloatingActionButton(...),  // Rebuilds unnecessarily
    );
  },
)

// ✅ GOOD: Only list rebuilds
Scaffold(
  appBar: AppBar(title: const Text('Todos')),  // const: never rebuilds
  body: BlocBuilder<TodoBloc, TodoState>(
    builder: (context, state) {
      return ListView.builder(...);  // Only this rebuilds
    },
  ),
  floatingActionButton: const FloatingActionButton(...),  // const: never rebuilds
)
```

---

## Image Performance

### Use cached_network_image

```yaml
dependencies:
  cached_network_image: ^3.3.0
```

```dart
// ❌ BAD: No caching, loads every time
Image.network('https://example.com/image.jpg')

// ✅ GOOD: Cached, loads once
CachedNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  placeholder: (context, url) => const CircularProgressIndicator(),
  errorWidget: (context, url, error) => const Icon(Icons.error),
  memCacheWidth: 400,  // Resize in memory
  memCacheHeight: 400,
)
```

### Image Resolution Optimization

```dart
// ✅ Load appropriate resolution
CachedNetworkImage(
  imageUrl: imageUrl,
  // Resize in memory to display size
  memCacheWidth: 200,  // Physical pixels
  memCacheHeight: 200,
  // Fade in smoothly
  fadeInDuration: const Duration(milliseconds: 300),
  // Use cached file
  cacheManager: DefaultCacheManager(),
)
```

### Precache Critical Images

```dart
class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Precache logo
    precacheImage(
      const AssetImage('assets/images/logo.png'),
      context,
    );

    // Precache profile image
    if (user.photoUrl != null) {
      precacheImage(
        CachedNetworkImageProvider(user.photoUrl!),
        context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(...);
  }
}
```

---

## Memory Management

### Dispose Controllers

```dart
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late TextEditingController _controller;
  late ScrollController _scrollController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _scrollController = ScrollController();
    _animationController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    // ✅ CRITICAL: Dispose all controllers
    _controller.dispose();
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(controller: _controller);
  }
}
```

### Cancel Subscriptions

```dart
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late StreamSubscription<int> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = someStream.listen((data) {
      // Handle data
    });
  }

  @override
  void dispose() {
    // ✅ CRITICAL: Cancel subscriptions
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

### Use AutoDispose for Streams

```dart
// ✅ With riverpod
final todoStreamProvider = StreamProvider.autoDispose<List<Todo>>((ref) {
  return todoRepository.watchTodos();
  // Auto-cancels when no longer used
});
```

---

## Build Method Optimization

### Avoid Heavy Computation in build()

```dart
// ❌ BAD: Expensive computation every build
class MyWidget extends StatelessWidget {
  final List<int> numbers;

  @override
  Widget build(BuildContext context) {
    // Called EVERY build (expensive!)
    final sum = numbers.reduce((a, b) => a + b);
    final average = sum / numbers.length;

    return Text('Average: $average');
  }
}

// ✅ GOOD: Compute once, cache result
class MyWidget extends StatelessWidget {
  final List<int> numbers;
  late final double average = _computeAverage();

  double _computeAverage() {
    final sum = numbers.reduce((a, b) => a + b);
    return sum / numbers.length;
  }

  @override
  Widget build(BuildContext context) {
    return Text('Average: $average');
  }
}
```

### Use useMemoized (with flutter_hooks)

```dart
import 'package:flutter_hooks/flutter_hooks.dart';

class MyWidget extends HookWidget {
  final List<int> numbers;

  @override
  Widget build(BuildContext context) {
    // ✅ Only recomputes when numbers change
    final average = useMemoized(
      () {
        final sum = numbers.reduce((a, b) => a + b);
        return sum / numbers.length;
      },
      [numbers],
    );

    return Text('Average: $average');
  }
}
```

---

## Debouncing & Throttling

### Search Input Debouncing

```dart
class SearchWidget extends StatefulWidget {
  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    // Cancel previous timer
    _debounce?.cancel();

    // ✅ Wait 500ms after user stops typing
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_controller.text);
    });
  }

  void _performSearch(String query) {
    // Actual search logic
    context.read<SearchBloc>().add(SearchEvent(query));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(controller: _controller);
  }
}
```

### BLoC Transformer for Debouncing

```dart
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:stream_transform/stream_transform.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc() : super(SearchInitial()) {
    // ✅ Debounce search events
    on<SearchEvent>(
      _onSearch,
      transformer: (events, mapper) =>
          events.debounceTime(const Duration(milliseconds: 500)).switchMap(mapper),
    );
  }

  Future<void> _onSearch(SearchEvent event, Emitter<SearchState> emit) async {
    // Search logic
  }
}
```

---

## Animation Performance

### Use AnimatedWidget

```dart
// ❌ BAD: Rebuilds entire widget
class MyWidget extends StatefulWidget {
  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(() {
        setState(() {});  // ❌ Rebuilds everything
      });
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: _controller.value,
      child: ExpensiveWidget(),  // Rebuilt every frame!
    );
  }
}

// ✅ GOOD: Only opacity changes
class FadeTransition extends AnimatedWidget {
  const FadeTransition({
    super.key,
    required Animation<double> animation,
    required this.child,
  }) : super(listenable: animation);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;
    return Opacity(
      opacity: animation.value,
      child: child,  // child not rebuilt
    );
  }
}
```

### Use RepaintBoundary

```dart
// ✅ Isolate expensive repaints
RepaintBoundary(
  child: AnimatedWidget(...),
)
```

---

## Lazy Initialization

### late final for Expensive Objects

```dart
class MyWidget extends StatelessWidget {
  // ❌ BAD: Created even if never used
  final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  // ✅ GOOD: Only created when accessed
  late final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
}
```

---

## Checklist

**List Performance:**
- ✅ Use ListView.builder for 20+ items
- ✅ Use GridView.builder for grids
- ✅ Add keys to list items
- ✅ Implement pagination for 100+ items

**Widget Optimization:**
- ✅ Use const constructors everywhere possible
- ✅ Extract static widgets
- ✅ Minimize BlocBuilder scope
- ✅ Avoid heavy computation in build()

**Image Performance:**
- ✅ Use cached_network_image
- ✅ Set memCacheWidth/Height
- ✅ Precache critical images

**Memory Management:**
- ✅ Dispose all controllers
- ✅ Cancel all subscriptions
- ✅ Use autoDispose for streams

**Build Performance:**
- ✅ useMemoized for expensive calculations
- ✅ Debounce user input
- ✅ Throttle frequent events

**Animation Performance:**
- ✅ Use AnimatedWidget
- ✅ Use RepaintBoundary
- ✅ Avoid setState in animations

---

## Performance Monitoring

### DevTools

```bash
flutter run --profile
# Then open DevTools to analyze performance
```

### Performance Overlay

```dart
MaterialApp(
  showPerformanceOverlay: true,
  home: MyApp(),
);
```

### Custom Performance Tracking

```dart
import 'dart:developer' as developer;

Future<void> loadData() async {
  developer.Timeline.startSync('LoadData');

  // Your code here

  developer.Timeline.finishSync();
}
```

---

## Related Documentation

- [Architecture Guide](../../docs/flutter_architecture.md) - Architecture patterns
- [CLAUDE.md](../../CLAUDE.md) - Essential rules

---

**Version:** 1.0.0
**Last Updated:** 2025-11-01
