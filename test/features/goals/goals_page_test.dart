import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project/app.dart';
import 'package:project/core/sync/sync_scheduler.dart';
import 'package:project/core/widgets/app_navigation_bar.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_user.dart';
import 'package:project/features/goals/domain/goal_period.dart';
import 'package:project/features/goals/goals_providers.dart';
import 'package:project/features/goals/presentation/widgets/add_goal_sheet.dart';
import 'package:project/features/home/data/in_memory_home_repository.dart';
import 'package:project/features/home/home_providers.dart';

import 'fake_goal_repository.dart';

void main() {
  Finder tab(String label) => find.descendant(
    of: find.byType(AppNavigationBar),
    matching: find.text(label),
  );

  Future<void> pumpGoals(
    WidgetTester tester,
    FakeGoalRepository repository, {
    Size size = const Size(390, 844),
    SyncScheduler? sync,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          goalRepositoryProvider.overrideWithValue(repository),
          goalSyncProvider.overrideWithValue(sync),
          // A Início, usada para conferir a meta, não pode depender do banco.
          homeRepositoryProvider.overrideWithValue(
            const InMemoryHomeRepository(),
          ),
          authSessionProvider.overrideWithValue(
            const AsyncData(AuthUser(id: 'marina')),
          ),
        ],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(tab('Metas'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('mostra os mesmos valores do design', (tester) async {
    await pumpGoals(tester, FakeGoalRepository.all());

    for (final text in [
      'Adicionar meta',
      'SEU TREINO, SUAS METAS',
      'Corra com um objetivo',
      'Minhas metas',
      'Por distância',
      'Novembro',
      '62 km de 80 km',
      '78%',
      '16–22 nov',
      '18,4 km de 25 km',
      '74%',
      'Hoje',
      '2,5 km de 5 km',
      '50%',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('sem metas, não mostra a lista', (tester) async {
    await pumpGoals(tester, FakeGoalRepository());

    expect(find.text('Corra com um objetivo'), findsOneWidget);
    expect(find.text('Minhas metas'), findsNothing);
  });

  testWidgets('o painel sobe de baixo e cobre a barra', (tester) async {
    await pumpGoals(tester, FakeGoalRepository());

    await tester.tap(find.text('Adicionar meta'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final start = tester.getTopLeft(find.byType(AddGoalSheet)).dy;
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(AddGoalSheet)).dy, lessThan(start));
    expect(tester.getBottomLeft(find.byType(AddGoalSheet)).dy, 844);
    expect(find.text('Qual meta você gostaria de adicionar?'), findsOneWidget);

    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(find.byType(AddGoalSheet), findsNothing);
  });

  testWidgets('cria a meta do período escolhido', (tester) async {
    final repository = FakeGoalRepository();
    await pumpGoals(tester, repository);

    await tap(tester, 'Adicionar meta');
    await tap(tester, 'Meta semanal');
    await tester.enterText(find.byType(TextField), '18,5');
    await tap(tester, 'Salvar meta');

    expect(repository.saved, [(GoalPeriod.weekly, 18.5)]);
    expect(find.byType(AddGoalSheet), findsNothing);
    expect(find.text('18,4 km de 18,5 km'), findsOneWidget);

    await tester.tap(tab('Início'));
    await tester.pumpAndSettle();
    expect(find.text('18,4 de 18,5 km nesta semana'), findsOneWidget);
  });

  testWidgets('salvar pede o envio sem esperar por ele', (tester) async {
    var runs = 0;
    final never = Completer<bool>();
    final sync = SyncScheduler(() {
      runs++;
      return never.future;
    });
    addTearDown(sync.dispose);
    await pumpGoals(tester, FakeGoalRepository(), sync: sync);

    await tap(tester, 'Adicionar meta');
    await tap(tester, 'Meta diária');
    await tester.enterText(find.byType(TextField), '5');
    await tap(tester, 'Salvar meta');

    expect(runs, 1);
    expect(find.byType(AddGoalSheet), findsNothing);
  });

  testWidgets('escolher de novo edita a distância', (tester) async {
    await pumpGoals(tester, FakeGoalRepository.sample());

    await tap(tester, 'Adicionar meta');
    // O card da página tem o mesmo título; o do painel vem por último.
    await tester.tap(find.text('Meta mensal').last);
    await tester.pumpAndSettle();

    expect(find.text('EDITAR META'), findsOneWidget);
    expect(find.widgetWithText(TextField, '80'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '50');
    await tap(tester, 'Salvar meta');

    expect(find.text('Meta mensal'), findsOneWidget);
    expect(find.text('124%'), findsOneWidget);
  });

  testWidgets('não salva distância vazia ou zero', (tester) async {
    final repository = FakeGoalRepository();
    await pumpGoals(tester, repository);
    await tap(tester, 'Adicionar meta');
    await tap(tester, 'Meta diária');

    for (final text in ['', '0']) {
      await tester.enterText(find.byType(TextField), text);
      await tap(tester, 'Salvar meta');
      expect(
        find.text('Informe uma distância maior que zero.'),
        findsOneWidget,
      );
    }
    expect(repository.saved, isEmpty);
  });

  testWidgets('mantém o painel aberto quando não consegue salvar', (
    tester,
  ) async {
    final repository = FakeGoalRepository();
    await pumpGoals(tester, repository);
    await tap(tester, 'Adicionar meta');
    await tap(tester, 'Meta diária');
    repository.failure = Exception('disco cheio');

    await tester.enterText(find.byType(TextField), '5');
    await tap(tester, 'Salvar meta');

    expect(find.text('Não foi possível salvar a meta.'), findsOneWidget);
    expect(find.byType(AddGoalSheet), findsOneWidget);
  });

  testWidgets('permite tentar novamente depois de um erro', (tester) async {
    final repository = FakeGoalRepository.sample()
      ..failure = Exception('sem banco');
    await pumpGoals(tester, repository);
    expect(find.text('Não foi possível carregar suas metas.'), findsOneWidget);

    repository.failure = null;
    await tap(tester, 'Tentar novamente');

    expect(find.text('62 km de 80 km'), findsOneWidget);
  });

  for (final (name, size, scale) in [
    ('tela estreita', const Size(320, 568), 1.0),
    ('texto ampliado', const Size(390, 844), 1.35),
    ('tela estreita com texto ampliado', const Size(320, 568), 1.35),
  ]) {
    testWidgets('a página e o painel cabem em $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpGoals(tester, FakeGoalRepository.all(), size: size);

      await tap(tester, 'Adicionar meta');
      expect(tester.takeException(), isNull);
      await tap(tester, 'Meta diária');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
