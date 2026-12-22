import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/gps_signal.dart';
import '../domain/location_repository.dart';
import '../domain/route_point.dart';

class GeolocatorLocationRepository implements LocationRepository {
  const GeolocatorLocationRepository(this._geolocator);

  final GeolocatorPlatform _geolocator;

  @override
  Stream<GpsSignal> watchSignal() => _GpsWatcher(_geolocator).stream;

  @override
  Future<void> openSettings(GpsIssue issue) => switch (issue) {
    GpsIssue.serviceDisabled => _geolocator.openLocationSettings(),
    GpsIssue.permissionDenied ||
    GpsIssue.permissionDeniedForever => _geolocator.openAppSettings(),
  };
}

class _GpsWatcher {
  _GpsWatcher(this._geolocator);

  static const _signalTimeout = Duration(seconds: 15);

  final GeolocatorPlatform _geolocator;

  late final _controller = StreamController<GpsSignal>(
    onListen: _start,
    onCancel: _stop,
  );
  StreamSubscription<ServiceStatus>? _serviceStatus;
  StreamSubscription<Position>? _positions;
  Timer? _timeout;
  GpsIssue? _issue;
  bool _isStopped = false;

  Stream<GpsSignal> get stream => _controller.stream;

  void _start() {
    _serviceStatus = _geolocator.getServiceStatusStream().listen(
      _onServiceStatus,
      // Sem esses avisos, o serviço ainda é verificado em _connect.
      onError: (_) {},
    );
    unawaited(_connect());
  }

  Future<void> _stop() async {
    _isStopped = true;
    await Future.wait([_disconnect(), ?_serviceStatus?.cancel()]);
  }

  void _onServiceStatus(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.disabled:
        _fail(GpsIssue.serviceDisabled);
      case ServiceStatus.enabled when _issue == GpsIssue.serviceDisabled:
        unawaited(_connect());
      case ServiceStatus.enabled:
        break;
    }
  }

  Future<void> _connect() async {
    _issue = null;
    _emit(const GpsSearching());

    try {
      final issue = await _findIssue();
      if (_isStopped || _issue != null) return;
      if (issue != null) return _fail(issue);

      await _disconnect();
      if (_isStopped || _issue != null) return;
      _positions = _geolocator
          .getPositionStream(locationSettings: _locationSettings())
          .listen(_onPosition, onError: _onError);
    } on Exception catch (error) {
      _onError(error);
    }
  }

  Future<GpsIssue?> _findIssue() async {
    if (!await _geolocator.isLocationServiceEnabled()) {
      return GpsIssue.serviceDisabled;
    }

    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    return switch (permission) {
      LocationPermission.denied => GpsIssue.permissionDenied,
      LocationPermission.deniedForever => GpsIssue.permissionDeniedForever,
      LocationPermission.whileInUse ||
      LocationPermission.always ||
      LocationPermission.unableToDetermine => null,
    };
  }

  void _onPosition(Position position) {
    final point = position.toRoutePoint();
    if (!point.isPrecise) return _emit(const GpsSearching());

    _timeout?.cancel();
    _timeout = Timer(_signalTimeout, () => _emit(const GpsSearching()));
    _emit(GpsLocated(point));
  }

  void _onError(Object error) {
    switch (error) {
      case LocationServiceDisabledException():
        _fail(GpsIssue.serviceDisabled);
      case PermissionDeniedException() ||
          PermissionRequestInProgressException() ||
          PermissionDefinitionsNotFoundException():
        _fail(GpsIssue.permissionDenied);
      // Falha passageira: a inscrição continua e a próxima posição resolve.
      default:
        _emit(const GpsSearching());
    }
  }

  void _fail(GpsIssue issue) {
    _issue = issue;
    unawaited(_disconnect());
    _emit(GpsUnavailable(issue));
  }

  Future<void> _disconnect() async {
    _timeout?.cancel();
    final positions = _positions;
    _positions = null;
    await positions?.cancel();
  }

  void _emit(GpsSignal signal) {
    if (!_isStopped) _controller.add(signal);
  }

  // Sem filtro de distância: parado, o corredor continua com sinal.
  static LocationSettings _locationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.best,
        intervalDuration: const Duration(seconds: 1),
      );
    }
    return const LocationSettings(accuracy: LocationAccuracy.best);
  }
}

extension on Position {
  RoutePoint toRoutePoint() => RoutePoint(
    latitude: latitude,
    longitude: longitude,
    recordedAt: timestamp,
    accuracy: hasAccuracy ? accuracy : null,
    altitude: hasAltitude ? altitude : null,
    speed: hasSpeed ? speed : null,
  );
}
