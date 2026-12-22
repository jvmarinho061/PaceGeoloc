import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';

class RunContent extends StatelessWidget {
  const RunContent({
    super.key,
    required this.header,
    required this.map,
    required this.metrics,
    required this.controls,
  });

  final Widget header;
  final Widget map;
  final Widget metrics;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppInsets.pageHorizontal,
        AppSpacing.sm,
        AppInsets.pageHorizontal,
        AppSpacing.sm,
      ),
      child: Column(
        children: [
          header,
          const SizedBox(height: AppSpacing.md),
          // O cronômetro repinta as métricas a cada segundo, sem repintar o mapa.
          Expanded(child: RepaintBoundary(child: map)),
          const SizedBox(height: 14),
          metrics,
          const SizedBox(height: 15),
          controls,
        ],
      ),
    );
  }
}
