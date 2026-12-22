import 'dart:async';

import 'package:project/features/run/domain/gps_signal.dart';
import 'package:project/features/run/domain/location_repository.dart';

class FakeLocationRepository implements LocationRepository {
  StreamController<GpsSignal>? _controller;

  int watchCount = 0;
  final openedSettings = <GpsIssue>[];

  bool get isWatched => _controller?.hasListener ?? false;

  void emit(GpsSignal signal) => _controller!.add(signal);

  @override
  Stream<GpsSignal> watchSignal() {
    watchCount++;
    return (_controller = StreamController<GpsSignal>()).stream;
  }

  @override
  Future<void> openSettings(GpsIssue issue) async => openedSettings.add(issue);
}
