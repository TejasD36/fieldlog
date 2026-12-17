enum SyncStatus { pending, syncing, synced, failed }

extension SyncStatusLabel on SyncStatus {
  String get label => switch (this) {
        SyncStatus.pending => 'Pending',
        SyncStatus.syncing => 'Syncing',
        SyncStatus.synced => 'Synced',
        SyncStatus.failed => 'Retry needed',
      };
}
