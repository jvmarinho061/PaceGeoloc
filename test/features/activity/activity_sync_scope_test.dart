import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/data/activity_sync_scheduler.dart';
import 'package:project/features/activity/presentation/activity_sync_scope.dart';

void main() {
  testWidgets('sincroniza ao voltar para o app', (tester) async {
    var runs = 0;
    final scheduler = ActivitySyncScheduler(() async {
      runs++;
      return true;
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [activitySyncProvider.overrideWithValue(scheduler)],
        child: const ActivitySyncScope(child: SizedBox()),
      ),
    );
    expect(runs, 0);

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

    expect(runs, 1);
  });
}
