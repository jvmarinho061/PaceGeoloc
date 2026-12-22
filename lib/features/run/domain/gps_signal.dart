import 'route_point.dart';

enum GpsIssue { serviceDisabled, permissionDenied, permissionDeniedForever }

sealed class GpsSignal {
  const GpsSignal();
}

class GpsSearching extends GpsSignal {
  const GpsSearching();
}

class GpsLocated extends GpsSignal {
  const GpsLocated(this.point);

  final RoutePoint point;
}

class GpsUnavailable extends GpsSignal {
  const GpsUnavailable(this.issue);

  final GpsIssue issue;
}
