import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router/app_router.dart';
import 'state/todo_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const TodoApp());
}

/// Root application widget wiring theme, state scopes, and declarative routing.
class TodoApp extends StatefulWidget {
  const TodoApp({
    super.key,
    this.store,
    this.themeController,
    this.initialLocation = AppRoutes.list,
  });

  final TodoStore? store;
  final ThemeController? themeController;
  final String initialLocation;

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final TodoStore _store = widget.store ?? TodoStore();
  late final ThemeController _themeController =
      widget.themeController ?? ThemeController();
  late final GoRouter _router = createAppRouter(
    initialLocation: widget.initialLocation,
  );

  late final bool _ownsStore = widget.store == null;
  late final bool _ownsThemeController = widget.themeController == null;

  @override
  void dispose() {
    _router.dispose();
    if (_ownsStore) _store.dispose();
    if (_ownsThemeController) _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TodoScope(
      store: _store,
      child: ThemeScope(
        controller: _themeController,
        child: ListenableBuilder(
          listenable: _themeController,
          builder: (context, _) {
            return MaterialApp.router(
              title: 'Todo List',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: _themeController.themeMode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
