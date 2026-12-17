import 'package:hive_ce/hive.dart';

import '../domain/sync_status.dart';
import '../domain/visit.dart';

class VisitLocalDataSource {
  VisitLocalDataSource(this.box);

  final Box<Map> box;

  List<Visit> getAll() => box.values.map(Visit.fromMap).toList()
    ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));

  Future<void> save(Visit visit) => box.put(visit.id, visit.toMap());

  Future<void> recoverInterruptedSync() async {
    for (final visit
        in getAll().where((v) => v.syncStatus == SyncStatus.syncing)) {
      await save(visit.copyWith(syncStatus: SyncStatus.pending));
    }
  }
}
