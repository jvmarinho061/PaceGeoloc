import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/run/domain/run_session.dart';
import 'package:project/features/run/domain/run_summary.dart';

import 'run_fixtures.dart';

void main() {
  DateTime after(int seconds) => runStart.add(Duration(seconds: seconds));

  test('resume distância, tempo, ritmo e velocidade média', () {
    // 60 passos de 50 m em 10 s: 3 km em 600 s.
    var session = RunSession.start(runStart);
    for (var step = 0; step <= 60; step++) {
      session = session.addPoint(
        pointAt(meters: step * 50.0, seconds: step * 10),
      );
    }

    final summary = RunSummary.of(
      session,
      elapsed: const Duration(seconds: 600),
    );

    expect(summary.startedAt, runStart);
    expect(summary.distanceInMeters, closeTo(3000, 0.5));
    expect(summary.duration, const Duration(seconds: 600));
    expect(summary.averagePace!.inMilliseconds, closeTo(200000, 1));
    expect(summary.averageSpeed, closeTo(5, 0.01));
    expect(summary.points, hasLength(61));
  });

  test('o tempo vem da sessão, sem contar a pausa', () {
    // 30 passos antes da pausa (até 300 s) e 31 depois da retomada (a partir de 400 s).
    var session = RunSession.start(runStart);
    for (var step = 0; step < 30; step++) {
      session = session.addPoint(
        pointAt(meters: step * 50.0, seconds: step * 10),
      );
    }
    session = session.pause(after(300)).resume(after(400));
    for (var step = 30; step <= 60; step++) {
      session = session.addPoint(
        pointAt(meters: step * 50.0, seconds: 100 + step * 10),
      );
    }

    final summary = RunSummary.of(session, elapsed: session.elapsedAt(after(700)));

    expect(summary.duration, const Duration(seconds: 600));
    // Os pontos de todos os trechos entram, sem quebra entre eles.
    expect(summary.points, hasLength(61));
    // A distância só soma dentro dos trechos: o salto da pausa não conta.
    expect(summary.distanceInMeters, closeTo(2950, 1));
  });

  test('sem ritmo abaixo de 50 m, mas com tempo e velocidade', () {
    final session = RunSession.start(runStart)
        .addPoint(pointAt(meters: 0, seconds: 0))
        .addPoint(pointAt(meters: 40, seconds: 8));

    final summary = RunSummary.of(
      session,
      elapsed: const Duration(seconds: 8),
    );

    expect(summary.averagePace, isNull);
    expect(summary.duration, const Duration(seconds: 8));
    expect(summary.averageSpeed, closeTo(5, 0.1));
  });

  test('sem tempo decorrido, a velocidade média é zero', () {
    final summary = RunSummary.of(
      RunSession.start(runStart),
      elapsed: Duration.zero,
    );

    expect(summary.averageSpeed, 0);
    expect(summary.averagePace, isNull);
    expect(summary.points, isEmpty);
  });
}
