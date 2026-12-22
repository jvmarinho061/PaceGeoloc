import 'package:project/features/run/domain/route_point.dart';

final runStart = DateTime(2026, 12, 22, 7);

/// Ponto a [meters] ao norte da partida, [seconds] depois do início.
RoutePoint pointAt({
  required double meters,
  required int seconds,
  double? accuracy = 5,
}) => RoutePoint(
  latitude: -23.55 + meters / 111194.93,
  longitude: -46.63,
  recordedAt: runStart.add(Duration(seconds: seconds)),
  accuracy: accuracy,
);
