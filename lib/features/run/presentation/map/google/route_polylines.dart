import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/route_point.dart';
import 'route_point_lat_lng.dart';

class RoutePolylines {
  static const stepsPerLine = 100;
  static const _width = 5;

  final _completed = <PolylineId, Polyline>{};

  Set<Polyline> build(List<List<RoutePoint>> segments) => {
    for (final (index, segment) in segments.indexed)
      for (var start = 0; start < segment.length - 1; start += stepsPerLine)
        _line(PolylineId('$index-$start'), segment, start),
  };

  Polyline _line(PolylineId id, List<RoutePoint> segment, int start) {
    final end = min(start + stepsPerLine, segment.length - 1);
    Polyline create() => _create(id, segment.sublist(start, end + 1));

    final isCompleted = end - start == stepsPerLine;
    return isCompleted ? _completed.putIfAbsent(id, create) : create();
  }

  static Polyline _create(PolylineId id, List<RoutePoint> points) => Polyline(
    polylineId: id,
    points: [for (final point in points) point.toLatLng()],
    color: AppColors.accent,
    width: _width,
    jointType: JointType.round,
    startCap: Cap.roundCap,
    endCap: Cap.roundCap,
  );
}
