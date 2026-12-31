import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'sync_scheduler.dart';

class SyncScope extends ConsumerStatefulWidget {
  const SyncScope({super.key, required this.providers, required this.child});

  final List<ProviderListenable<SyncScheduler?>> providers;
  final Widget child;

  @override
  ConsumerState<SyncScope> createState() => _SyncScopeState();
}

class _SyncScopeState extends ConsumerState<SyncScope> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        for (final provider in widget.providers) {
          ref.read(provider)?.syncNow();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.providers.forEach(ref.watch);
    return widget.child;
  }
}
