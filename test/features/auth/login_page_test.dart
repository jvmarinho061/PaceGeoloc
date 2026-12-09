import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_failure.dart';
import 'package:project/features/auth/presentation/login_page.dart';
import 'package:project/features/auth/presentation/sign_up_page.dart';
import 'package:project/features/home/presentation/home_page.dart';

import 'fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  Future<void> pumpLogin(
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
  }

  Future<void> fillCredentials(WidgetTester tester) async {
    await tester.enterText(
      find.byType(TextFormField).first,
      ' ana@exemplo.com ',
    );
    await tester.enterText(find.byType(TextFormField).last, 'segredo');
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pump();
  }

  testWidgets('mostra os mesmos textos do design', (tester) async {
    await pumpLogin(tester);

    for (final text in [
      'PACE',
      'ACESSO À CONTA',
      'Bom ter você de volta',
      'E-mail',
      'voce@exemplo.com',
      'Senha',
      'Digite sua senha',
      'Esqueceu a senha?',
      'Entrar',
      'ou',
      'Continuar com o Google',
      'Não tem conta?',
      'Criar conta',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('cabe em uma tela estreita', (tester) async {
    await pumpLogin(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });

  testWidgets('cabe com o texto ampliado pelo sistema', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpLogin(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });

  testWidgets('identifica os campos para leitores de tela', (tester) async {
    await pumpLogin(tester);

    for (final (index, label) in ['E-mail', 'Senha'].indexed) {
      final field = tester.getSemantics(find.byType(EditableText).at(index));

      expect(field, isSemantics(isTextField: true));
      expect(field.label, contains(label));
    }
  });

  testWidgets('leva à home quando o login é concluído', (tester) async {
    repository.answer = () async => repository.startSession();
    await pumpLogin(tester);

    await fillCredentials(tester);
    await tap(tester, 'Entrar');
    await tester.pumpAndSettle();

    expect(repository.calls, ['entrar ana@exemplo.com segredo']);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });

  testWidgets('leva à home ao entrar com o Google', (tester) async {
    repository.answer = () async => repository.startSession();
    await pumpLogin(tester);

    await tap(tester, 'Continuar com o Google');
    await tester.pumpAndSettle();

    expect(repository.calls, ['google']);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('não envia credenciais inválidas', (tester) async {
    await pumpLogin(tester);

    await tap(tester, 'Entrar');

    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
    expect(repository.calls, isEmpty);
  });

  testWidgets('mostra a falha e permite tentar de novo', (tester) async {
    repository.answer = () async => throw AuthFailure.invalidCredentials;
    await pumpLogin(tester);

    await fillCredentials(tester);
    await tap(tester, 'Entrar');
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);

    await tap(tester, 'Entrar');
    expect(repository.calls, hasLength(2));
  });

  testWidgets('ignora outros toques durante o envio', (tester) async {
    final request = Completer<void>();
    repository.answer = () => request.future;
    await pumpLogin(tester);

    await fillCredentials(tester);
    await tap(tester, 'Entrar');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tap(tester, 'Continuar com o Google');
    await tap(tester, 'Esqueceu a senha?');
    expect(repository.calls, hasLength(1));

    request.complete();
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('redefine a senha só com o e-mail preenchido', (tester) async {
    await pumpLogin(tester);

    await tap(tester, 'Esqueceu a senha?');
    expect(repository.calls, isEmpty);
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'ana@exemplo.com');
    await tap(tester, 'Esqueceu a senha?');
    await tester.pumpAndSettle();

    expect(repository.calls, ['redefinir ana@exemplo.com']);
    expect(find.textContaining('você receberá um link'), findsOneWidget);
  });

  testWidgets('mostra e oculta a senha', (tester) async {
    await pumpLogin(tester);
    bool isObscured() =>
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText;
    expect(isObscured(), isTrue);

    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pump();
    expect(isObscured(), isFalse);

    await tester.tap(find.byTooltip('Ocultar senha'));
    await tester.pump();
    expect(isObscured(), isTrue);
  });

  testWidgets('leva ao cadastro', (tester) async {
    await pumpLogin(tester);

    await tap(tester, 'Criar conta');
    await tester.pumpAndSettle();

    expect(find.byType(SignUpPage), findsOneWidget);
    expect(find.byType(LoginPage), findsNothing);
  });
}
