import 'package:flutter/widgets.dart';

import '../../../../core/formatters/date_formatter.dart';
import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/date_badge.dart';
import '../../../../core/widgets/track_card.dart';
import '../../domain/run_history.dart';

class WeeklySummaryCard extends StatelessWidget {
  const WeeklySummaryCard({super.key, required this.week});

  final WeeklyActivity week;

  @override
  Widget build(BuildContext context) {
    final pace = week.averagePace;

    return TrackCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 11,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              const Expanded(
                child: Text(
                  'DISTÂNCIA NA SEMANA',
                  style: AppTextStyles.overline,
                ),
              ),
              DateBadge(DateFormatter.period(week.startDate, week.endDate)),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 6,
            children: [
              Flexible(
                child: Text(
                  RunFormatter.kilometers(week.distanceKm),
                  style: AppTextStyles.display,
                ),
              ),
              const Text('km', style: AppTextStyles.displayUnit),
            ],
          ),
          const SizedBox(
            height: 1,
            child: ColoredBox(color: AppColors.surfaceHighlightDivider),
          ),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 77),
                child: _Metric(
                  value: '${week.runCount}',
                  label: week.runCount == 1 ? 'Corrida' : 'Corridas',
                ),
              ),
              _Metric(
                value: pace == null ? '--' : '${RunFormatter.pace(pace)} /km',
                label: 'Ritmo médio',
              ),
              _Metric(
                value: RunFormatter.totalDuration(week.duration),
                label: 'Tempo total',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xxs,
        children: [
          Text(value, style: AppTextStyles.metric),
          Text(label, style: AppTextStyles.label),
        ],
      ),
    );
  }
}
