import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const brand = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.1,
    color: AppColors.textPrimary,
  );
  static const headline = TextStyle(
    fontSize: 31,
    height: 37 / 31,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.35,
    color: AppColors.textPrimary,
  );
  static const pageTitle = TextStyle(
    fontSize: 28,
    height: 34 / 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const display = TextStyle(
    fontSize: 46,
    height: 48 / 46,
    fontWeight: FontWeight.w700,
    letterSpacing: -2.6,
    color: AppColors.textPrimary,
  );
  static const displayUnit = TextStyle(
    fontSize: 19,
    height: 23 / 19,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.35,
    color: AppColors.textPrimary,
  );
  static const countdown = TextStyle(
    fontSize: 72,
    height: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: -3,
    color: AppColors.textPrimary,
  );
  static const metric = TextStyle(
    fontSize: 23,
    height: 27 / 23,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.7,
    color: AppColors.textPrimary,
  );
  static const percentage = TextStyle(
    fontSize: 19,
    height: 23 / 19,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.45,
    color: AppColors.accent,
  );
  static const cardPercentage = TextStyle(
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.45,
    color: AppColors.accent,
  );
  static const highlightTitle = TextStyle(
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const sheetTitle = TextStyle(
    fontSize: 24,
    height: 29 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.55,
    color: AppColors.textPrimary,
  );
  static const sectionTitle = TextStyle(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.35,
    color: AppColors.textPrimary,
  );
  static const cardTitle = TextStyle(
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const tileTitle = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const itemTitle = TextStyle(
    fontSize: 13,
    height: 17 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const button = TextStyle(
    fontSize: 13,
    height: 17 / 13,
    fontWeight: FontWeight.w700,
    color: AppColors.onAccent,
  );
  static const body = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const bodySmall = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const caption = TextStyle(
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const label = TextStyle(
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const overline = TextStyle(
    fontSize: 10,
    height: 15 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.35,
    color: AppColors.accent,
  );
  static const date = TextStyle(
    fontSize: 10,
    height: 16 / 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.25,
    color: AppColors.textSecondary,
  );
  static const badge = TextStyle(
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.55,
    color: AppColors.onBadge,
  );
  static const navigation = TextStyle(
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const chartLabel = TextStyle(
    fontSize: 9,
    height: 13 / 9,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.45,
    color: AppColors.textSecondary,
  );

  static const input = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  static const inputHelper = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );
  static const inputError = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: AppColors.error,
  );
  static const link = TextStyle(
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.accent,
  );
  static const buttonLarge = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.onAccent,
  );
  static const googleButton = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    color: AppColors.onGoogleSurface,
  );

  static const runTitle = TextStyle(
    fontSize: 23,
    height: 32 / 23,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.85,
    color: AppColors.textPrimary,
  );
  static const runMetric = TextStyle(
    fontSize: 27,
    height: 32 / 27,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.1,
    color: AppColors.textPrimary,
  );
  static const runMetricLabel = TextStyle(
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.textMuted,
  );
  static const runMetricUnit = TextStyle(
    fontSize: 10,
    height: 13 / 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );
  static const buttonMedium = TextStyle(
    fontSize: 14,
    height: 19 / 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.onAccent,
  );
  static const status = TextStyle(
    fontSize: 9,
    height: 13 / 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.7,
    color: AppColors.accent,
  );
  static const mapLegend = TextStyle(
    fontSize: 9,
    height: 13 / 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.95,
    color: AppColors.textPrimary,
  );
  static const mapCompass = TextStyle(
    fontSize: 9,
    height: 11 / 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  static const mapScale = TextStyle(
    fontSize: 9,
    height: 13 / 9,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.mapScale,
  );
  static const mapDistrict = TextStyle(
    fontSize: 9,
    height: 13 / 9,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.25,
    color: AppColors.mapDistrict,
  );
  static const mapPark = TextStyle(
    fontSize: 10,
    height: 16 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.mapPark,
  );
  static const mapPlace = TextStyle(
    fontSize: 8,
    height: 12 / 8,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: AppColors.mapPlace,
  );
  static const mapRouteLabel = TextStyle(
    fontSize: 8,
    height: 11 / 8,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.65,
    color: AppColors.accent,
  );
}
