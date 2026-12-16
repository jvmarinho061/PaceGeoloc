import 'package:project/features/activity/data/local/activity_entity.dart';
import 'package:project/features/activity/data/local/activity_point_entity.dart';
import 'package:project/features/activity/data/remote/activity_remote_data_source.dart';
import 'package:project/features/activity/data/remote/remote_activity.dart';

/// Servidor em memória, compartilhado pelos aparelhos do teste.
class FakeActivityRemoteDataSource implements ActivityRemoteDataSource {
  FakeActivityRemoteDataSource({this.maxPointsPerPush = 499});

  @override
  final int maxPointsPerPush;

  final changes = <String, RemoteActivity>{};
  final points = <String, Map<int, ActivityPointEntity>>{};

  /// Operações recebidas, como `pontos a1 0-2` ou `atividade a1 3-4`.
  final calls = <String>[];

  /// Chamada antes de cada envio; serve para falhar ou editar no meio dele.
  Future<void> Function(String call) beforePush = (_) async {};

  /// Cursor recebido em cada busca de mudanças.
  final cursors = <int?>[];

  /// Chamada antes de baixar os pontos; serve para falhar no meio da leitura.
  Future<void> Function(String activityId) beforeFetchPoints = (_) async {};

  int _clock = 0;

  @override
  Future<List<RemoteActivity>> fetchChanges({int? after}) async {
    cursors.add(after);
    return changes.values
        .where((change) => change.cursor > (after ?? 0))
        .toList()
      ..sort((a, b) => a.cursor.compareTo(b.cursor));
  }

  @override
  Future<List<ActivityPointEntity>> fetchPoints(
    String activityId, {
    int? afterSequence,
  }) async {
    await beforeFetchPoints(activityId);
    calls.add('baixar $activityId depois de $afterSequence');
    final stored = points[activityId]?.values ?? const [];
    return stored
        .where((point) => point.sequence > (afterSequence ?? -1))
        .toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
  }

  @override
  Future<void> pushPoints(
    String activityId,
    List<ActivityPointEntity> points,
  ) async {
    await _receive('pontos $activityId${_range(points)}');
    _store(activityId, points);
  }

  @override
  Future<void> pushActivity(
    ActivityEntity activity,
    List<ActivityPointEntity> points,
  ) async {
    await _receive('atividade ${activity.activityId}${_range(points)}');
    _store(activity.activityId, points);
    _change(activity, activity);
  }

  @override
  Future<void> pushDeletion(ActivityEntity activity) async {
    await _receive('excluir ${activity.activityId}');
    _change(activity, null);
    points.remove(activity.activityId);
  }

  Future<void> _receive(String call) async {
    await beforePush(call);
    calls.add(call);
  }

  void _store(String activityId, List<ActivityPointEntity> sent) {
    final stored = points.putIfAbsent(activityId, () => {});
    for (final point in sent) {
      stored[point.sequence] = point;
    }
  }

  // O servidor não conhece o estado de sincronização do aparelho.
  void _change(ActivityEntity sent, ActivityEntity? activity) {
    changes[sent.activityId] = RemoteActivity(
      activityId: sent.activityId,
      updatedAt: sent.updatedAt,
      cursor: ++_clock,
      activity: activity == null
          ? null
          : ActivityEntity.fromMap(
              activity.toMap()
                ..[ActivityEntity.colSyncStatus] = 'pending'
                ..[ActivityEntity.colSyncedAt] = null
                ..[ActivityEntity.colSyncedSequence] = null,
            ),
    );
  }

  String _range(List<ActivityPointEntity> points) =>
      points.isEmpty ? '' : ' ${points.first.sequence}-${points.last.sequence}';
}
