import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/todo_detail_screen.dart';
import '../screens/todo_list_screen.dart';

/// Route paths used throughout the application.
abstract final class AppRoutes {
  static const String list = '/';
  static const String newTodo = '/todo/new';

  static String detail(String id) => '/todo/$id';
}

GoRouter createAppRouter({String initialLocation = AppRoutes.list}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.list,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const TodoListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.newTodo,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const TodoDetailScreen(),
        ),
      ),
      GoRoute(
        path: '/todo/:id',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: TodoDetailScreen(todoId: state.pathParameters['id']),
        ),
      ),
    ],
  );
}

CustomTransitionPage<void> _buildTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0.06, 0),
        end: Offset.zero,
      ).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}
