import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/run/domain/run_session.dart';

import 'run_fixtures.dart';

void main() {
  DateTime after(int seconds) => runStart.add(Duration(seconds: seconds));

  test('soma a distância entre os pontos', () {
    final session = RunSession.start(runStart)
        .addPoint(pointAt(meters: 0, seconds: 0))
        .addPoint(pointAt(meters: 30, seconds: 10))
        .addPoint(pointAt(meters: 60, seconds: 20));

    expect(session.distanceInMeters, closeTo(60, 0.01));
    expect(session.segments.single, hasLength(3));
  });

  test('ignora pontos imprecisos, oscilações e saltos do GPS', () {
    final session = RunSession.start(runStart)
        .addPoint(pointAt(meters: 0, seconds: 0))
        .addPoint(pointAt(meters: 10, seconds: 4, accuracy: 40))
        .addPoint(pointAt(meters: 2, seconds: 5))
        .addPoint(pointAt(meters: 500, seconds: 6));

    expect(session.distanceInMeters, 0);
    expect(session.segments.single, hasLength(1));
  });

  test('soma passos curtos quando o deslocamento se acumula', () {
    var session = RunSession.start(runStart);
    for (var second = 0; second <= 8; second++) {
      session = session.addPoint(
        pointAt(meters: second.toDouble(), seconds: second),
      );
    }

    expect(session.distanceInMeters, closeTo(8, 2.01));
    expect(session.distanceInMeters, greaterThan(5));
  });

  test('descarta a primeira posição quando ela é antiga', () {
    final session = RunSession.start(runStart)
        .addPoint(pointAt(meters: -5000, seconds: -3600))
        .addPoint(pointAt(meters: 0, seconds: 1))
        .addPoint(pointAt(meters: 20, seconds: 8));

    expect(session.distanceInMeters, closeTo(20, 0.01));
  });

  test('a pausa congela o tempo e não conta o deslocamento', () {
    final paused = RunSession.start(runStart)
        .addPoint(pointAt(meters: 0, seconds: 0))
        .addPoint(pointAt(meters: 30, seconds: 10))
        .pause(after(10));

    expect(paused.isPaused, isTrue);
    expect(paused.elapsedAt(after(100)), const Duration(seconds: 10));
    expect(paused.addPoint(pointAt(meters: 60, seconds: 20)), same(paused));

    final resumed = paused
        .resume(after(100))
        .addPoint(pointAt(meters: 300, seconds: 100))
        .addPoint(pointAt(meters: 320, seconds: 106));

    expect(resumed.elapsedAt(after(106)), const Duration(seconds: 16));
    expect(resumed.distanceInMeters, closeTo(50, 0.01));
    expect(resumed.segments, hasLength(2));
  });

  test('guarda o início da corrida, sem mudar com pausas', () {
    final session = RunSession.start(runStart)
        .addPoint(pointAt(meters: 0, seconds: 0))
        .pause(after(10))
        .resume(after(100))
        .addPoint(pointAt(meters: 30, seconds: 110));

    expect(session.startedAt, runStart);
  });

  test('calcula o ritmo só depois de uma distância mínima', () {
    final start = RunSession.start(runStart)
        .addPoint(pointAt(meters: 0, seconds: 0));
    final short = start.addPoint(pointAt(meters: 40, seconds: 8));
    final longer = short.addPoint(pointAt(meters: 100, seconds: 30));

    expect(short.averagePace(const Duration(seconds: 12)), isNull);
    expect(longer.averagePace(const Duration(seconds: 30))!.inSeconds, 300);
  });
}
