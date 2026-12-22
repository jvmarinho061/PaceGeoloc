import '../domain/gps_signal.dart';
import '../domain/route_point.dart';
import '../domain/run_session.dart';

class RunState {
  const RunState({
    required this.session,
    required this.elapsed,
    this.signal = const GpsSearching(),
  });

  final RunSession session;
  final Duration elapsed;
  final GpsSignal signal;

  Duration? get averagePace => session.averagePace(elapsed);

  RoutePoint? get currentPosition => switch (signal) {
    GpsLocated(:final point) => point,
    GpsSearching() || GpsUnavailable() => null,
  };

  RunState copyWith({
    RunSession? session,
    Duration? elapsed,
    GpsSignal? signal,
  }) => RunState(
    session: session ?? this.session,
    elapsed: elapsed ?? this.elapsed,
    signal: signal ?? this.signal,
  );
}
