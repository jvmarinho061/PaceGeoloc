import 'gps_signal.dart';

abstract interface class LocationRepository {
  Stream<GpsSignal> watchSignal();

  Future<void> openSettings(GpsIssue issue);
}
