import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'app_shell.dart';
import 'features/activity/presentation/activity_page.dart';
import 'features/auth/auth_providers.dart';
import 'features/auth/domain/auth_user.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/sign_up_page.dart';
import 'features/goals/presentation/goals_page.dart';
import 'features/home/presentation/home_page.dart';
import 'features/profile/presentation/profile_page.dart';
import 'features/run/presentation/run_countdown_page.dart';
import 'features/run/presentation/run_page.dart';

export 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final session = ValueNotifier<AsyncValue<AuthUser?>>(const AsyncLoading());
  ref.listen(
    authSessionProvider,
    (_, next) => session.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: session,
    redirect: (_, state) =>
        redirectForSession(session.value, state.matchedLocation),
    routes: [
      StatefulShellRoute(
        builder: (_, _, navigationShell) => navigationShell,
        navigatorContainerBuilder: (_, navigationShell, children) =>
            AppShell(navigationShell: navigationShell, children: children),
        branches: [
          for (final (path, page) in [
            (AppRoutes.home, const HomePage()),
            (AppRoutes.activity, const ActivityPage()),
            (AppRoutes.goals, const GoalsPage()),
            (AppRoutes.profile, const ProfilePage()),
          ])
            StatefulShellBranch(
              preload: true,
              routes: [GoRoute(path: path, builder: (_, _) => page)],
            ),
        ],
      ),
      GoRoute(
        path: AppRoutes.runCountdown,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          opaque: false,
          transitionDuration: const Duration(milliseconds: 180),
          reverseTransitionDuration: const Duration(milliseconds: 150),
          transitionsBuilder: _fadeTransition,
          child: const RunCountdownPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.run,
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, _) => const RunPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginPage(),
        routes: [
          GoRoute(
            path: AppRoutes.signUpSegment,
            builder: (_, _) => const SignUpPage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });

  return router;
});

Widget _fadeTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  return FadeTransition(opacity: animation, child: child);
}

String? redirectForSession(AsyncValue<AuthUser?> session, String location) {
  if (!session.hasValue && !session.hasError) return AppRoutes.loading;

  final isAuthRoute = switch (location) {
    AppRoutes.login || AppRoutes.signUp => true,
    _ => false,
  };
  if (session.value == null) return isAuthRoute ? null : AppRoutes.login;

  return isAuthRoute || location == AppRoutes.loading ? AppRoutes.home : null;
}
