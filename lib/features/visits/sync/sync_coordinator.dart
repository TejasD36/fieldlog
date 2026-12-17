import '../data/fake_remote_visit_source.dart';
import '../data/visit_repository_impl.dart';
import '../domain/sync_status.dart';

class SyncCoordinator {
  SyncCoordinator(this.repository, this.remote);

  final VisitRepositoryImpl repository;
  final FakeRemoteVisitSource remote;
  bool _isRunning = false;

  bool get isRunning => _isRunning;

  Future<void> recover() => repository.recoverInterruptedSync();

  Future<void> syncPendingVisits() async {
    if (_isRunning) return;
    _isRunning = true;
    try {
      for (final visit in repository.getPending()) {
        final syncing =
            visit.copyWith(syncStatus: SyncStatus.syncing, clearError: true);
        await repository.update(syncing);
        try {
          await remote.upload(syncing);
          await repository
              .update(syncing.copyWith(syncStatus: SyncStatus.synced));
        } catch (error) {
          await repository.update(
            syncing.copyWith(
              syncStatus: SyncStatus.failed,
              attemptCount: syncing.attemptCount + 1,
              lastSyncError: error.toString(),
            ),
          );
        }
      }
    } finally {
      _isRunning = false;
    }
  }
}
