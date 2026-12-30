import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_routes.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../activity/activity_providers.dart';
import '../../activity/data/local/activity_entity.dart';
import '../../activity/data/local/activity_point_entity.dart';
import '../../auth/auth_providers.dart';
import '../../home/home_providers.dart';
import '../domain/run_summary.dart';
import '../run_providers.dart';
import 'run_store.dart';
import 'widgets/run_content.dart';
import 'widgets/run_controls.dart';
import 'widgets/run_header.dart';
import 'widgets/run_map_card.dart';
import 'widgets/run_metrics.dart';

class RunPage extends ConsumerStatefulWidget {
  const RunPage({super.key});

  @override
  ConsumerState<RunPage> createState() => _RunPageState();
}

class _RunPageState extends ConsumerState<RunPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(runStoreProvider.notifier).onAppResumed(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Encerrar a corrida?',
      message: 'A corrida será salva no seu histórico.',
      confirmLabel: 'Encerrar corrida',
    );
    if (!confirmed || !mounted) return;

    final saved = await _saveRun();
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar: entre na sua conta.'),
        ),
      );
    }
    ref.invalidate(homeSummaryProvider);
    context.go(AppRoutes.home);
  }

  Future<bool> _saveRun() async {
    final userId = ref.read(authSessionProvider).value?.id;
    final local = ref.read(activityLocalDataSourceProvider);
    final sync = ref.read(activitySyncProvider);
    final revision = ref.read(activityRevisionProvider.notifier);
    if (userId == null || local == null) return false;

    final summary = ref.read(runStoreProvider.notifier).summary();
    final now = ref.read(clockProvider)();
    final activityId = '${userId}_${summary.startedAt.millisecondsSinceEpoch}';

    await local.saveActivity(
      ActivityEntity(
        activityId: activityId,
        userId: userId,
        title: 'Corrida',
        distanceInMeters: summary.distanceInMeters,
        durationInSeconds: summary.duration.inSeconds,
        averagePace: _paceInSeconds(summary),
        averageSpeed: summary.averageSpeed,
        startedAt: summary.startedAt,
        finishedAt: now,
        createdAt: now,
        status: 'finished',
        updatedAt: now,
      ),
    );
    await local.addPoints(_pointsOf(activityId, summary), at: now);
    revision.bump();

    unawaited(sync?.syncNow());
    return true;
  }

  static double _paceInSeconds(RunSummary summary) {
    final pace = summary.averagePace;
    return pace == null ? 0 : pace.inMilliseconds / 1000;
  }

  static List<ActivityPointEntity> _pointsOf(
    String activityId,
    RunSummary summary,
  ) {
    return [
      for (var sequence = 0; sequence < summary.points.length; sequence++)
        ActivityPointEntity(
          activityId: activityId,
          sequence: sequence,
          latitude: summary.points[sequence].latitude,
          longitude: summary.points[sequence].longitude,
          recordedAt: summary.points[sequence].recordedAt,
          altitude: summary.points[sequence].altitude,
          speed: summary.points[sequence].speed,
          accuracy: summary.points[sequence].accuracy,
        ),
    ];
  }

  void _fixGps() => ref.read(runStoreProvider.notifier).fixGps();

  void _togglePause() => ref.read(runStoreProvider.notifier).togglePause();

  // A página não observa o estado: cada seção observa só o que mostra. Assim o
  // cronômetro não reconstrói o mapa, nem o mapa reconstrói o resto.
  @override
  Widget build(BuildContext context) {
    // Voltar encerra a corrida, então também precisa de confirmação.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        body: SafeArea(
          child: RunContent(
            header: Consumer(builder: _buildHeader),
            map: Consumer(builder: _buildMap),
            metrics: Consumer(builder: _buildMetrics),
            controls: Consumer(builder: _buildControls),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, Widget? _) {
    final (isPaused, gpsStatus) = ref.watch(
      runStoreProvider.select(
        (state) => (state.session.isPaused, state.signal.status),
      ),
    );
    return RunHeader(
      isPaused: isPaused,
      gpsStatus: gpsStatus,
      onFixGps: _fixGps,
    );
  }

  Widget _buildMap(BuildContext context, WidgetRef ref, Widget? _) {
    final (segments, currentPosition) = ref.watch(
      runStoreProvider.select(
        (state) => (state.session.segments, state.currentPosition),
      ),
    );
    return RunMapCard(
      mapBuilder: ref.watch(runMapBuilderProvider),
      segments: segments,
      currentPosition: currentPosition,
    );
  }

  Widget _buildMetrics(BuildContext context, WidgetRef ref, Widget? _) {
    final (distanceKm, averagePace, elapsed) = ref.watch(
      runStoreProvider.select(
        (state) => (state.session.distanceKm, state.averagePace, state.elapsed),
      ),
    );
    return RunMetrics(
      distanceKm: distanceKm,
      averagePace: averagePace,
      elapsed: elapsed,
    );
  }

  Widget _buildControls(BuildContext context, WidgetRef ref, Widget? _) {
    return RunControls(
      isPaused: ref.watch(
        runStoreProvider.select((state) => state.session.isPaused),
      ),
      onTogglePause: _togglePause,
      onFinish: _finish,
    );
  }
}
