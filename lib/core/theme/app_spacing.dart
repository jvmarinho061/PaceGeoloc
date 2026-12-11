import 'package:flutter/painting.dart';

abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

abstract final class AppInsets {
  static const double pageHorizontal = AppSpacing.xl;

  static const page = EdgeInsets.fromLTRB(
    pageHorizontal,
    AppSpacing.sm,
    pageHorizontal,
    AppSpacing.xxl,
  );

  static const tile = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
    vertical: 14,
  );
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}
