import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pace_wordmark.dart';
import '../../domain/gps_signal.dart';
import 'gps_status_badge.dart';

class RunHeader extends StatelessWidget {
  const RunHeader({
    super.key,
    required this.isPaused,
    required this.gpsStatus,
    required this.onFixGps,
  });

  final bool isPaused;
  final GpsStatus gpsStatus;
  final VoidCallback onFixGps;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 3,
            children: [
              const PaceWordmark(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isPaused ? 'Corrida pausada' : 'Corrida em andamento',
                  style: AppTextStyles.runTitle,
                ),
              ),
            ],
          ),
        ),
        GpsStatusBadge(status: gpsStatus, onFix: onFixGps),
      ],
    );
  }
}
