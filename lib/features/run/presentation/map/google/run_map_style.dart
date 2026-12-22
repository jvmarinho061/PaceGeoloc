import 'dart:convert';

import 'package:flutter/painting.dart';

import '../../../../../core/theme/app_colors.dart';

// Formato: https://developers.google.com/maps/documentation/style-reference
final runMapStyle = jsonEncode([
  _rule(element: 'geometry', color: AppColors.mapBackground),
  _rule(element: 'labels.text.fill', color: AppColors.mapPlace),
  _rule(element: 'labels.text.stroke', color: AppColors.mapBackground),
  _hidden(element: 'labels.icon'),
  _hidden(feature: 'poi.business'),
  _hidden(feature: 'transit'),
  _rule(
    feature: 'administrative.neighborhood',
    element: 'labels.text.fill',
    color: AppColors.mapDistrict,
  ),
  _rule(feature: 'poi.park', element: 'geometry', color: AppColors.mapParkArea),
  _rule(
    feature: 'poi.park',
    element: 'labels.text.fill',
    color: AppColors.mapPark,
  ),
  _rule(feature: 'road', element: 'geometry', color: AppColors.mapStreet),
  _rule(
    feature: 'road.arterial',
    element: 'geometry',
    color: AppColors.mapMainRoad,
  ),
  _rule(
    feature: 'road.highway',
    element: 'geometry',
    color: AppColors.mapMainRoad,
  ),
  _rule(feature: 'water', element: 'geometry', color: AppColors.mapWater),
]);

Map<String, Object> _rule({
  String feature = 'all',
  required String element,
  required Color color,
}) => {
  'featureType': feature,
  'elementType': element,
  'stylers': [
    {'color': _hex(color)},
  ],
};

Map<String, Object> _hidden({String feature = 'all', String element = 'all'}) =>
    {
      'featureType': feature,
      'elementType': element,
      'stylers': [
        {'visibility': 'off'},
      ],
    };

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
