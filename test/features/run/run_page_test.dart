import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/app_router.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_user.dart';
import 'package:project/features/run/domain/gps_signal.dart';
import 'package:project/features/run/presentation/map/mock_run_map.dart';
import 'package:project/features/run/presentation/map/run_map.dart';
import 'package:project/features/run/presentation/run_page.dart';
import 'package:project/features/run/presentation/widgets/run_controls.dart';
import 'package:project/features/run/presentation/widgets/run_header.dart';
import 'package:project/features/run/run_providers.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/data/activity_sync_scheduler.dart';

import '../activity/fake_activity_local_data_source.dart';
import 'fake_location_repository.dart';
import 'run_fixtures.dart';

void main() {
  late FakeLocationRepository location;
  late FakeActivityLocalDataSource local;
  late ActivitySyncScheduler sync;
  late int syncCalls;
  late DateTime now;

  setUp(() {
    location = FakeLocationRepository();
    local = FakeActivityLocalDataSource();
    syncCalls = 0;
    sync = ActivitySyncScheduler(() async {
      syncCalls++;
      return true;
    });
    addTearDown(sync.dispose);
    now = runStart;
  });

  Future<void> pumpRun(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    RunMapBuilder? mapBuilder,
    bool withAccount = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWithValue(
            const AsyncData(AuthUser(id: 'marina', name: 'Marina')),
          ),
          locationRepositoryProvider.overrideWithValue(location),
          clockProvider.overrideWithValue(() => now),
          // O mapa real depende do SDK nativo e tem os próprios testes.
          runMapBuilderProvider.overrideWithValue(
            mapBuilder ?? (data) => MockRunMap(data: data),
          ),
          activityLocalDataSourceProvider.overrideWithValue(
            withAccount ? local : null,
          ),
          activitySyncProvider.overrideWithValue(sync),
        ],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();
    ProviderScope.containerOf(tester.element(find.byType(PaceApp)))
        .read(appRouterProvider)
        .push(AppRoutes.run);
    await tester.pumpAndSettle();
  }

  Future<void> advanceTo(WidgetTester tester, int seconds) async {
    now = runStart.add(Duration(seconds: seconds));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> emit(WidgetTester tester, GpsSignal signal) async {
    location.emit(signal);
    await tester.pump();
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  // 2,48 km em trechos de 10 s, o ritmo do design.
  Future<void> runDesignDistance(WidgetTester tester) async {
    for (var step = 0; step <= 80; step++) {
      location.emit(GpsLocated(pointAt(meters: step * 31, seconds: step * 10)));
    }
    await tester.pump();
    await advanceTo(tester, 848);
  }

  testWidgets('começa zerada e buscando o GPS', (tester) async {
    await pumpRun(tester);

    for (final text in [
      'Corrida em andamento',
      'BUSCANDO GPS',
      'SEU PERCURSO',
      '0,00',
      '--',
      '00:00',
      'Pausar',
      'Encerrar',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('mostra os valores do design a partir do GPS', (tester) async {
    await pumpRun(tester);
    await runDesignDistance(tester);

    for (final text in ['GPS ATIVO', '2,48', '5:41', '14:08']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('pausar congela os valores e retomar continua', (tester) async {
    await pumpRun(tester);
    await runDesignDistance(tester);

    await tap(tester, 'Pausar');
    await advanceTo(tester, 2000);
    await emit(tester, GpsLocated(pointAt(meters: 9000, seconds: 2000)));
    expect(find.text('Corrida pausada'), findsOneWidget);
    expect(find.text('2,48'), findsOneWidget);
    expect(find.text('14:08'), findsOneWidget);

    await tap(tester, 'Retomar');
    await advanceTo(tester, 2010);
    expect(find.text('14:18'), findsOneWidget);
    expect(find.text('2,48'), findsOneWidget);
  });

  testWidgets('o selo pede a permissão de novo', (tester) async {
    await pumpRun(tester);
    await emit(tester, const GpsUnavailable(GpsIssue.permissionDenied));

    await tap(tester, 'SEM PERMISSÃO');

    expect(location.watchCount, 2);
    expect(location.openedSettings, isEmpty);
  });

  testWidgets('o selo abre as configurações e tenta de novo na volta', (
    tester,
  ) async {
    void resume() {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    await pumpRun(tester);
    await emit(tester, const GpsUnavailable(GpsIssue.serviceDisabled));

    // O diálogo de permissão também retoma o app: isso não repete a pergunta.
    resume();
    expect(location.watchCount, 1);

    await tap(tester, 'GPS DESLIGADO');
    expect(location.openedSettings, [GpsIssue.serviceDisabled]);

    resume();
    await tester.pump();
    expect(location.watchCount, 2);
  });

  testWidgets('encerrar pede confirmação e solta o GPS', (tester) async {
    await pumpRun(tester);

    await tap(tester, 'Encerrar');
    await tap(tester, 'Cancelar');
    expect(find.byType(RunPage), findsOneWidget);
    expect(location.isWatched, isTrue);
    expect(local.activities, isEmpty);

    await tap(tester, 'Encerrar');
    expect(find.text('A corrida será salva no seu histórico.'), findsOneWidget);
    await tap(tester, 'Encerrar corrida');
    expect(find.byType(RunPage), findsNothing);
    expect(find.text('Olá, Marina.'), findsOneWidget);
    expect(location.isWatched, isFalse);
  });

  testWidgets('encerrar salva a corrida, os pontos e sincroniza', (
    tester,
  ) async {
    await pumpRun(tester);
    await runDesignDistance(tester);

    await tap(tester, 'Encerrar');
    await tap(tester, 'Encerrar corrida');

    expect(local.activities, hasLength(1));
    final saved = local.activities.single;
    expect(saved.userId, 'marina');
    expect(saved.title, 'Corrida');
    expect(saved.status, 'finished');
    expect(saved.startedAt, runStart);
    expect(saved.distanceInMeters, closeTo(2480, 1));
    expect(saved.durationInSeconds, 848);
    expect(saved.averagePace, closeTo(848 / 2.48, 0.5));
    expect(saved.averageSpeed, closeTo(2480 / 848, 0.01));

    expect(local.points, hasLength(81));
    expect(
      local.points.map((point) => point.sequence),
      List.generate(81, (index) => index),
    );
    expect(
      local.points.every((point) => point.activityId == saved.activityId),
      isTrue,
    );
    expect(syncCalls, 1);

    // A Home lê a corrida salva, com distância, ritmo e tempo.
    expect(find.text('Última corrida'), findsOneWidget);
    for (final text in ['2,5 km', '5:41 /km', '14 min']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('sem conta, não salva e avisa sem quebrar', (tester) async {
    await pumpRun(tester, withAccount: false);
    await runDesignDistance(tester);

    await tap(tester, 'Encerrar');
    await tap(tester, 'Encerrar corrida');

    expect(tester.takeException(), isNull);
    expect(local.activities, isEmpty);
    expect(local.points, isEmpty);
    expect(syncCalls, 0);
    expect(
      find.text('Não foi possível salvar: entre na sua conta.'),
      findsOneWidget,
    );
    expect(find.text('Olá, Marina.'), findsOneWidget);
  });

  testWidgets('o voltar do sistema também pede confirmação', (tester) async {
    await pumpRun(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Encerrar a corrida?'), findsOneWidget);
    expect(find.byType(RunPage), findsOneWidget);
  });

  testWidgets('entrega o percurso e a câmera a qualquer mapa', (tester) async {
    late RunMapData data;
    await pumpRun(
      tester,
      mapBuilder: (value) {
        data = value;
        return const SizedBox.expand();
      },
    );
    expect(data.currentPosition, isNull);

    final point = pointAt(meters: 0, seconds: 0);
    await emit(tester, GpsLocated(point));
    expect(data.currentPosition, point);
    expect(data.segments, [
      [point],
    ]);

    data.onFollowingChanged(false);
    await tester.pump();
    expect(data.isFollowing, isFalse);

    await tester.tap(find.byTooltip('Centralizar localização'));
    await tester.pump();
    expect(data.isFollowing, isTrue);
  });

  testWidgets('só o percurso e a posição reconstroem o mapa', (tester) async {
    var builds = 0;
    await pumpRun(
      tester,
      mapBuilder: (_) {
        builds++;
        return const SizedBox.expand();
      },
    );
    await emit(tester, GpsLocated(pointAt(meters: 0, seconds: 0)));
    builds = 0;

    for (var second = 1; second <= 5; second++) {
      await advanceTo(tester, second);
    }
    expect(find.text('00:05'), findsOneWidget);
    await tap(tester, 'Pausar');
    await tap(tester, 'Retomar');
    expect(builds, 1, reason: 'retomar abre um trecho novo');

    await emit(tester, GpsLocated(pointAt(meters: 10, seconds: 6)));
    expect(builds, 2);
  });

  testWidgets('uma posição nova não reconstrói o cabeçalho nem os botões', (
    tester,
  ) async {
    await pumpRun(tester);
    await emit(tester, GpsLocated(pointAt(meters: 0, seconds: 0)));
    final header = tester.widget(find.byType(RunHeader));
    final controls = tester.widget(find.byType(RunControls));

    await emit(tester, GpsLocated(pointAt(meters: 20, seconds: 5)));
    await advanceTo(tester, 6);

    expect(find.text('0,02'), findsOneWidget);
    expect(tester.widget(find.byType(RunHeader)), same(header));
    expect(tester.widget(find.byType(RunControls)), same(controls));
  });

  for (final scale in [1.0, 1.35]) {
    testWidgets('cabe em uma tela estreita com texto a $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpRun(tester, size: const Size(320, 568));
      await advanceTo(tester, 3723);
      await emit(tester, const GpsUnavailable(GpsIssue.serviceDisabled));

      expect(tester.takeException(), isNull);
      expect(find.text('1:02:03'), findsOneWidget);
    });
  }
}
