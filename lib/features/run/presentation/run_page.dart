import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_routes.dart';
import '../../../core/widgets/confirmation_dialog.dart';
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
      message: 'Esta corrida ainda não será salva no seu histórico.',
      confirmLabel: 'Encerrar corrida',
    );
    if (confirmed && mounted) context.go(AppRoutes.home);
  }

  void _fixGps() => ref.read(runStoreProvider.notifier).fixGps();

  void _togglePause() => ref.read(runStoreProvider.notifier).togglePause();

  // A página não observa o estado: cada seção observa só o que mostra. Assim o
  // cronômetro não reconstrói o mapa, nem o mapa reconstrói o resto.
  @override
  Widget build(BuildContext context) {
    // Voltar descarta a corrida, então também precisa de confirmação.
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
