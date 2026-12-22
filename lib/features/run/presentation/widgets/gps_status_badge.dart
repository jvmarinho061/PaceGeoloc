import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/gps_signal.dart';

class GpsStatusBadge extends StatelessWidget {
  const GpsStatusBadge({super.key, required this.signal, required this.onFix});

  final GpsSignal signal;

  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final isActive = signal is GpsLocated;
    final (label, color) = switch (signal) {
      GpsLocated() => ('GPS ATIVO', AppColors.accent),
      GpsSearching() => ('BUSCANDO GPS', AppColors.textSecondary),
      GpsUnavailable(issue: GpsIssue.serviceDisabled) => (
        'GPS DESLIGADO',
        AppColors.error,
      ),
      GpsUnavailable() => ('SEM PERMISSÃO', AppColors.error),
    };
    final needsFix = signal is GpsUnavailable;

    return Semantics(
      liveRegion: true,
      button: needsFix,
      child: Material(
        color: isActive ? AppColors.statusActive : AppColors.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: isActive
                ? AppColors.statusActiveBorder
                : AppColors.surfaceBorder,
          ),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: needsFix ? onFix : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(Icons.circle, size: 6, color: color),
                Text(label, style: AppTextStyles.status.copyWith(color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
