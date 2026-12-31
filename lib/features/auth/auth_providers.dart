import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/firebase_auth_data_source.dart';
import 'data/remote_auth_repository.dart';
import 'domain/auth_repository.dart';
import 'domain/auth_user.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => RemoteAuthRepository(FirebaseAuthDataSource()),
);

final authSessionProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
  retry: (_, _) => null,
);

// Id da conta logada, para separar os dados de cada uma.
final userIdProvider = Provider<String?>(
  (ref) => ref.watch(authSessionProvider).value?.id,
);
