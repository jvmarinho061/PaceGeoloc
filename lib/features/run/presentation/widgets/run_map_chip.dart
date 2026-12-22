import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';

class RunMapChip extends StatelessWidget {
  const RunMapChip({
    super.key,
    required this.label,
    required this.labelStyle,
    required this.lineWidth,
    required this.lineColor,
  });

  final String label;
  final TextStyle labelStyle;
  final double lineWidth;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 8,
      color: AppColors.mapOverlay,
      borderColor: AppColors.mapOverlayBorder,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: lineWidth,
            height: 2,
            decoration: BoxDecoration(
              color: lineColor,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          Text(label, style: labelStyle),
        ],
      ),
    );
  }
}
