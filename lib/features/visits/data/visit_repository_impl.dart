import '../domain/sync_status.dart';
import '../domain/visit.dart';
import 'visit_local_data_source.dart';

class VisitRepositoryImpl {
  VisitRepositoryImpl(this.local);

  final VisitLocalDataSource local;

  List<Visit> getAll() => local.getAll();

  List<Visit> getToday() {
    final now = DateTime.now();
    return getAll().where((visit) {
      final date = visit.visitedAt;
      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList();
  }

  List<Visit> getPending() => getAll()
      .where((visit) =>
          visit.syncStatus == SyncStatus.pending ||
          visit.syncStatus == SyncStatus.failed)
      .toList();

  Future<void> save(Visit visit) => local.save(visit);

  Future<void> update(Visit visit) => local.save(visit);

  Future<void> recoverInterruptedSync() => local.recoverInterruptedSync();
}
