import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:project/core/theme/app_theme.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/presentation/activity_page.dart';
import 'package:project/features/activity/presentation/widgets/run_history_card.dart';
import 'package:project/features/home/domain/run.dart';

import 'fake_activity_repository.dart';

void main() {
  Future<ProviderContainer> pumpHistory(
    WidgetTester tester,
    FakeActivityRepository repository, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [activityRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: AppTheme.dark, home: const ActivityPage()),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('mostra os mesmos valores do design', (tester) async {
    await pumpHistory(tester, FakeActivityRepository.sample());

    for (final text in [
      'Histórico de corridas',
      'Reveja seus treinos e acompanhe sua evolução.',
      'DISTÂNCIA NA SEMANA',
      '16–22 NOV',
      '18,4',
      '4',
      'Corridas',
      '5:42 /km',
      '1h 45 min',
      'Corridas registradas',
      'Mais recentes',
      'Corrida leve',
      '21 nov · 07:12',
      '2,5 km',
      '15 min',
      'Treino de ritmo',
      '34 min 10 s',
      'Corrida matinal',
      '24 min 21 s',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(tester.getSize(find.byType(RunHistoryCard).first).height, 74);
  });

  testWidgets('sem corridas, zera o resumo e avisa', (tester) async {
    await pumpHistory(tester, FakeActivityRepository());

    expect(find.text('Você ainda não registrou corridas.'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('--'), findsOneWidget);
    expect(find.text('0 min'), findsOneWidget);
    expect(find.text('Mais recentes'), findsNothing);
    expect(find.byType(RunHistoryCard), findsNothing);
  });

  testWidgets('permite tentar novamente depois de um erro', (tester) async {
    final repository = FakeActivityRepository.sample()
      ..failure = Exception('sem banco');
    await pumpHistory(tester, repository);
    expect(
      find.text('Não foi possível carregar suas corridas.'),
      findsOneWidget,
    );

    repository.failure = null;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('18,4'), findsOneWidget);
  });

  testWidgets('atualiza quando as atividades mudam e ao voltar ao app', (
    tester,
  ) async {
    final repository = FakeActivityRepository();
    final container = await pumpHistory(tester, repository);

    repository.runs = FakeActivityRepository.sample().runs;
    container.read(activityRevisionProvider.notifier).bump();
    await tester.pumpAndSettle();
    expect(find.text('18,4'), findsOneWidget);

    // Na semana seguinte o resumo zera e a lista continua.
    repository.today = DateTime(2026, 11, 23);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(find.text('23–29 NOV'), findsOneWidget);
    expect(find.text('18,4'), findsNothing);
    expect(find.text('Corrida leve'), findsOneWidget);
  });

  testWidgets('constrói só os cards próximos da tela', (tester) async {
    final repository = FakeActivityRepository([
      for (var i = 0; i < 500; i++)
        Run(
          title: 'Corrida $i',
          startedAt: DateTime(2025, 1, 1),
          distanceKm: 5,
          duration: const Duration(minutes: 30),
        ),
    ]);
    await pumpHistory(tester, repository);

    expect(tester.widgetList(find.byType(RunHistoryCard)).length, lessThan(20));
    expect(find.text('1 jan 2025 · 00:00'), findsWidgets);
  });

  for (final (name, size, scale) in [
    ('tela estreita', const Size(320, 568), 1.0),
    ('texto ampliado', const Size(390, 844), 1.35),
    ('tela estreita com texto ampliado', const Size(320, 568), 1.35),
  ]) {
    testWidgets('a página cabe em $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repository = FakeActivityRepository.sample();
      repository.runs = [
        ...repository.runs,
        Run(
          title: 'Corrida longa de preparação para a maratona',
          startedAt: DateTime(2025, 12, 28, 23, 59),
          distanceKm: 142.2,
          duration: const Duration(hours: 12, minutes: 5, seconds: 9),
        ),
      ];
      await pumpHistory(tester, repository, size: size);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(find.text('12h 05 min 09 s'), 200);
      expect(tester.takeException(), isNull);
    });
  }
}
