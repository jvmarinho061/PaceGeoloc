import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'data/geolocator_location_repository.dart';
import 'domain/location_repository.dart';
import 'presentation/map/google/google_run_map.dart';
import 'presentation/map/run_map.dart';

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => GeolocatorLocationRepository(GeolocatorPlatform.instance),
);

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final runMapBuilderProvider = Provider<RunMapBuilder>(
  (ref) =>
      (data) => GoogleRunMap(data: data),
);
