enum SyncStatus {
  pending,
  synced;

  static SyncStatus fromName(String name) => SyncStatus.values.byName(name);
}
