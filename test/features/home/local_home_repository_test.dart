import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/home/data/in_memory_home_repository.dart';
import 'package:project/features/home/data/local_home_repository.dart';
import 'package:project/features/home/home_providers.dart';

import '../activity/activity_fixtures.dart';
import '../activity/fake_activity_local_data_source.dart';

void main() {
  final today = DateTime(2026, 12, 28, 9);

  late FakeActivityLocalDataSource local;

  setUp(() {
    local = FakeActivityLocalDataSource();
  });

  LocalHomeRepository repository() =>
      LocalHomeRepository(local, clock: () => today);

  test('usa a corrida mais recente como última corrida', () async {
    await local.saveActivity(
      activity(id: 'antiga', startedAt: DateTime(2026, 12, 20, 7)),
    );
    await local.saveActivity(
      activity(
        id: 'nova',
        title: 'Corrida',
        startedAt: DateTime(2026, 12, 27, 7, 12),
        distanceInMeters: 5000,
        durationInSeconds: 1800,
        averagePace: 360,
      ),
    );

    final summary = await repository().fetchSummary();

    final lastRun = summary.lastRun!;
    expect(lastRun.title, 'Corrida');
    expect(lastRun.startedAt, DateTime(2026, 12, 27, 7, 12));
    expect(lastRun.distanceKm, 5);
    expect(lastRun.duration, const Duration(minutes: 30));
    expect(lastRun.averagePace, const Duration(minutes: 6));
    expect(summary.today, today);
  });

  test('sem ritmo salvo (zero), a última corrida não tem ritmo', () async {
    await local.saveActivity(
      activity(
        id: 'curta',
        distanceInMeters: 20,
        durationInSeconds: 8,
        averagePace: 0,
      ),
    );

    final lastRun = (await repository().fetchSummary()).lastRun!;

    expect(lastRun.averagePace, isNull);
    expect(lastRun.distanceKm, closeTo(0.02, 0.0001));
  });

  test('sem atividades, não há última corrida', () async {
    final summary = await repository().fetchSummary();

    expect(summary.lastRun, isNull);
  });

  test('semana, meta e nome continuam vindo dos dados de exemplo', () async {
    await local.saveActivity(activity(id: 'a1'));

    final summary = await repository().fetchSummary();
    final sample = await const InMemoryHomeRepository().fetchSummary();

    expect(summary.runnerName, sample.runnerName);
    expect(summary.week.targetKm, sample.week.targetKm);
    expect(summary.week.runs, hasLength(sample.week.runs.length));
    expect(summary.monthlyGoal.targetKm, sample.monthlyGoal.targetKm);
  });

  test('sem conta, a Home usa os dados de exemplo', () async {
    final container = ProviderContainer(
      overrides: [activityLocalDataSourceProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);

    expect(
      container.read(homeRepositoryProvider),
      isA<InMemoryHomeRepository>(),
    );
  });

  test('com conta, a Home lê o SQLite local', () {
    final container = ProviderContainer(
      overrides: [activityLocalDataSourceProvider.overrideWithValue(local)],
    );
    addTearDown(container.dispose);

    expect(container.read(homeRepositoryProvider), isA<LocalHomeRepository>());
  });
}
