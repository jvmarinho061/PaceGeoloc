import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../domain/route_point.dart';

extension RoutePointLatLng on RoutePoint {
  LatLng toLatLng() => LatLng(latitude, longitude);
}
