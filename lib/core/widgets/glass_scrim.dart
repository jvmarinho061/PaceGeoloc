import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

//blur para simular um "liquid glass"
class GlassScrim extends StatelessWidget {
  const GlassScrim({super.key, required this.child});

  static final _blur = ImageFilter.blur(sigmaX: 24, sigmaY: 24);
  static final _tint = AppColors.background.withValues(alpha: 0.55);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        BackdropFilter(
          filter: _blur,
          child: ColoredBox(color: _tint),
        ),
        child,
      ],
    );
  }
}
