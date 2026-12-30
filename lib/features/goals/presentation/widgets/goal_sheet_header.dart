import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

class GoalSheetHeader extends StatelessWidget {
  const GoalSheetHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(eyebrow, style: AppTextStyles.overline),
              Text(title, style: AppTextStyles.sheetTitle),
              Text(description, style: AppTextStyles.body),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Fechar',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surfaceRaised,
            minimumSize: const Size.square(44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          icon: const AppIcon(AppIcons.close),
        ),
      ],
    );
  }
}
