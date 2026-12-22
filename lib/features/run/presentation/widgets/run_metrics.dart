import 'package:flutter/widgets.dart';

import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';

class RunMetrics extends StatelessWidget {
  const RunMetrics({
    super.key,
    required this.distanceKm,
    required this.averagePace,
    required this.elapsed,
  });

  final double distanceKm;
  final Duration? averagePace;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: _MetricCard(
            icon: AppIcons.route,
            label: 'Distância',
            value: RunFormatter.preciseKilometers(distanceKm),
            unit: 'km',
            isHighlighted: true,
          ),
        ),
        Expanded(
          child: _MetricCard(
            icon: AppIcons.paceGauge,
            label: 'Ritmo',
            value: RunFormatter.pace(averagePace),
            unit: 'min/km',
          ),
        ),
        Expanded(
          child: _MetricCard(
            icon: AppIcons.stopwatch,
            label: 'Tempo',
            value: RunFormatter.stopwatch(elapsed),
            unit: elapsed.inHours == 0 ? 'min:s' : 'h:min:s',
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    this.isHighlighted = false,
  });

  final AppIcons icon;
  final String label;
  final String value;
  final String unit;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final highlight = isHighlighted ? AppColors.accent : null;

    return MergeSemantics(
      child: AppCard(
        radius: 15,
        color: isHighlighted ? AppColors.metricHighlight : AppColors.surface,
        borderColor: isHighlighted
            ? AppColors.metricHighlightBorder
            : AppColors.surfaceBorder,
        padding: const EdgeInsets.fromLTRB(12, 9, 10, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 1,
          children: [
            _ScaledDown(
              child: Row(
                spacing: 5,
                children: [
                  SizedBox.square(
                    dimension: 16,
                    child: FittedBox(child: AppIcon(icon)),
                  ),
                  Text(
                    label,
                    style: AppTextStyles.runMetricLabel.copyWith(
                      color: highlight,
                    ),
                  ),
                ],
              ),
            ),
            _ScaledDown(
              child: Text(
                value,
                style: AppTextStyles.runMetric.copyWith(color: highlight),
              ),
            ),
            Text(unit, style: AppTextStyles.runMetricUnit),
          ],
        ),
      ),
    );
  }
}

// Mantém o texto em uma linha: valores longos encolhem em vez de quebrar.
class _ScaledDown extends StatelessWidget {
  const _ScaledDown({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: child);
}
