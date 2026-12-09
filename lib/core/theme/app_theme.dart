import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final dark = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Inter',
    textTheme: const TextTheme(bodyMedium: TextStyle(letterSpacing: 0)),
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,
    ),
  );
}
