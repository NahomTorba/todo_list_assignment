import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_list_app/main.dart';
import 'package:todo_list_app/models/todo.dart';
import 'package:todo_list_app/state/todo_store.dart';
import 'package:todo_list_app/theme/app_theme.dart';
import 'package:todo_list_app/utils/date_formatting.dart';

void main() {
  group('TodoStore', () {
    test('adds, updates, toggles, and deletes todos', () {
      final store = TodoStore();
      expect(store.todos, isEmpty);

      final added = store.addTodo(
        title: '  Buy milk  ',
        note: '  2 liters  ',
        dueDate: DateTime(2026, 12, 20, 14, 30),
      );
      expect(store.todos.length, 1);
      expect(added.title, 'Buy milk');
      expect(added.note, '2 liters');
      expect(added.dueDate, DateTime(2026, 12, 20));
      expect(added.isDone, isFalse);

      expect(store.toggleDone(added.id), isTrue);
      expect(store.findById(added.id)?.isDone, isTrue);

      expect(
        store.updateTodo(
          added.id,
          title: 'Buy oat milk',
          note: '',
          dueDate: null,
        ),
        isTrue,
      );
      final updated = store.findById(added.id)!;
      expect(updated.title, 'Buy oat milk');
      expect(updated.note, isNull);
      expect(updated.dueDate, isNull);

      final deleted = store.deleteTodo(added.id);
      expect(deleted?.id, added.id);
      expect(store.todos, isEmpty);
      expect(store.findById(added.id), isNull);
    });
  });

  group('TodoApp widget & routing tests', () {
    testWidgets('empty state shows message and Add your first todo button', (
      tester,
    ) async {
      await tester.pumpWidget(const TodoApp());
      await tester.pumpAndSettle();

      expect(find.text('Nothing on your list yet'), findsOneWidget);
      expect(find.text('Add your first todo'), findsOneWidget);
      expect(find.byKey(const Key('add-todo-fab')), findsOneWidget);

      await tester.tap(find.byKey(const Key('add-first-todo-button')));
      await tester.pumpAndSettle();

      expect(find.text('New Todo'), findsOneWidget);
      expect(find.byKey(const Key('delete-todo-detail-button')), findsNothing);
    });

    testWidgets(
      'Save is disabled while title is empty, creates todo with due date, and displays on list',
      (tester) async {
        await tester.pumpWidget(const TodoApp());
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('add-todo-fab')));
        await tester.pumpAndSettle();

        FilledButton saveButton() =>
            tester.widget<FilledButton>(find.byKey(const Key('save-todo-button')));

        expect(saveButton().onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('todo-title-field')),
          '   ',
        );
        await tester.pump();
        expect(saveButton().onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('todo-title-field')),
          'Prepare presentation',
        );
        await tester.enterText(
          find.byKey(const Key('todo-note-field')),
          'Include architecture slides',
        );
        await tester.pump();
        expect(saveButton().onPressed, isNotNull);

        // Pick a due date via showDatePicker.
        await tester.tap(find.byKey(const Key('todo-due-date-picker')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        final now = DateTime.now();
        final expectedDate = formatTodoDate(
          DateTime(now.year, now.month, now.day),
        );
        expect(find.text(expectedDate), findsOneWidget);

        await tester.tap(find.byKey(const Key('save-todo-button')));
        await tester.pumpAndSettle();

        expect(find.text('Todos'), findsOneWidget);
        expect(find.text('Prepare presentation'), findsOneWidget);
        expect(find.text(expectedDate), findsOneWidget);
      },
    );

    testWidgets('checkbox toggles done state and strikes through title', (
      tester,
    ) async {
      final store = TodoStore(
        initialTodos: const <Todo>[
          Todo(id: '1', title: 'Write unit tests'),
        ],
      );

      await tester.pumpWidget(TodoApp(store: store));
      await tester.pumpAndSettle();

      Text titleText() => tester.widget<Text>(find.text('Write unit tests'));
      DefaultTextStyle titleStyle() => tester.widget<DefaultTextStyle>(
        find
            .ancestor(
              of: find.text('Write unit tests'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );

      expect(titleText().style?.decoration, isNull);
      expect(titleStyle().style.decoration, TextDecoration.none);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(store.findById('1')?.isDone, isTrue);
      expect(titleStyle().style.decoration, TextDecoration.lineThrough);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(store.findById('1')?.isDone, isFalse);
      expect(titleStyle().style.decoration, TextDecoration.none);
    });

    testWidgets(
      'tapping a todo opens detail screen, supports editing and deleting',
      (tester) async {
        final store = TodoStore(
          initialTodos: <Todo>[
            Todo(
              id: '42',
              title: 'Book flights',
              note: 'Window seat',
              dueDate: DateTime(2026, 12, 24),
            ),
          ],
        );

        await tester.pumpWidget(TodoApp(store: store));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Book flights'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Todo'), findsOneWidget);
        expect(find.text('Book flights'), findsOneWidget);
        expect(find.text('Window seat'), findsOneWidget);
        expect(find.text('Dec 24, 2026'), findsOneWidget);
        expect(
          find.byKey(const Key('delete-todo-detail-button')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const Key('todo-title-field')),
          'Book return flights',
        );
        await tester.tap(find.byKey(const Key('clear-due-date-button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('save-todo-button')));
        await tester.pumpAndSettle();

        expect(find.text('Book return flights'), findsOneWidget);
        expect(find.text('Dec 24, 2026'), findsNothing);

        // Open detail again and delete from detail screen.
        await tester.tap(find.text('Book return flights'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('delete-todo-detail-button')));
        await tester.pumpAndSettle();

        expect(find.text('Nothing on your list yet'), findsOneWidget);
        expect(store.todos, isEmpty);
      },
    );

    testWidgets('delete icon on list removes todo', (tester) async {
      final store = TodoStore(
        initialTodos: const <Todo>[
          Todo(id: '1', title: 'First task'),
          Todo(id: '2', title: 'Second task'),
        ],
      );

      await tester.pumpWidget(TodoApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete-todo-1')));
      await tester.pumpAndSettle();

      expect(find.text('First task'), findsNothing);
      expect(find.text('Second task'), findsOneWidget);
    });

    testWidgets('wrong id shows Todo not found', (tester) async {
      await tester.pumpWidget(
        const TodoApp(initialLocation: '/todo/non-existent-id'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Todo not found'), findsOneWidget);

      await tester.tap(find.byKey(const Key('not-found-back-button')));
      await tester.pumpAndSettle();

      expect(find.text('Todos'), findsOneWidget);
    });

    testWidgets('theme toggle cycles ThemeMode', (tester) async {
      final themeController = ThemeController();
      await tester.pumpWidget(TodoApp(themeController: themeController));
      await tester.pumpAndSettle();

      MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app().themeMode, ThemeMode.system);

      await tester.tap(find.byKey(const Key('theme-toggle-button')));
      await tester.pumpAndSettle();
      expect(app().themeMode, ThemeMode.light);

      await tester.tap(find.byKey(const Key('theme-toggle-button')));
      await tester.pumpAndSettle();
      expect(app().themeMode, ThemeMode.dark);
    });
  });
}
