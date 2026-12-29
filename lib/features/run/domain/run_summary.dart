import 'route_point.dart';
import 'run_session.dart';

class RunSummary {
  const RunSummary._({
    required this.startedAt,
    required this.distanceInMeters,
    required this.duration,
    required this.averagePace,
    required this.averageSpeed,
    required this.points,
  });

  factory RunSummary.of(RunSession session, {required Duration elapsed}) {
    final seconds = elapsed.inMilliseconds / Duration.millisecondsPerSecond;
    return RunSummary._(
      startedAt: session.startedAt,
      distanceInMeters: session.distanceInMeters,
      duration: elapsed,
      // Nulo abaixo de 50 m, como na tela.
      averagePace: session.averagePace(elapsed),
      // Metros por segundo.
      averageSpeed: seconds > 0 ? session.distanceInMeters / seconds : 0,
      points: [for (final segment in session.segments) ...segment],
    );
  }

  final DateTime startedAt;
  final double distanceInMeters;
  final Duration duration;

  final Duration? averagePace;

  final double averageSpeed;

  final List<RoutePoint> points;

  double get distanceKm => distanceInMeters / 1000;
}
