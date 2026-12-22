import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_routes.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../run_providers.dart';
import 'run_store.dart';
import 'widgets/run_content.dart';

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

  @override
  Widget build(BuildContext context) {
    final store = ref.read(runStoreProvider.notifier);

    // Voltar descarta a corrida, então também precisa de confirmação.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        body: SafeArea(
          child: RunContent(
            state: ref.watch(runStoreProvider),
            mapBuilder: ref.watch(runMapBuilderProvider),
            onFixGps: store.fixGps,
            onTogglePause: store.togglePause,
            onFinish: _finish,
          ),
        ),
      ),
    );
  }
}
