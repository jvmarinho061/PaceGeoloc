import 'route_point.dart';

enum GpsIssue { serviceDisabled, permissionDenied, permissionDeniedForever }

// Situação do GPS sem a posição: não muda a cada leitura.
enum GpsStatus { searching, active, serviceDisabled, permissionDenied }

sealed class GpsSignal {
  const GpsSignal();

  GpsStatus get status;
}

class GpsSearching extends GpsSignal {
  const GpsSearching();

  @override
  GpsStatus get status => GpsStatus.searching;
}

class GpsLocated extends GpsSignal {
  const GpsLocated(this.point);

  final RoutePoint point;

  @override
  GpsStatus get status => GpsStatus.active;
}

class GpsUnavailable extends GpsSignal {
  const GpsUnavailable(this.issue);

  final GpsIssue issue;

  @override
  GpsStatus get status => switch (issue) {
    GpsIssue.serviceDisabled => GpsStatus.serviceDisabled,
    GpsIssue.permissionDenied ||
    GpsIssue.permissionDeniedForever => GpsStatus.permissionDenied,
  };
}
