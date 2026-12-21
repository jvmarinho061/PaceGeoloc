import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app_router.dart';
import 'package:project/features/auth/domain/auth_user.dart';

void main() {
  const signedIn = AsyncData<AuthUser?>(AuthUser(id: '1'));
  const signedOut = AsyncData<AuthUser?>(null);

  test('espera a leitura da sessão', () {
    expect(
      redirectForSession(const AsyncLoading(), AppRoutes.home),
      AppRoutes.loading,
    );
  });

  test('leva ao login quando não há sessão', () {
    expect(redirectForSession(signedOut, AppRoutes.home), AppRoutes.login);
    expect(redirectForSession(signedOut, AppRoutes.loading), AppRoutes.login);
  });

  test('permite o login e o cadastro sem sessão', () {
    expect(redirectForSession(signedOut, AppRoutes.login), isNull);
    expect(redirectForSession(signedOut, AppRoutes.signUp), isNull);
  });

  test('leva ao login quando a leitura da sessão falha', () {
    final failed = AsyncError<AuthUser?>(Exception(), StackTrace.empty);

    expect(redirectForSession(failed, AppRoutes.home), AppRoutes.login);
  });

  test('leva à home quando há sessão', () {
    expect(redirectForSession(signedIn, AppRoutes.login), AppRoutes.home);
    expect(redirectForSession(signedIn, AppRoutes.signUp), AppRoutes.home);
    expect(redirectForSession(signedIn, AppRoutes.loading), AppRoutes.home);
    expect(redirectForSession(signedIn, AppRoutes.home), isNull);
  });

  test('protege as abas quando não há sessão', () {
    for (final tab in [
      AppRoutes.activity,
      AppRoutes.goals,
      AppRoutes.profile,
    ]) {
      expect(redirectForSession(signedOut, tab), AppRoutes.login, reason: tab);
      expect(redirectForSession(signedIn, tab), isNull, reason: tab);
    }
  });

  test('protege a contagem e a corrida quando não há sessão', () {
    for (final route in [AppRoutes.runCountdown, AppRoutes.run]) {
      expect(
        redirectForSession(signedOut, route),
        AppRoutes.login,
        reason: route,
      );
      expect(redirectForSession(signedIn, route), isNull, reason: route);
    }
  });
}
