import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:project/features/run/domain/route_point.dart';
import 'package:project/features/run/presentation/map/google/google_run_map.dart';
import 'package:project/features/run/presentation/map/google/route_point_lat_lng.dart';
import 'package:project/features/run/presentation/map/google/route_polylines.dart';
import 'package:project/features/run/presentation/map/run_map.dart';

import 'fake_google_maps_platform.dart';
import 'run_fixtures.dart';

void main() {
  late FakeGoogleMapsPlatform platform;
  late List<bool> followingChanges;

  final start = pointAt(meters: 0, seconds: 0);
  final next = pointAt(meters: 10, seconds: 3);

  setUp(() {
    final original = GoogleMapsFlutterPlatform.instance;
    addTearDown(() => GoogleMapsFlutterPlatform.instance = original);
    GoogleMapsFlutterPlatform.instance = platform = FakeGoogleMapsPlatform();
    followingChanges = [];
  });

  Future<void> pumpMap(
    WidgetTester tester, {
    List<List<RoutePoint>> segments = const [[]],
    RoutePoint? position,
    bool isFollowing = true,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GoogleRunMap(
          data: RunMapData(
            segments: segments,
            currentPosition: position,
            isFollowing: isFollowing,
            onFollowingChanged: followingChanges.add,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('só cria o mapa na primeira posição, já no lugar certo', (
    tester,
  ) async {
    await pumpMap(tester);
    expect(find.byType(GoogleMap), findsNothing);
    expect(
      find.text('O mapa aparece quando o GPS encontrar você.'),
      findsOneWidget,
    );

    await pumpMap(
      tester,
      segments: [
        [start],
      ],
      position: start,
    );
    expect(find.byType(GoogleMap), findsOneWidget);
    expect(platform.initialCameras.single.target, start.toLatLng());
  });

  testWidgets('marca o início e a posição atual', (tester) async {
    await pumpMap(
      tester,
      segments: [
        [start, next],
      ],
      position: next,
    );

    expect(platform.marker('start').position, start.toLatLng());
    expect(platform.marker('position').position, next.toLatLng());
  });

  testWidgets('a câmera acompanha o corredor', (tester) async {
    await pumpMap(
      tester,
      segments: [
        [start],
      ],
      position: start,
    );
    platform.cameraTargets.clear();

    await pumpMap(
      tester,
      segments: [
        [start, next],
      ],
      position: next,
    );
    expect(platform.cameraTargets, [next.toLatLng()]);

    // A mesma posição de novo não move a câmera.
    await pumpMap(
      tester,
      segments: [
        [start, next],
      ],
      position: next,
    );
    expect(platform.cameraTargets, hasLength(1));
  });

  testWidgets('a câmera fica parada até o usuário recentralizar', (
    tester,
  ) async {
    await pumpMap(
      tester,
      segments: [
        [start],
      ],
      position: start,
    );
    platform.cameraTargets.clear();

    await pumpMap(tester, position: next, isFollowing: false);
    expect(platform.cameraTargets, isEmpty);

    await pumpMap(tester, position: next);
    expect(platform.cameraTargets, [next.toLatLng()]);
  });

  testWidgets('arrastar avisa que o usuário soltou a câmera', (tester) async {
    await pumpMap(
      tester,
      segments: [
        [start],
      ],
      position: start,
    );

    await tester.tap(find.byType(GoogleMap));
    expect(followingChanges, isEmpty);

    await tester.drag(find.byType(GoogleMap), const Offset(80, 0));
    expect(followingChanges, [false]);
  });

  testWidgets('mantém o mapa na última posição quando o sinal cai', (
    tester,
  ) async {
    await pumpMap(
      tester,
      segments: [
        [start],
      ],
      position: start,
    );
    await pumpMap(
      tester,
      segments: [
        [start],
      ],
    );

    expect(find.byType(GoogleMap), findsOneWidget);
    expect(platform.initialCameras, hasLength(1));
    expect(platform.marker('position').position, start.toLatLng());
  });

  testWidgets('envia ao mapa nativo só o fim do percurso', (tester) async {
    final route = [
      for (var i = 0; i < RoutePolylines.stepsPerLine * 3 + 5; i++)
        pointAt(meters: i * 3, seconds: i),
    ];
    final before = route.sublist(0, route.length - 1);
    await pumpMap(tester, segments: [before], position: before.last);
    platform.polylineUpdates.clear();

    await pumpMap(tester, segments: [route], position: route.last);
    final update = platform.polylineUpdates.single;
    expect(update.polylinesToAdd, isEmpty);
    expect(update.polylinesToChange.single.points, hasLength(5));
  });
}
