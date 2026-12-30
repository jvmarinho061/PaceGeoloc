import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/track_card.dart';

class GoalsIntroCard extends StatelessWidget {
  const GoalsIntroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const TrackCard(
      trackOpacity: 0.7,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Text('SEU TREINO, SUAS METAS', style: AppTextStyles.overline),
          Text('Corra com um objetivo', style: AppTextStyles.highlightTitle),
          SizedBox(
            width: 250,
            child: Text(
              'Adicione suas metas de corrida e veja o progresso na tela '
              'Início.',
              style: AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }
}
