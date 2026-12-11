import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/core/widgets/app_navigation_bar.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_failure.dart';
import 'package:project/features/auth/presentation/login_page.dart';
import 'package:project/features/profile/presentation/profile_page.dart';

import '../auth/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository()..startSession());

  Future<void> pumpProfile(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AppNavigationBar),
        matching: find.text('Perfil'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra os mesmos textos do design', (tester) async {
    await pumpProfile(tester);

    for (final text in [
      'Gerencie suas informações e preferências.',
      'INFORMAÇÕES DO PERFIL',
      'Dados do seu perfil',
      'Gerencie os dados do seu perfil',
      'PRIVACIDADE',
      'Privacidade e dados',
      'Gerencie suas permissões',
      'Sair da conta',
      'Encerrar sua sessão no Pace',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('cabe em uma tela estreita', (tester) async {
    await pumpProfile(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });

  testWidgets('cabe com o texto ampliado pelo sistema', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpProfile(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('sai da conta depois de confirmar', (tester) async {
    await pumpProfile(tester);

    await tap(tester, 'Sair da conta');
    expect(find.text('Sair da conta?'), findsOneWidget);
    await tap(tester, 'Sair');

    expect(repository.calls, ['sair']);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(ProfilePage), findsNothing);
  });

  testWidgets('continua na conta ao cancelar', (tester) async {
    await pumpProfile(tester);

    await tap(tester, 'Sair da conta');
    await tap(tester, 'Cancelar');

    expect(repository.calls, isEmpty);
    expect(find.text('Sair da conta?'), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('mostra a falha quando não consegue sair', (tester) async {
    repository.answer = () async => throw AuthFailure.network;
    await pumpProfile(tester);

    await tap(tester, 'Sair da conta');
    await tap(tester, 'Sair');

    expect(find.text('Sem conexão. Verifique sua internet.'), findsOneWidget);
    expect(find.byType(ProfilePage), findsOneWidget);
  });
}
