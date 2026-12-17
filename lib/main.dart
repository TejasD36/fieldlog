import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'core/connectivity/connectivity_service.dart';
import 'features/visits/data/fake_remote_visit_source.dart';
import 'features/visits/data/visit_local_data_source.dart';
import 'features/visits/data/visit_repository_impl.dart';
import 'features/visits/sync/sync_coordinator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<Map>('visits');
  final local = VisitLocalDataSource(box);
  final repository = VisitRepositoryImpl(local);
  final remote = FakeRemoteVisitSource();
  final coordinator = SyncCoordinator(repository, remote);
  runApp(FieldLogApp(
    repository: repository,
    remote: remote,
    coordinator: coordinator,
    connectivity: ConnectivityService(Connectivity()),
  ));
}
