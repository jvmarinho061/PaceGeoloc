import 'dart:async';
import 'dart:developer';

class ActivitySyncScheduler {
  ActivitySyncScheduler(this._sync);

  static const firstRetryDelay = Duration(seconds: 30);
  static const maxRetryDelay = Duration(minutes: 15);

  final Future<bool> Function() _sync;

  Timer? _retry;
  Duration _retryDelay = firstRetryDelay;
  bool _running = false;
  bool _requestedAgain = false;
  bool _disposed = false;

  Future<void> syncNow() async {
    if (_disposed) return;
    if (_running) {
      _requestedAgain = true;
      return;
    }

    _retry?.cancel();
    _running = true;
    var done = false;
    try {
      do {
        _requestedAgain = false;
        done = await _run();
      } while (_requestedAgain && !_disposed);
    } finally {
      _running = false;
    }

    if (_disposed) return;
    if (done) {
      _retryDelay = firstRetryDelay;
    } else {
      _scheduleRetry();
    }
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
  }

  Future<bool> _run() async {
    try {
      return await _sync();
    } on Exception catch (error, stackTrace) {
      log(
        'Falha ao sincronizar',
        name: 'sync',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  void _scheduleRetry() {
    _retry = Timer(_retryDelay, syncNow);
    final next = _retryDelay * 2;
    _retryDelay = next > maxRetryDelay ? maxRetryDelay : next;
  }
}
