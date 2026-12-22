import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../map/run_map.dart';
import '../run_state.dart';
import 'run_controls.dart';
import 'run_header.dart';
import 'run_map_card.dart';
import 'run_metrics.dart';

class RunContent extends StatelessWidget {
  const RunContent({
    super.key,
    required this.state,
    required this.mapBuilder,
    required this.onFixGps,
    required this.onTogglePause,
    required this.onFinish,
  });

  final RunState state;
  final RunMapBuilder mapBuilder;
  final VoidCallback onFixGps;
  final VoidCallback onTogglePause;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final session = state.session;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppInsets.pageHorizontal,
        AppSpacing.sm,
        AppInsets.pageHorizontal,
        AppSpacing.sm,
      ),
      child: Column(
        children: [
          RunHeader(
            isPaused: session.isPaused,
            signal: state.signal,
            onFixGps: onFixGps,
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: RunMapCard(
              mapBuilder: mapBuilder,
              segments: session.segments,
              currentPosition: state.currentPosition,
            ),
          ),
          const SizedBox(height: 14),
          RunMetrics(
            distanceKm: session.distanceKm,
            averagePace: state.averagePace,
            elapsed: state.elapsed,
          ),
          const SizedBox(height: 15),
          RunControls(
            isPaused: session.isPaused,
            onTogglePause: onTogglePause,
            onFinish: onFinish,
          ),
        ],
      ),
    );
  }
}
