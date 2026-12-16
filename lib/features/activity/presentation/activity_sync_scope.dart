import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../activity_providers.dart';

class ActivitySyncScope extends ConsumerStatefulWidget {
  const ActivitySyncScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ActivitySyncScope> createState() => _ActivitySyncScopeState();
}

class _ActivitySyncScopeState extends ConsumerState<ActivitySyncScope> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(activitySyncProvider)?.syncNow(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(activitySyncProvider);
    return widget.child;
  }
}
