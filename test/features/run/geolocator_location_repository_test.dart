import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:project/features/run/data/geolocator_location_repository.dart';
import 'package:project/features/run/domain/gps_signal.dart';

void main() {
  late _FakeGeolocator geolocator;
  late List<GpsSignal> signals;
  late StreamSubscription<GpsSignal> subscription;

  setUp(() {
    geolocator = _FakeGeolocator();
    signals = [];
  });

  Future<void> watch(WidgetTester tester) async {
    subscription = GeolocatorLocationRepository(geolocator)
        .watchSignal()
        .listen(signals.add);
    addTearDown(subscription.cancel);
    await tester.pump();
  }

  Matcher isUnavailable(GpsIssue issue) =>
      isA<GpsUnavailable>().having((signal) => signal.issue, 'issue', issue);

  testWidgets('entrega as posições com a permissão concedida', (tester) async {
    await watch(tester);
    geolocator.positions.add(_position());
    await tester.pump();

    expect(signals.first, isA<GpsSearching>());
    final point = (signals.last as GpsLocated).point;
    expect((point.latitude, point.longitude), (-23.55, -46.63));
    expect(point.accuracy, 5);
    expect(point.altitude, isNull);
    expect(geolocator.requests, 0);

    // No relógio falso do testWidgets o futuro do cancelamento nunca completa.
    await tester.runAsync(subscription.cancel);
    expect(geolocator.positions.hasListener, isFalse);
    expect(geolocator.serviceStatus.hasListener, isFalse);
  });

  testWidgets('pede a permissão quando ela falta', (tester) async {
    geolocator.permission = LocationPermission.denied;
    await watch(tester);

    expect(geolocator.requests, 1);
    expect(geolocator.positions.hasListener, isTrue);
  });

  testWidgets('avisa quando a permissão é negada', (tester) async {
    geolocator
      ..permission = LocationPermission.denied
      ..answer = LocationPermission.denied;
    await watch(tester);
    expect(signals.last, isUnavailable(GpsIssue.permissionDenied));

    signals.clear();
    geolocator.answer = LocationPermission.deniedForever;
    await watch(tester);
    expect(signals.last, isUnavailable(GpsIssue.permissionDeniedForever));
    expect(geolocator.positions.hasListener, isFalse);
  });

  testWidgets('acompanha o serviço ser desligado e religado', (tester) async {
    geolocator.isServiceEnabled = false;
    await watch(tester);
    expect(signals.last, isUnavailable(GpsIssue.serviceDisabled));

    geolocator
      ..isServiceEnabled = true
      ..serviceStatus.add(ServiceStatus.enabled);
    await tester.pump();
    geolocator.positions.add(_position());
    await tester.pump();
    expect(signals.last, isA<GpsLocated>());

    geolocator.serviceStatus.add(ServiceStatus.disabled);
    await tester.pump();
    expect(signals.last, isUnavailable(GpsIssue.serviceDisabled));
    expect(geolocator.positions.hasListener, isFalse);
  });

  testWidgets('volta a buscar sem posições ou com posição imprecisa', (
    tester,
  ) async {
    await watch(tester);
    geolocator.positions.add(_position());
    await tester.pump(const Duration(seconds: 14));
    expect(signals.last, isA<GpsLocated>());
    await tester.pump(const Duration(seconds: 1));
    expect(signals.last, isA<GpsSearching>());

    geolocator.positions
      ..add(_position())
      ..add(_position(accuracy: 80));
    await tester.pump();
    expect(signals.last, isA<GpsSearching>());
  });

  testWidgets('uma falha passageira não encerra o acompanhamento', (
    tester,
  ) async {
    await watch(tester);
    geolocator.positions.addError(const PositionUpdateException('falha'));
    await tester.pump();
    expect(signals.last, isA<GpsSearching>());

    geolocator.positions.add(_position());
    await tester.pump();
    expect(signals.last, isA<GpsLocated>());
  });

  test('abre as configurações de acordo com o problema', () async {
    final repository = GeolocatorLocationRepository(geolocator);
    await repository.openSettings(GpsIssue.serviceDisabled);
    await repository.openSettings(GpsIssue.permissionDeniedForever);

    expect(geolocator.opened, ['localização', 'app']);
  });
}

Position _position({double accuracy = 5}) => Position(
  latitude: -23.55,
  longitude: -46.63,
  timestamp: DateTime(2026, 12, 22, 7),
  accuracy: accuracy,
  hasAccuracy: true,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

class _FakeGeolocator extends GeolocatorPlatform {
  final positions = StreamController<Position>.broadcast();
  final serviceStatus = StreamController<ServiceStatus>.broadcast();
  final opened = <String>[];

  bool isServiceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission answer = LocationPermission.whileInUse;
  int requests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => isServiceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return answer;
  }

  @override
  Stream<ServiceStatus> getServiceStatusStream() => serviceStatus.stream;

  @override
  Stream<Position> getPositionStream({LocationSettings? locationSettings}) =>
      positions.stream;

  @override
  Future<bool> openAppSettings() async {
    opened.add('app');
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    opened.add('localização');
    return true;
  }
}
