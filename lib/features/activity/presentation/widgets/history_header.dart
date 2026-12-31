import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pace_wordmark.dart';

class HistoryHeader extends StatelessWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaceWordmark(),
        SizedBox(height: 14),
        Text('Histórico de corridas', style: AppTextStyles.headline),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Reveja seus treinos e acompanhe sua evolução.',
          style: AppTextStyles.body,
        ),
      ],
    );
  }
}
