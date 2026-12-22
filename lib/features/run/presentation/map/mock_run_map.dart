import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../widgets/run_map_chip.dart';
import 'run_map.dart';

//ilustrativo
class MockRunMap extends StatelessWidget {
  const MockRunMap({super.key, required this.data});

  final RunMapData data;

  static const _artSize = Size(350, 514);
  static const _layers = [
    'terrain',
    'streets',
    'main_roads',
    'contours',
    'route',
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Mapa ilustrativo',
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox.fromSize(
                size: _artSize,
                child: Stack(
                  children: [
                    for (final layer in _layers)
                      SvgPicture.asset('assets/images/run_map/$layer.svg'),
                    ..._labels,
                  ],
                ),
              ),
            ),
            const Positioned(
              left: 13,
              bottom: 18,
              child: RunMapChip(
                label: '200 m',
                labelStyle: AppTextStyles.mapScale,
                lineWidth: 28,
                lineColor: AppColors.mapScaleBar,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _labels = [
    Positioned(
      left: 31,
      top: 149,
      child: Text('VILA VERDE', style: AppTextStyles.mapDistrict),
    ),
    Positioned(
      left: 211,
      top: 239,
      child: Text('PARQUE\nDO VALE', style: AppTextStyles.mapPark),
    ),
    Positioned(
      left: 19,
      top: 289,
      child: Text('Av. das Araucárias', style: AppTextStyles.mapPlace),
    ),
    Positioned(
      left: 270,
      top: 437,
      child: Text('Rio do Vale', style: AppTextStyles.mapPlace),
    ),
    Positioned(
      left: 20,
      top: 399,
      child: AppCard(
        radius: 6,
        color: AppColors.mapRouteLabel,
        borderColor: AppColors.mapOverlayBorder,
        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Text('INÍCIO', style: AppTextStyles.mapRouteLabel),
      ),
    ),
  ];
}
