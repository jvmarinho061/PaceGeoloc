import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/run/domain/route_point.dart';
import 'package:project/features/run/presentation/map/google/route_point_lat_lng.dart';
import 'package:project/features/run/presentation/map/google/route_polylines.dart';

import 'run_fixtures.dart';

void main() {
  const steps = RoutePolylines.stepsPerLine;

  List<RoutePoint> route(int points, {double from = 0}) => [
    for (var i = 0; i < points; i++) pointAt(meters: from + i * 3, seconds: i),
  ];

  test('não desenha linha sem ao menos dois pontos', () {
    expect(RoutePolylines().build([[]]), isEmpty);
    expect(RoutePolylines().build([route(1)]), isEmpty);
  });

  test('não liga os trechos separados por uma pausa', () {
    final first = route(3);
    final second = route(2, from: 500);
    final lines = RoutePolylines().build([first, second]).toList();

    expect(lines.map((line) => line.points), [
      [for (final point in first) point.toLatLng()],
      [for (final point in second) point.toLatLng()],
    ]);
    expect(lines.map((line) => line.polylineId).toSet(), hasLength(2));
  });

  test('divide o percurso em blocos que se encostam', () {
    final points = route(steps * 2 + 11);
    final lines = RoutePolylines().build([points]).toList();

    expect(lines.map((line) => line.points.length), [steps + 1, steps + 1, 11]);
    expect(lines[0].points.last, lines[1].points.first);
    expect(lines[1].points.last, lines[2].points.first);
    expect(lines.last.points.last, points.last.toLatLng());
  });

  test('reaproveita os blocos completos e refaz só o último', () {
    final polylines = RoutePolylines();
    final before = polylines.build([route(steps + 5)]).toList();
    final after = polylines.build([route(steps + 6)]).toList();

    expect(after.first, same(before.first));
    expect(after.last.polylineId, before.last.polylineId);
    expect(after.last.points, hasLength(before.last.points.length + 1));
  });
}
