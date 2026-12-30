import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_user.dart';
import 'package:project/features/home/data/in_memory_home_repository.dart';
import 'package:project/features/home/home_providers.dart';
import 'package:project/features/home/presentation/home_page.dart';
import 'package:project/features/run/presentation/run_countdown_page.dart';
import 'package:project/features/run/presentation/run_page.dart';
import 'package:project/features/run/run_providers.dart';

import '../activity/fake_activity_local_data_source.dart';
import 'fake_location_repository.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(
            const InMemoryHomeRepository(),
          ),
          authSessionProvider.overrideWithValue(
            const AsyncData(AuthUser(id: 'marina', name: 'Marina')),
          ),
          locationRepositoryProvider.overrideWithValue(
            FakeLocationRepository(),
          ),
          activityLocalDataSourceProvider.overrideWithValue(
            FakeActivityLocalDataSource(),
          ),
          activitySyncProvider.overrideWithValue(null),
        ],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> startCountdown(WidgetTester tester) async {
    await tester.tap(find.text('Correr'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('conta de 3 a 1 sobre a home e abre a corrida', (tester) async {
    await pumpHome(tester);
    await startCountdown(tester);

    expect(find.byType(RunCountdownPage), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('2'), findsOneWidget);
    expect(find.byType(RunPage), findsNothing);

    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('1'), findsOneWidget);
    expect(find.byType(RunPage), findsNothing);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.byType(RunPage), findsOneWidget);
    expect(find.byType(RunCountdownPage), findsNothing);
  });

  testWidgets('a seta da corrida volta à home depois de confirmar', (
    tester,
  ) async {
    await pumpHome(tester);
    expect(find.byTooltip('Voltar'), findsNothing);

    await startCountdown(tester);
    await tester.pump(RunCountdownPage.duration);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.byType(RunPage), findsOneWidget);

    await tester.tap(find.text('Encerrar corrida'));
    await tester.pumpAndSettle();

    expect(find.byType(RunPage), findsNothing);
    expect(find.text('Olá, Marina.'), findsOneWidget);
    expect(find.byTooltip('Voltar'), findsNothing);
  });

  testWidgets('cabe em uma tela estreita com texto ampliado', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpHome(tester, size: const Size(320, 568));
    await startCountdown(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('voltar durante a contagem cancela o redirecionamento', (
    tester,
  ) async {
    await pumpHome(tester);
    await startCountdown(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(RunCountdownPage), findsNothing);
    expect(find.text('Olá, Marina.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(RunPage), findsNothing);
  });
}
