import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app_routes.dart';
import '../../auth/auth_providers.dart';
import '../../auth/domain/auth_user.dart';
import '../../goals/goals_providers.dart';
import '../home_providers.dart';
import 'widgets/home_content.dart';
import 'widgets/home_error.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(homeSummaryProvider);
    // Separado do resumo: metas com erro ou carregando não seguram a tela.
    final goals = ref.watch(goalsOverviewProvider).value;
    final runnerName = _runnerName(ref.watch(authSessionProvider).value);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: summary.when(
          data: (summary) => HomeContent(
            summary: summary,
            goals: goals,
            runnerName: runnerName,
            onRunPressed: () => context.push(AppRoutes.runCountdown),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              HomeError(onRetry: () => ref.invalidate(homeSummaryProvider)),
        ),
      ),
    );
  }

  static String _runnerName(AuthUser? user) {
    final name = user?.name?.trim();
    if (name != null && name.isNotEmpty) return name;

    final email = user?.email?.trim();
    if (email != null && email.isNotEmpty) {
      final localPart = email.split('@').first.trim();
      if (localPart.isNotEmpty) return localPart;
    }

    return 'corredor';
  }
}
