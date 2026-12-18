import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/todo.dart';
import '../router/app_router.dart';
import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatting.dart';

/// Home screen displaying all todos, empty state, and theme controls.
class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = TodoScope.of(context);
    final themeController = ThemeScope.of(context);
    final todos = store.todos;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todos'),
        actions: <Widget>[
          if (todos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Chip(
                    key: ValueKey<String>(
                      '${store.completedCount}/${todos.length}',
                    ),
                    label: Text('${store.completedCount}/${todos.length} done'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ),
          IconButton(
            key: const Key('theme-toggle-button'),
            tooltip: _themeTooltip(themeController.themeMode),
            onPressed: themeController.cycleThemeMode,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                _themeIcon(themeController.themeMode),
                key: ValueKey<ThemeMode>(themeController.themeMode),
              ),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: todos.isEmpty
            ? _EmptyTodoState(
                key: const ValueKey<String>('empty-state'),
                onAddFirst: () => context.push(AppRoutes.newTodo),
              )
            : ListView.separated(
                key: const ValueKey<String>('todo-list'),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                itemCount: todos.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final todo = todos[index];
                  return _TodoListTile(
                    key: ValueKey<String>('todo-${todo.id}'),
                    todo: todo,
                    onToggleDone: () => store.toggleDone(todo.id),
                    onOpenDetail: () => context.push(AppRoutes.detail(todo.id)),
                    onDelete: () => store.deleteTodo(todo.id),
                    colorScheme: theme.colorScheme,
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-todo-fab'),
        tooltip: 'Add todo',
        onPressed: () => context.push(AppRoutes.newTodo),
        child: const Icon(Icons.add),
      ),
    );
  }

  static IconData _themeIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto_outlined,
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
  };

  static String _themeTooltip(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Theme: System (tap to switch)',
    ThemeMode.light => 'Theme: Light (tap to switch)',
    ThemeMode.dark => 'Theme: Dark (tap to switch)',
  };
}

class _EmptyTodoState extends StatelessWidget {
  const _EmptyTodoState({super.key, required this.onAddFirst});

  final VoidCallback onAddFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.checklist_rounded,
                  size: 36,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Nothing on your list yet',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Keep track of tasks and due dates in one place.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('add-first-todo-button'),
                onPressed: onAddFirst,
                icon: const Icon(Icons.add),
                label: const Text('Add your first todo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodoListTile extends StatelessWidget {
  const _TodoListTile({
    super.key,
    required this.todo,
    required this.onToggleDone,
    required this.onOpenDetail,
    required this.onDelete,
    required this.colorScheme,
  });

  final Todo todo;
  final VoidCallback onToggleDone;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dueDate = todo.dueDate;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: todo.isDone
            ? colorScheme.surfaceContainerLow
            : colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: todo.isDone
              ? colorScheme.outlineVariant.withValues(alpha: 0.4)
              : colorScheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onOpenDetail,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              children: <Widget>[
                AnimatedScale(
                  scale: todo.isDone ? 0.96 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: Checkbox(
                    value: todo.isDone,
                    onChanged: (_) => onToggleDone(),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: (textTheme.titleMedium ?? const TextStyle())
                            .copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: todo.isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: todo.isDone
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.onSurface,
                            ),
                        child: Text(todo.title),
                      ),
                      if (dueDate != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 14,
                              color: todo.isDone
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.primary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formatTodoDate(dueDate),
                              style: textTheme.bodySmall?.copyWith(
                                color: todo.isDone
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  key: Key('delete-todo-${todo.id}'),
                  tooltip: 'Delete todo',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
