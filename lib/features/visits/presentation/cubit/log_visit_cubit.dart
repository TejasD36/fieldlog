import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../data/visit_repository_impl.dart';
import '../../domain/sync_status.dart';
import '../../domain/visit.dart';

class LogVisitCubit extends Cubit<bool> {
  LogVisitCubit(this.repository) : super(false);

  final VisitRepositoryImpl repository;

  Future<void> save(
      {required String shopName,
      required String outcome,
      required String note}) async {
    emit(true);
    await repository.save(
      Visit(
        id: Uuid().v4(),
        shopName: shopName.trim(),
        outcome: outcome,
        note: note.trim(),
        visitedAt: DateTime.now(),
        syncStatus: SyncStatus.pending,
        attemptCount: 0,
      ),
    );
    emit(false);
  }
}
