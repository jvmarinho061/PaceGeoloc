import 'package:flutter/widgets.dart';

import '../../../../core/formatters/date_formatter.dart';
import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/date_badge.dart';
import '../../../../core/widgets/track_card.dart';
import '../../domain/weekly_progress.dart';
import 'weekly_distance_chart.dart';

class WeeklyProgressCard extends StatelessWidget {
  const WeeklyProgressCard({
    super.key,
    required this.week,
    required this.today,
  });

  final WeeklyProgress week;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return TrackCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          _Title(week: week),
          _Distance(week: week),
          WeeklyDistanceChart(
            dailyDistancesKm: week.dailyDistancesKm,
            highlightedWeekday: today.weekday,
          ),
          const SizedBox(
            height: 1,
            child: ColoredBox(color: AppColors.surfaceHighlightDivider),
          ),
          _Summary(week: week),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.week});

  final WeeklyProgress week;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text('PROGRESSO SEMANAL', style: AppTextStyles.overline),
        ),
        DateBadge(DateFormatter.period(week.startDate, week.endDate)),
      ],
    );
  }
}

class _Distance extends StatelessWidget {
  const _Distance({required this.week});

  final WeeklyProgress week;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 7,
      children: [
        Text(
          RunFormatter.kilometers(week.distanceKm),
          style: AppTextStyles.display,
        ),
        const Text('km', style: AppTextStyles.displayUnit),
        Flexible(
          child: Text(
            '/ ${RunFormatter.kilometers(week.targetKm)} km',
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.week});

  final WeeklyProgress week;

  @override
  Widget build(BuildContext context) {
    final runCount = week.runs.length;

    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            runCount == 1 ? '1 corrida' : '$runCount corridas',
            style: AppTextStyles.label.copyWith(color: AppColors.textSoft),
          ),
        ),
        Text(
          '${RunFormatter.percentage(week.goal.progress)} da meta semanal',
          style: AppTextStyles.label.copyWith(
            color: AppColors.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
