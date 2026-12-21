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

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pump();
  }

  // Abre o app sem sessão e segue o convite do login, como o usuário faz.
  Future<void> pumpSignUp(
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
    await tap(tester, 'Criar conta');
    await tester.pumpAndSettle();
  }

  Finder field(int index) => find.byType(TextFormField).at(index);

  Future<void> fillForm(WidgetTester tester) async {
    await tester.enterText(field(0), ' Ana ');
    await tester.enterText(field(1), ' ana@exemplo.com ');
    await tester.enterText(field(2), 'segredo123');
  }

  testWidgets('mostra os mesmos textos do design', (tester) async {
    await pumpSignUp(tester);

    for (final text in [
      'PACE',
      'CADASTRO',
      'Crie sua conta',
      'Registre suas corridas e acompanhe suas metas com o Pace.',
      'Nome',
      'Como você quer ser chamado?',
      'E-mail',
      'voce@exemplo.com',
      'Senha',
      'Crie uma senha',
      'Use pelo menos 8 caracteres.',
      'Criar conta',
      'ou',
      'Continuar com o Google',
      'Já tem conta?',
      'Entrar',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('cabe em uma tela estreita', (tester) async {
    await pumpSignUp(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });

  testWidgets('cabe com o texto ampliado pelo sistema', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpSignUp(tester, size: const Size(320, 568));

    expect(tester.takeException(), isNull);
  });

  testWidgets('identifica os campos para leitores de tela', (tester) async {
    await pumpSignUp(tester);

    for (final (index, label) in ['Nome', 'E-mail', 'Senha'].indexed) {
      final semantics = tester.getSemantics(
        find.byType(EditableText).at(index),
      );

      expect(semantics, isSemantics(isTextField: true));
      expect(semantics.label, contains(label));
    }
  });

  testWidgets('não envia dados inválidos', (tester) async {
    await pumpSignUp(tester);
    await tester.enterText(field(2), 'curta');

    await tap(tester, 'Criar conta');

    expect(find.text('Informe seu nome.'), findsOneWidget);
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(
      find.text('A senha precisa ter pelo menos 8 caracteres.'),
      findsOneWidget,
    );
    expect(repository.calls, isEmpty);
  });

  testWidgets('leva à home quando o cadastro é concluído', (tester) async {
    repository.answer = () async => repository.startSession();
    await pumpSignUp(tester);

    await fillForm(tester);
    await tap(tester, 'Criar conta');
    await tester.pumpAndSettle();

    expect(repository.calls, ['cadastrar Ana ana@exemplo.com segredo123']);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(SignUpPage), findsNothing);
  });

  testWidgets('leva à home ao continuar com o Google', (tester) async {
    repository.answer = () async => repository.startSession();
    await pumpSignUp(tester);

    await tap(tester, 'Continuar com o Google');
    await tester.pumpAndSettle();

    expect(repository.calls, ['google']);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('avisa quando o e-mail já tem conta', (tester) async {
    repository.answer = () async => throw AuthFailure.emailAlreadyInUse;
    await pumpSignUp(tester);

    await fillForm(tester);
    await tap(tester, 'Criar conta');
    await tester.pumpAndSettle();

    expect(find.text('Já existe uma conta com este e-mail.'), findsOneWidget);
    expect(find.byType(SignUpPage), findsOneWidget);
  });

  testWidgets('ignora outros toques durante o envio', (tester) async {
    final request = Completer<void>();
    repository.answer = () => request.future;
    await pumpSignUp(tester);

    await fillForm(tester);
    await tap(tester, 'Criar conta');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tap(tester, 'Continuar com o Google');
    expect(repository.calls, hasLength(1));

    request.complete();
    await tester.pumpAndSettle();
    expect(find.text('Criar conta'), findsOneWidget);
  });

  testWidgets('volta ao login pela seta', (tester) async {
    await pumpSignUp(tester);

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(SignUpPage), findsNothing);
    // O login é a primeira página, então não tem para onde voltar.
    expect(find.byTooltip('Voltar'), findsNothing);
  });

  testWidgets('volta ao login', (tester) async {
    await pumpSignUp(tester);

    await tap(tester, 'Entrar');
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(SignUpPage), findsNothing);
  });
}
