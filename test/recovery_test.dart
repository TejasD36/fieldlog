import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:fieldlog/features/visits/data/visit_local_data_source.dart';
import 'package:fieldlog/features/visits/domain/sync_status.dart';
import 'package:fieldlog/features/visits/domain/visit.dart';

void main() {
  test('startup recovery changes interrupted syncing records to pending',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('fieldlog-recovery-');
    Hive.init(directory.path);
    final box = await Hive.openBox<Map>(
        'recovery-${DateTime.now().microsecondsSinceEpoch}');
    final local = VisitLocalDataSource(box);
    final visit = Visit(
      id: 'interrupted',
      shopName: 'Corner Shop',
      outcome: 'Successful',
      note: '',
      visitedAt: DateTime.now(),
      syncStatus: SyncStatus.syncing,
      attemptCount: 0,
    );

    await local.save(visit);
    await local.recoverInterruptedSync();

    expect(local.getAll().single.syncStatus, SyncStatus.pending);
    await box.close();
    await directory.delete(recursive: true);
  });
}
