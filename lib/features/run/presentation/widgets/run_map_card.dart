import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/route_point.dart';
import '../map/run_map.dart';
import 'run_map_chip.dart';

class RunMapCard extends StatefulWidget {
  const RunMapCard({
    super.key,
    required this.mapBuilder,
    required this.segments,
    required this.currentPosition,
  });

  final RunMapBuilder mapBuilder;
  final List<List<RoutePoint>> segments;
  final RoutePoint? currentPosition;

  @override
  State<RunMapCard> createState() => _RunMapCardState();
}

class _RunMapCardState extends State<RunMapCard> {
  static const _inset = 13.0;

  bool _isFollowing = true;

  void _setFollowing(bool value) {
    if (value != _isFollowing) setState(() => _isFollowing = value);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 22,
      color: AppColors.mapBackground,
      borderColor: AppColors.surfaceHighlightBorder,
      child: Stack(
        children: [
          Positioned.fill(
            child: widget.mapBuilder(
              RunMapData(
                segments: widget.segments,
                currentPosition: widget.currentPosition,
                isFollowing: _isFollowing,
                onFollowingChanged: _setFollowing,
              ),
            ),
          ),
          Positioned(
            left: _inset,
            top: _inset,
            child: MediaQuery.withNoTextScaling(
              child: const RunMapChip(
                label: 'SEU PERCURSO',
                labelStyle: AppTextStyles.mapLegend,
                lineWidth: 12,
                lineColor: AppColors.accent,
              ),
            ),
          ),
          const Positioned(right: _inset, top: _inset, child: _Compass()),
          Positioned(
            right: _inset,
            bottom: 15,
            child: _RecenterButton(
              isFollowing: _isFollowing,
              onPressed: () => _setFollowing(true),
            ),
          ),
        ],
      ),
    );
  }
}

// O mapa não gira, então o norte está sempre para cima.
class _Compass extends StatelessWidget {
  const _Compass();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 38,
        child: AppCard(
          radius: 12,
          color: AppColors.mapControl,
          borderColor: AppColors.mapControlBorder,
          padding: const EdgeInsets.only(top: 3),
          child: MediaQuery.withNoTextScaling(
            child: const Column(
              children: [
                Text('N', style: AppTextStyles.mapCompass),
                Icon(Icons.navigation, size: 16, color: AppColors.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecenterButton extends StatelessWidget {
  const _RecenterButton({required this.isFollowing, required this.onPressed});

  final bool isFollowing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Centralizar localização',
      icon: const Icon(Icons.my_location, size: 22),
      color: isFollowing ? AppColors.accent : AppColors.textPrimary,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.mapControl,
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: AppColors.mapControlBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
