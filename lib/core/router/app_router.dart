// ============================================================
// FILE: lib/core/router/app_router.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:sanj/core/constants/app_constants.dart';
import 'package:sanj/features/home/ui/home_screen.dart';
import 'package:sanj/features/detail/ui/detail_screen.dart';
import 'package:sanj/features/player/ui/player_screen.dart';
import 'package:sanj/features/search/ui/search_screen.dart';

/// Centralised route paths.
abstract final class RoutePaths {
  static const String home = '/';
  static const String detail = '/detail/:id';
  static const String player = '/player/:id';
  static const String search = '/search';

  static String detailPath(int id) => '/detail/$id';
  static String playerPath(int id) => '/player/$id';
}

/// Application router — declarative GoRouter config.
final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,
  routes: <RouteBase>[
    GoRoute(
      path: RoutePaths.home,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const HomeScreen(),
        transitionsBuilder: _fadeTransition,
        transitionDuration: AppConstants.pageTransitionDuration,
      ),
    ),
    GoRoute(
      path: RoutePaths.detail,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id'] ?? '0');
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: DetailScreen(movieId: id),
          transitionsBuilder: _fadeTransition,
          transitionDuration: AppConstants.pageTransitionDuration,
        );
      },
    ),
    GoRoute(
      path: RoutePaths.player,
      pageBuilder: (context, state) {
        final id = int.parse(state.pathParameters['id'] ?? '0');
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: PlayerScreen(movieId: id),
          transitionsBuilder: _fadeTransition,
          transitionDuration: AppConstants.pageTransitionDuration,
        );
      },
    ),
    GoRoute(
      path: RoutePaths.search,
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const SearchScreen(),
        transitionsBuilder: _fadeTransition,
        transitionDuration: AppConstants.pageTransitionDuration,
      ),
    ),
  ],
);

Widget _fadeTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(opacity: animation, child: child);
}
