import 'sync_status.dart';

/// O que fazer quando o mesmo registro existe no aparelho e no servidor.
enum SyncConflict {
  nothing,
  keepLocal,
  useRemote;

  // A edição local pendente e mais nova vence; com datas iguais não há o que
  // fazer; nos demais casos vale o servidor.
  static SyncConflict resolve({
    required DateTime localUpdatedAt,
    required SyncStatus localStatus,
    required DateTime remoteUpdatedAt,
  }) {
    if (localUpdatedAt.isAtSameMomentAs(remoteUpdatedAt)) return nothing;

    final hasNewerEdit =
        localStatus == SyncStatus.pending &&
        localUpdatedAt.isAfter(remoteUpdatedAt);
    return hasNewerEdit ? keepLocal : useRemote;
  }
}
