import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_user.dart';
import 'package:project/features/goals/goals_providers.dart';
import 'package:project/features/home/data/in_memory_home_repository.dart';
import 'package:project/features/home/domain/home_repository.dart';
import 'package:project/features/home/domain/home_summary.dart';
import 'package:project/features/home/domain/weekly_progress.dart';
import 'package:project/features/home/home_providers.dart';

import '../goals/fake_goal_repository.dart';

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository(this.fetch);

  Future<HomeSummary> Function() fetch;

  @override
  Future<HomeSummary> fetchSummary() => fetch();
}

void main() {
  const sample = InMemoryHomeRepository();

  Future<void> pumpHome(
    WidgetTester tester,
    HomeRepository repository, {
    Size size = const Size(390, 844),
    AuthUser user = const AuthUser(id: 'marina', name: 'Marina'),
    FakeGoalRepository? goals,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(repository),
          goalRepositoryProvider.overrideWithValue(
            goals ?? FakeGoalRepository.sample(),
          ),
          authSessionProvider.overrideWithValue(AsyncData(user)),
        ],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra os mesmos valores do design', (tester) async {
    await pumpHome(tester, sample);

    for (final text in [
      'SÁB, 21 NOV',
      'Olá, Marina.',
      '16–22 NOV',
      '18,4',
      '/ 25 km',
      '4 corridas',
      '74% da meta semanal',
      '5:42',
      '1h 45',
      '62 de 80 km em novembro',
      '78%',
      'Hoje, 07:12',
      '2,5 km',
      '15 min',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('sem metas, não mostra card de meta', (tester) async {
    await pumpHome(tester, sample, goals: FakeGoalRepository());

    expect(find.text('Meta mensal'), findsNothing);
    expect(find.text('Última corrida'), findsOneWidget);
  });

  testWidgets('empilha um card por meta abaixo das médias', (tester) async {
    await pumpHome(tester, sample, goals: FakeGoalRepository.all());

    for (final text in [
      '62 de 80 km em novembro',
      '18,4 de 25 km nesta semana',
      '2,5 de 5 km hoje',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    final tops = [
      for (final period in ['mensal', 'semanal', 'diária'])
        tester.getTopLeft(find.text('Meta $period')).dy,
    ];
    expect(tops[0], greaterThan(tester.getTopLeft(find.text('5:42')).dy));
    expect(tops[1], greaterThan(tops[0]));
    expect(tops[2], greaterThan(tops[1]));
  });

  testWidgets('erro nas metas não impede o resto da tela', (tester) async {
    final goals = FakeGoalRepository()..failure = Exception('sem banco');
    await pumpHome(tester, sample, goals: goals);

    expect(find.text('Olá, Marina.'), findsOneWidget);
    expect(find.text('Meta mensal'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cabe em uma tela estreita', (tester) async {
    await pumpHome(
      tester,
      sample,
      size: const Size(320, 568),
      goals: FakeGoalRepository.all(),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('cabe com o texto ampliado pelo sistema', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpHome(tester, sample, goals: FakeGoalRepository.all());

    expect(tester.takeException(), isNull);
  });

  testWidgets('funciona sem nenhuma corrida', (tester) async {
    final today = DateTime(2026, 11, 16);
    await pumpHome(
      tester,
      _FakeHomeRepository(
        () async => HomeSummary(
          today: today,
          week: WeeklyProgress(startDate: today, targetKm: 10, runs: const []),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('--'), findsOneWidget);
    expect(find.text('Última corrida'), findsNothing);
  });

  testWidgets('sem nome, usa a parte antes do @ do e-mail', (tester) async {
    await pumpHome(
      tester,
      sample,
      user: const AuthUser(id: 'ana', email: 'ana@exemplo.com'),
    );

    expect(find.text('Olá, ana.'), findsOneWidget);
  });

  testWidgets('sem nome nem e-mail, usa um nome genérico', (tester) async {
    await pumpHome(tester, sample, user: const AuthUser(id: 'ana'));

    expect(find.text('Olá, corredor.'), findsOneWidget);
  });

  testWidgets('permite tentar novamente depois de um erro', (tester) async {
    final repository = _FakeHomeRepository(() async => throw Exception());
    await pumpHome(tester, repository);
    expect(find.text('Não foi possível carregar seus dados.'), findsOneWidget);

    repository.fetch = sample.fetchSummary;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Marina.'), findsOneWidget);
  });
}
