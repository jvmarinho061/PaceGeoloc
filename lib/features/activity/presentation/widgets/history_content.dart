import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/run_history.dart';
import 'history_header.dart';
import 'run_history_card.dart';
import 'weekly_summary_card.dart';

class HistoryContent extends StatelessWidget {
  const HistoryContent({super.key, required this.history, this.onRetry});

  final RunHistory? history;
  final VoidCallback? onRetry;

  static const _cardGap = 10.0;

  @override
  Widget build(BuildContext context) {
    final history = this.history;
    final onRetry = this.onRetry;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: AppInsets.page,
          sliver: SliverMainAxisGroup(
            slivers: [
              const SliverToBoxAdapter(child: HistoryHeader()),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
              if (onRetry != null)
                SliverToBoxAdapter(child: _Error(onRetry: onRetry))
              else if (history == null)
                const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                ..._historySlivers(history),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _historySlivers(RunHistory history) {
    final RunHistory(:runs, :today, :week) = history;

    return [
      SliverToBoxAdapter(child: WeeklySummaryCard(week: week)),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      SliverToBoxAdapter(
        child: SectionHeader(
          title: 'Corridas registradas',
          detail: runs.isEmpty ? null : 'Mais recentes',
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: _cardGap)),
      if (runs.isEmpty)
        const SliverToBoxAdapter(
          child: Text(
            'Você ainda não registrou corridas.',
            style: AppTextStyles.body,
          ),
        )
      else
        // Constrói só os cards visíveis, por maior que seja o histórico.
        SliverList.separated(
          itemCount: runs.length,
          itemBuilder: (context, index) =>
              RunHistoryCard(run: runs[index], today: today),
          separatorBuilder: (context, index) =>
              const SizedBox(height: _cardGap),
        ),
    ];
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.sm,
      children: [
        const Text(
          'Não foi possível carregar suas corridas.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        TextButton(onPressed: onRetry, child: const Text('Tentar novamente')),
      ],
    );
  }
}
