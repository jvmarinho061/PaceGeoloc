import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'features/auth/auth_providers.dart';
import 'features/auth/domain/auth_user.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/sign_up_page.dart';
import 'features/home/presentation/home_page.dart';

export 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<AsyncValue<AuthUser?>>(const AsyncLoading());
  ref.listen(
    authSessionProvider,
    (_, next) => session.value = next,
    fireImmediately: true,
  );

  final router = GoRouter(
    refreshListenable: session,
    redirect: (_, state) =>
        redirectForSession(session.value, state.matchedLocation),
    routes: [
      GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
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

String? redirectForSession(AsyncValue<AuthUser?> session, String location) {
  if (!session.hasValue && !session.hasError) return AppRoutes.loading;

  final isAuthRoute = switch (location) {
    AppRoutes.login || AppRoutes.signUp => true,
    _ => false,
  };
  if (session.value == null) return isAuthRoute ? null : AppRoutes.login;

  return isAuthRoute || location == AppRoutes.loading ? AppRoutes.home : null;
}
