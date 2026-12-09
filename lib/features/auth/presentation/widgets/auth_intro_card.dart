import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/track_card.dart';

class AuthIntroCard extends StatelessWidget {
  const AuthIntroCard({
    super.key,
    required this.overline,
    required this.title,
    required this.description,
    required this.padding,
    required this.descriptionMaxWidth,
  });

  final String overline;
  final String title;
  final String description;
  final EdgeInsetsGeometry padding;

  /// Largura em que a descrição quebra a linha no design.
  final double descriptionMaxWidth;

  @override
  Widget build(BuildContext context) {
    return TrackCard(
      padding: padding,
      trackOpacity: 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(overline, style: AppTextStyles.overline),
          Text(title, style: AppTextStyles.headline),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: descriptionMaxWidth),
            child: Text(
              description,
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
