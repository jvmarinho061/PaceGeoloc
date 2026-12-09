import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/track_card.dart';

class LoginWelcomeCard extends StatelessWidget {
  const LoginWelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return TrackCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 23),
      trackOpacity: 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text('ACESSO À CONTA', style: AppTextStyles.overline),
          const Text('Bom ter você de volta', style: AppTextStyles.headline),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              'Entre para acompanhar suas corridas e metas.',
              style: AppTextStyles.input.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
