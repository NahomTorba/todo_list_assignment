import 'package:flutter/foundation.dart';

@immutable
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.note,
    this.dueDate,
    this.isDone = false,
  });

  final String id;
  final String title;
  final String? note;
  final DateTime? dueDate;
  final bool isDone;

  static const _sentinel = Object();

  Todo copyWith({
    String? id,
    String? title,
    Object? note = _sentinel,
    Object? dueDate = _sentinel,
    bool? isDone,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      note: identical(note, _sentinel) ? this.note : note as String?,
      dueDate: identical(dueDate, _sentinel)
          ? this.dueDate
          : dueDate as DateTime?,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Todo &&
        other.id == id &&
        other.title == title &&
        other.note == note &&
        other.dueDate == dueDate &&
        other.isDone == isDone;
  }

  @override
  int get hashCode => Object.hash(id, title, note, dueDate, isDone);
}
