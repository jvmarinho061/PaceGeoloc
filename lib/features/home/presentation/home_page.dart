import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_navigation_bar.dart';
import '../home_providers.dart';
import 'widgets/home_content.dart';
import 'widgets/home_error.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(homeSummaryProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: summary.when(
            data: (summary) => HomeContent(summary: summary),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                HomeError(onRetry: () => ref.invalidate(homeSummaryProvider)),
          ),
        ),
        bottomNavigationBar: const AppNavigationBar(
          selected: AppDestination.home,
        ),
      ),
    );
  }
}
