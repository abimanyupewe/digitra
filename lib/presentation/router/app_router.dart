import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/usage_permission_status.dart';
import '../apps/pages/apps_page.dart';
import '../dashboard/pages/home_page.dart';
import '../history/pages/history_page.dart';
import '../onboarding/pages/splash_page.dart';
import '../onboarding/pages/usage_access_page.dart';
import '../onboarding/pages/welcome_page.dart';
import '../providers/app_providers.dart';
import '../settings/pages/settings_page.dart';
import '../shell/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(onboardingCompletedProvider, (_, _) => refresh.value++);
  ref.listen(usagePermissionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      final onboarding = ref.read(onboardingCompletedProvider);
      final permission = ref.read(usagePermissionProvider);

      if (onboarding.isLoading) {
        return path == '/splash' ? null : '/splash';
      }

      if (onboarding.value != true) {
        if (path == '/welcome' || path == '/usage-access') return null;
        return '/welcome';
      }

      if (permission.isLoading) {
        return path == '/usage-access' ? null : '/splash';
      }

      if (permission.value != UsagePermissionStatus.granted) {
        return path == '/usage-access' ? null : '/usage-access';
      }

      if (path == '/splash' || path == '/welcome' || path == '/usage-access') {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/usage-access',
        builder: (context, state) => const UsageAccessPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
                routes: [
                  GoRoute(
                    path: 'apps',
                    builder: (context, state) => const AppsPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
