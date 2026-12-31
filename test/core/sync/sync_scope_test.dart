import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/sync/sync_scheduler.dart';
import 'package:project/core/sync/sync_scope.dart';

void main() {
  testWidgets('sincroniza todos ao voltar para o app', (tester) async {
    final runs = [0, 0];
    final providers = [
      for (final index in [0, 1])
        Provider<SyncScheduler?>(
          (ref) => SyncScheduler(() async {
            runs[index]++;
            return true;
          }),
        ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        child: SyncScope(providers: providers, child: const SizedBox()),
      ),
    );
    expect(runs, [0, 0]);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();

    expect(runs, [1, 1]);
  });
}
