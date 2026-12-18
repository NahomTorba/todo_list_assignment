import 'dart:collection';

import 'package:flutter/material.dart';

import '../models/todo.dart';

/// Holds and mutates the list of todos, notifying listeners on every change.
class TodoStore extends ChangeNotifier {
  TodoStore({List<Todo>? initialTodos})
    : _todos = List<Todo>.from(initialTodos ?? const []),
      _nextId = _computeInitialNextId(initialTodos);

  final List<Todo> _todos;
  int _nextId;

  static int _computeInitialNextId(List<Todo>? initialTodos) {
    if (initialTodos == null || initialTodos.isEmpty) return 1;
    var maxNumericId = 0;
    for (final todo in initialTodos) {
      final parsed = int.tryParse(todo.id);
      if (parsed != null && parsed > maxNumericId) {
        maxNumericId = parsed;
      }
    }
    return maxNumericId + 1;
  }

  UnmodifiableListView<Todo> get todos => UnmodifiableListView(_todos);

  int get completedCount => _todos.where((todo) => todo.isDone).length;

  Todo? findById(String id) {
    for (final todo in _todos) {
      if (todo.id == id) return todo;
    }
    return null;
  }

  Todo addTodo({required String title, String? note, DateTime? dueDate}) {
    final normalizedTitle = title.trim();
    final normalizedNote = _normalizeOptionalText(note);
    final todo = Todo(
      id: '${_nextId++}',
      title: normalizedTitle,
      note: normalizedNote,
      dueDate: _normalizeDate(dueDate),
    );
    _todos.add(todo);
    notifyListeners();
    return todo;
  }

  bool updateTodo(
    String id, {
    required String title,
    String? note,
    DateTime? dueDate,
  }) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index == -1) return false;

    _todos[index] = _todos[index].copyWith(
      title: title.trim(),
      note: _normalizeOptionalText(note),
      dueDate: _normalizeDate(dueDate),
    );
    notifyListeners();
    return true;
  }

  bool toggleDone(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index == -1) return false;

    final current = _todos[index];
    _todos[index] = current.copyWith(isDone: !current.isDone);
    notifyListeners();
    return true;
  }

  Todo? deleteTodo(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index == -1) return null;

    final removed = _todos.removeAt(index);
    notifyListeners();
    return removed;
  }

  static String? _normalizeOptionalText(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _normalizeDate(DateTime? date) {
    if (date == null) return null;
    return DateTime(date.year, date.month, date.day);
  }
}

/// Inherited scope exposing [TodoStore] down the widget tree.
class TodoScope extends InheritedNotifier<TodoStore> {
  const TodoScope({super.key, required TodoStore store, required super.child})
    : super(notifier: store);

  static TodoStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TodoScope>();
    assert(scope != null, 'No TodoScope found in widget tree');
    return scope!.notifier!;
  }
}
