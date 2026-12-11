import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import 'data/local/activity_local_data_source.dart';

final activityLocalDataSourceProvider = Provider<ActivityLocalDataSource>(
  (ref) => ActivityLocalDataSource(ref.watch(databaseProvider)),
);
