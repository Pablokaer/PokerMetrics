import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/bankroll/screens/bankroll_screen.dart';
import '../../features/performance/screens/performance_screen.dart';
import '../../features/tournaments/screens/tournaments_screen.dart';
import '../../features/tournaments/screens/add_tournament_screen.dart';
import '../../features/tournaments/screens/tournament_detail_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../shell/main_shell.dart';

const _storage = FlutterSecureStorage();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/bankroll',
    redirect: (context, state) async {
      final token = await _storage.read(key: 'access_token');
      final isAuth = token != null;
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register');

      if (!isAuth && !isAuthRoute) return '/login';
      if (isAuth && isAuthRoute) return '/bankroll';
      return null;
    },
    routes: [
      // Auth routes
      GoRoute(path: '/login',    builder: (ctx, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (ctx, _) => const RegisterScreen()),

      // App shell with bottom nav
      ShellRoute(
        builder: (ctx, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/bankroll',
            builder: (ctx, _) => const BankrollScreen(),
          ),
          GoRoute(
            path: '/performance',
            builder: (ctx, _) => const PerformanceScreen(),
          ),
          GoRoute(
            path: '/tournaments',
            builder: (ctx, _) => const TournamentsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (ctx, _) => const AddTournamentScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (ctx, state) => TournamentDetailScreen(
                  id: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/history',
            builder: (ctx, _) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (ctx, _) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
