---
name: Widgets (Reusable)
description: High-quality widgets with centralized resources and const constructors
version: 1.2.0
accepts_arguments: true
arguments:
  - name: widget_name
    description: Name of the Widget to create (e.g., PrimaryButton, TodoItem, UserCard)
    required: false
    type: string
---

# Reusable Widgets

Build widgets for reusability first, not just current screen.

## Command Usage

```
/create-widget PrimaryButton
/create-widget TodoItem
/create-widget UserCard
```

**Without argument:** `/create-widget` → Claude will prompt for the widget name

**Auto-generated files:**
- `presentation/widgets/[snake_case_name].dart` (reusable widget)
- Includes const constructor, parameter passing, centralized resource usage

## Principles

1. **Const constructors** - Prevents unnecessary rebuilds
2. **Pass everything as parameters** - Zero hardcoding
3. **Use centralized resources** - Colors, dimens, strings from AppColors, AppDimens, AppStrings
4. **Extract complex widgets** - Keep widgets <200 lines
5. **Stateless preferred** - Use StatefulWidget only when needed

## Reusable Widget Template

```dart
// presentation/widgets/primary_button.dart
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final double? width;
  final double? height;
  final TextStyle? textStyle;

  const PrimaryButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = AppDimens.buttonHeightMedium,
    this.textStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.onSurfaceLightest,
        ),
        child: isLoading
            ? const SizedBox(
                height: AppDimens.iconSizeMedium,
                width: AppDimens.iconSizeMedium,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.surface),
                ),
              )
            : Text(
                label,
                style: textStyle ?? AppTextStyles.bodyText,
              ),
      ),
    );
  }
}
```

## Usage Across Screens

```dart
// screens/todo/todo_page.dart
PrimaryButton(
  label: AppStrings.todoAddButton,
  onPressed: () => _showAddDialog(context),
)

// screens/user/user_page.dart
PrimaryButton(
  label: AppStrings.userSaveButton,
  onPressed: () => _saveUser(context),
)

// screens/profile/profile_page.dart
PrimaryButton(
  label: AppStrings.profileUpdateButton,
  onPressed: () => _updateProfile(context),
)
```

## Screen-Specific Widgets

Only create for this screen, one-off use:

```dart
// presentation/page/todo_page_internal.dart
/// Internal widget - only used in TodoPage, not reusable
class _TodoItemBuilder extends StatelessWidget {
  final Todo todo;
  final bool isSelected;

  const _TodoItemBuilder({
    required this.todo,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Complex logic specific to TodoPage only
    return ...;
  }
}
```

## Resource Usage

```dart
// ❌ Wrong - hardcoded colors/dimens
Container(
  color: Colors.blue,
  padding: EdgeInsets.all(16),
  child: Text('Hello', style: TextStyle(fontSize: 24)),
)

// ✅ Correct - centralized resources
Container(
  color: AppColors.primary,
  padding: EdgeInsets.all(AppDimens.spacing16),
  child: Text(
    AppStrings.appTitle,
    style: AppTextStyles.heading,
  ),
)
```

## Complete Example

```dart
// presentation/widgets/todo_item.dart
class TodoItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onCompletedChanged;

  const TodoItem({
    Key? key,
    required this.todo,
    required this.onTap,
    this.onDelete,
    this.onCompletedChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: AppDimens.spacing16,
        vertical: AppDimens.spacing8,
      ),
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (value) => onCompletedChanged?.call(value ?? false),
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(AppIcons.delete),
                onPressed: onDelete,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

// Usage
ListView.builder(
  itemCount: todos.length,
  itemBuilder: (context, index) => TodoItem(
    todo: todos[index],
    onTap: () => _navigateToDetail(context, todos[index]),
    onDelete: () => _deleteTodo(context, todos[index].id),
    onCompletedChanged: (value) => _toggleCompletion(context, todos[index].id, value),
  ),
)
```

## Widget Extraction Guide

Extract widget when:
- ✅ Used in multiple places
- ✅ Build method > 200 lines
- ✅ Complex layout logic
- ✅ Needs isolated state

Don't extract when:
- ❌ Used once
- ❌ Simple, <50 lines
- ❌ Tightly coupled to parent

## Checklist

- ✅ Const constructor
- ✅ Pass all values as parameters
- ✅ Use AppColors, AppDimens, AppStrings, AppIcons
- ✅ No hardcoded colors/strings/sizes
- ✅ StatelessWidget unless really needed
- ✅ Clear parameter names
- ✅ One responsibility per widget
- ✅ Extract when reused or >200 lines
