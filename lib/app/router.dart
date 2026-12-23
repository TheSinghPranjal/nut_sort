import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/gameplay/presentation/screens/gameplay_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/island/presentation/screens/island_screen.dart';
import '../features/levels/presentation/providers/level_providers.dart';
import '../features/levels/presentation/screens/level_select_screen.dart';

Page<void> _page(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 260),
  transitionsBuilder: (_, animation, _, child) =>
      FadeTransition(opacity: animation, child: child),
);

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (_, state) => _page(state, const HomeScreen()),
      ),
      GoRoute(
        path: '/levels',
        pageBuilder: (_, state) => _page(state, const LevelSelectScreen()),
      ),
      GoRoute(
        path: '/island',
        pageBuilder: (_, state) => _page(state, const IslandScreen()),
      ),
      GoRoute(
        path: '/game/:level',
        // Locked or malformed levels can never be opened by address.
        redirect: (_, state) {
          final id = int.tryParse(state.pathParameters['level'] ?? '');
          final open =
              id != null &&
              ref.read(levelManagerProvider).exists(id) &&
              ref.read(progressProvider).isUnlocked(id);
          return open ? null : '/levels';
        },
        pageBuilder: (_, state) {
          final id = int.parse(state.pathParameters['level']!);
          return _page(state, GameplayScreen(key: ValueKey(id), levelId: id));
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
