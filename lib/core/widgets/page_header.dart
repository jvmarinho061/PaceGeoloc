import 'package:flutter/widgets.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'pace_wordmark.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PaceWordmark(),
        const SizedBox(height: AppSpacing.xl),
        Text(title, style: AppTextStyles.pageTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTextStyles.body),
      ],
    );
  }
}
