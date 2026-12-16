import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/activity/data/activity_sync_scheduler.dart';

// testWidgets é usado pelo relógio falso: `pump` adianta os timers.
void main() {
  late int runs;
  late Future<bool> Function() answer;
  late ActivitySyncScheduler scheduler;

  setUp(() {
    runs = 0;
    answer = () async => true;
    scheduler = ActivitySyncScheduler(() {
      runs++;
      return answer();
    });
  });

  testWidgets('não repete quando nada ficou pendente', (tester) async {
    await scheduler.syncNow();
    await tester.pump(const Duration(hours: 1));

    expect(runs, 1);
  });

  testWidgets('repete com espera crescente até o limite', (tester) async {
    answer = () async => throw Exception('sem rede');
    await scheduler.syncNow();

    for (final minutes in [0.5, 1, 2, 4, 8, 15, 15]) {
      final before = runs;
      final delay = Duration(seconds: (minutes * 60).round());
      await tester.pump(delay - const Duration(seconds: 1));
      expect(runs, before, reason: 'antes de $minutes min');
      await tester.pump(const Duration(seconds: 1));
      expect(runs, before + 1, reason: 'depois de $minutes min');
    }

    scheduler.dispose();
  });

  testWidgets('repete quando sobra algo pendente e depois para', (
    tester,
  ) async {
    answer = () async => false;
    await scheduler.syncNow();
    answer = () async => true;

    await tester.pump(ActivitySyncScheduler.firstRetryDelay);
    await tester.pump(const Duration(hours: 1));

    expect(runs, 2);
  });

  testWidgets('pedidos durante a execução viram uma só repetição', (
    tester,
  ) async {
    final first = Completer<bool>();
    answer = () => first.future;
    final running = scheduler.syncNow();
    await scheduler.syncNow();
    await scheduler.syncNow();
    expect(runs, 1);

    answer = () async => true;
    first.complete(true);
    await running;

    expect(runs, 2);
  });

  testWidgets('descartado, não roda nem repete', (tester) async {
    answer = () async => false;
    await scheduler.syncNow();

    scheduler.dispose();
    await scheduler.syncNow();
    await tester.pump(const Duration(hours: 1));

    expect(runs, 1);
  });
}
