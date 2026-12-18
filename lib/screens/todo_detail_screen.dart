import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/todo.dart';
import '../router/app_router.dart';
import '../state/todo_store.dart';
import '../utils/date_formatting.dart';

/// Detail screen for creating a new todo list with route (`/todo/new`) or editing one with the rout (`/todo/:id`).
class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({super.key, this.todoId});

  final String? todoId;

  bool get isNew => todoId == null;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  DateTime? _dueDate;
  bool _initialized = false;
  bool _notFound = false;
  bool _isSavingOrDeleting = false;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_handleTitleChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized || _isSavingOrDeleting) return;
    _initialized = true;

    if (!widget.isNew) {
      final todo = TodoScope.of(context).findById(widget.todoId!);
      if (todo == null) {
        _notFound = true;
      } else {
        _titleController.text = todo.title;
        _noteController.text = todo.note ?? '';
        _dueDate = todo.dueDate;
      }
    }
  }

  @override
  void dispose() {
    _titleController.removeListener(_handleTitleChanged);
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleTitleChanged() {
    setState(() {});
  }

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initial = _dueDate ?? DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(2000);
    final lastDate = DateTime(2100);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate)
          ? firstDate
          : (initial.isAfter(lastDate) ? lastDate : initial),
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null && mounted) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _clearDueDate() {
    setState(() {
      _dueDate = null;
    });
  }

  void _save() {
    if (!_canSave) return;
    _isSavingOrDeleting = true;

    final store = TodoScope.of(context);
    if (widget.isNew) {
      store.addTodo(
        title: _titleController.text,
        note: _noteController.text,
        dueDate: _dueDate,
      );
    } else {
      store.updateTodo(
        widget.todoId!,
        title: _titleController.text,
        note: _noteController.text,
        dueDate: _dueDate,
      );
    }
    _returnToList();
  }

  void _delete() {
    if (widget.isNew) return;
    _isSavingOrDeleting = true;
    TodoScope.of(context).deleteTodo(widget.todoId!);
    _returnToList();
  }

  void _returnToList() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Todo? existingTodo = !widget.isNew && !_isSavingOrDeleting
        ? TodoScope.of(context).findById(widget.todoId!)
        : null;

    if (!widget.isNew &&
        !_isSavingOrDeleting &&
        (_notFound || existingTodo == null)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo Detail')),
        body: _TodoNotFoundBody(onBack: _returnToList),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? 'New Todo' : 'Edit Todo'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: _returnToList,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    key: const Key('todo-title-field'),
                    controller: _titleController,
                    autofocus: widget.isNew,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'What needs to be done?',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('todo-note-field'),
                    controller: _noteController,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'Add extra context or details...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    key: const Key('todo-due-date-picker'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: _pickDueDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Due date (optional)',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          child: _dueDate != null
                              ? IconButton(
                                  key: const Key('clear-due-date-button'),
                                  tooltip: 'Clear due date',
                                  onPressed: _clearDueDate,
                                  icon: const Icon(Icons.close),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: AlignmentDirectional.centerStart,
                            children: <Widget>[
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                        child: Text(
                          _dueDate != null
                              ? formatTodoDate(_dueDate!)
                              : 'No due date',
                          key: ValueKey<DateTime?>(_dueDate),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: _dueDate != null
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    key: const Key('save-todo-button'),
                    onPressed: _canSave ? _save : null,
                    icon: const Icon(Icons.check),
                    label: const Text('Save'),
                  ),
                  if (!widget.isNew) ...<Widget>[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('delete-todo-detail-button'),
                      onPressed: _delete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error),
                      ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TodoNotFoundBody extends StatelessWidget {
  const _TodoNotFoundBody({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.search_off_rounded,
              size: 56,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Todo not found',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This todo may have been deleted or the link is invalid.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('not-found-back-button'),
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to list'),
            ),
          ],
        ),
      ),
    );
  }
}
