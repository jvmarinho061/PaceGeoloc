import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../domain/goal_period.dart';
import '../goal_labels.dart';

class GoalPeriodOptions extends StatelessWidget {
  const GoalPeriodOptions({super.key, required this.onSelected});

  final ValueChanged<GoalPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (final period in GoalPeriod.values)
          _Option(period: period, onTap: () => onSelected(period)),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.period, required this.onTap});

  final GoalPeriod period;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceRaised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.surfaceHighlightDivider),
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          child: Row(
            spacing: 11,
            children: [
              IconBadge(icon: period.icon, padding: 8.5, radius: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(period.title, style: AppTextStyles.cardTitle),
                    Text(period.description, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              const AppIcon(AppIcons.forward),
            ],
          ),
        ),
      ),
    );
  }
}
