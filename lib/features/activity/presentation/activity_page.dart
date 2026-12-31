import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../activity_providers.dart';
import 'widgets/history_content.dart';

class ActivityPage extends ConsumerWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(runHistoryProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: HistoryContent(
          history: history.value,
          onRetry: history.hasError && !history.isLoading
              ? () => ref.invalidate(runHistoryProvider)
              : null,
        ),
      ),
    );
  }
}
