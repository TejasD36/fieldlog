import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/connectivity/connectivity_service.dart';
import '../../data/visit_repository_impl.dart';
import '../../sync/sync_coordinator.dart';
import 'visits_state.dart';

class VisitsCubit extends Cubit<VisitsState> {
  VisitsCubit(this.repository, this.syncCoordinator, this.connectivity)
      : super(const VisitsState()) {
    _connectivitySubscription = connectivity.isOnline.listen((online) {
      if (online) sync();
    });
  }

  final VisitRepositoryImpl repository;
  final SyncCoordinator syncCoordinator;
  final ConnectivityService connectivity;
  StreamSubscription<bool>? _connectivitySubscription;

  Future<void> load() async {
    await syncCoordinator.recover();
    emit(state.copyWith(visits: repository.getToday(), isLoading: false));
  }

  Future<void> refresh() async {
    emit(state.copyWith(visits: repository.getToday()));
  }

  Future<void> sync() async {
    if (state.isSyncing || syncCoordinator.isRunning) return;
    emit(state.copyWith(isSyncing: true, clearError: true));
    await syncCoordinator.syncPendingVisits();
    emit(state.copyWith(visits: repository.getToday(), isSyncing: false));
  }

  @override
  Future<void> close() async {
    await _connectivitySubscription?.cancel();
    return super.close();
  }
}
