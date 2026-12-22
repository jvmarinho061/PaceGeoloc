import 'package:flutter/painting.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/route_point.dart';
import 'route_point_lat_lng.dart';

abstract final class RouteMarkers {
  static const startId = MarkerId('start');
  static const positionId = MarkerId('position');

  static final _startIcon = AssetMapBitmap(
    'assets/images/run_map/start.png',
    width: 17,
  );
  static final _positionIcon = AssetMapBitmap(
    'assets/images/run_map/position.png',
    width: 38,
  );

  static Set<Marker> build({
    required RoutePoint? start,
    required RoutePoint position,
  }) => {
    if (start != null) _create(startId, start, _startIcon, zIndex: 1),
    _create(positionId, position, _positionIcon, zIndex: 2),
  };

  static Marker _create(
    MarkerId id,
    RoutePoint point,
    BitmapDescriptor icon, {
    required int zIndex,
  }) => Marker(
    markerId: id,
    position: point.toLatLng(),
    icon: icon,
    anchor: const Offset(0.5, 0.5),
    zIndexInt: zIndex,
    // Sem isso, tocar no marcador centraliza o mapa por conta própria.
    consumeTapEvents: true,
  );
}
