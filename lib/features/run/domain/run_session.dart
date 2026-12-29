import 'route_point.dart';

class RunSession {
  const RunSession._({
    required this.startedAt,
    required this.segments,
    required this.distanceInMeters,
    required this._elapsedBefore,
    required this._resumedAt,
  });

  RunSession.start(DateTime now)
    : this._(
        startedAt: now,
        segments: const [[]],
        distanceInMeters: 0,
        elapsedBefore: Duration.zero,
        resumedAt: now,
      );

  static const _minStepInMeters = 3.0;

  static const _maxSpeed = 12.0;

  static const _maxFirstPointAge = Duration(seconds: 10);

  static const _minPaceDistanceInMeters = 50.0;

  final DateTime startedAt;
  final List<List<RoutePoint>> segments;
  final double distanceInMeters;
  final Duration _elapsedBefore;
  final DateTime? _resumedAt;

  bool get isPaused => _resumedAt == null;

  double get distanceKm => distanceInMeters / 1000;

  Duration elapsedAt(DateTime now) {
    final resumedAt = _resumedAt;
    if (resumedAt == null) return _elapsedBefore;

    final sinceResumed = now.difference(resumedAt);
    return sinceResumed.isNegative
        ? _elapsedBefore
        : _elapsedBefore + sinceResumed;
  }

  Duration? averagePace(Duration elapsed) {
    if (distanceInMeters < _minPaceDistanceInMeters) return null;
    return elapsed * (1 / distanceKm);
  }

  RunSession pause(DateTime now) {
    if (isPaused) return this;
    return RunSession._(
      startedAt: startedAt,
      segments: segments,
      distanceInMeters: distanceInMeters,
      elapsedBefore: elapsedAt(now),
      resumedAt: null,
    );
  }

  RunSession resume(DateTime now) {
    if (!isPaused) return this;
    return RunSession._(
      startedAt: startedAt,
      segments: segments.last.isEmpty ? segments : [...segments, const []],
      distanceInMeters: distanceInMeters,
      elapsedBefore: _elapsedBefore,
      resumedAt: now,
    );
  }

  RunSession addPoint(RoutePoint point) {
    if (isPaused || !point.isPrecise) return this;

    final current = segments.last;
    if (current.isEmpty) return _withCurrentSegment([point]);

    final previous = current.last;
    final interval = point.recordedAt.difference(previous.recordedAt);
    if (current.length == 1 && interval > _maxFirstPointAge) {
      return _withCurrentSegment([point]);
    }

    final step = previous.distanceInMetersTo(point);
    if (step < _minStepInMeters || !_isPlausible(step, interval)) return this;

    return _withCurrentSegment([...current, point], step: step);
  }

  static bool _isPlausible(double step, Duration interval) {
    final seconds = interval.inMilliseconds / Duration.millisecondsPerSecond;
    return seconds > 0 && step / seconds <= _maxSpeed;
  }

  RunSession _withCurrentSegment(List<RoutePoint> segment, {double step = 0}) {
    return RunSession._(
      startedAt: startedAt,
      segments: [...segments.take(segments.length - 1), segment],
      distanceInMeters: distanceInMeters + step,
      elapsedBefore: _elapsedBefore,
      resumedAt: _resumedAt,
    );
  }
}
