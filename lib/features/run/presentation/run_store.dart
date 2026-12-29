import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/gps_signal.dart';
import '../domain/run_session.dart';
import '../domain/run_summary.dart';
import '../run_providers.dart';
import 'run_state.dart';

final runStoreProvider = NotifierProvider.autoDispose<RunStore, RunState>(
  RunStore.new,
);

class RunStore extends Notifier<RunState> {
  StreamSubscription<GpsSignal>? _signal;
  bool _isInSettings = false;

  DateTime get _now => ref.read(clockProvider)();

  @override
  RunState build() {
    final timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    ref.onDispose(() {
      timer.cancel();
      unawaited(_signal?.cancel());
    });
    _watchSignal();

    return RunState(session: RunSession.start(_now), elapsed: Duration.zero);
  }

  RunSummary summary() {
    final session = state.session;
    return RunSummary.of(session, elapsed: session.elapsedAt(_now));
  }

  void togglePause() {
    final now = _now;
    final session = state.session;
    _updateSession(session.isPaused ? session.resume(now) : session.pause(now));
  }

  Future<void> fixGps() async {
    final signal = state.signal;
    if (signal is! GpsUnavailable) return;
    if (signal.issue == GpsIssue.permissionDenied) return _watchSignal();

    _isInSettings = true;
    await ref.read(locationRepositoryProvider).openSettings(signal.issue);
  }

  void onAppResumed() {
    if (_isInSettings) _watchSignal();
    _isInSettings = false;
    _tick();
  }

  void _watchSignal() {
    unawaited(_signal?.cancel());
    _signal = ref
        .read(locationRepositoryProvider)
        .watchSignal()
        .listen(_onSignal);
  }

  void _onSignal(GpsSignal signal) {
    state = state.copyWith(
      signal: signal,
      session: switch (signal) {
        GpsLocated(:final point) => state.session.addPoint(point),
        GpsSearching() || GpsUnavailable() => null,
      },
    );
  }

  void _tick() {
    if (!state.session.isPaused) _updateSession(state.session);
  }

  void _updateSession(RunSession session) {
    state = state.copyWith(session: session, elapsed: session.elapsedAt(_now));
  }
}
