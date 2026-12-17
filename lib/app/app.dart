import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/connectivity/connectivity_service.dart';
import '../features/visits/data/fake_remote_visit_source.dart';
import '../features/visits/data/visit_repository_impl.dart';
import '../features/visits/presentation/cubit/log_visit_cubit.dart';
import '../features/visits/presentation/cubit/visits_cubit.dart';
import '../features/visits/presentation/pages/today_visits_page.dart';
import '../features/visits/sync/sync_coordinator.dart';
import 'theme.dart';

class FieldLogApp extends StatelessWidget {
  const FieldLogApp(
      {super.key,
      required this.repository,
      required this.remote,
      required this.coordinator,
      required this.connectivity});

  final VisitRepositoryImpl repository;
  final FakeRemoteVisitSource remote;
  final SyncCoordinator coordinator;
  final ConnectivityService connectivity;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<FakeRemoteVisitSource>.value(
      value: remote,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) =>
                  VisitsCubit(repository, coordinator, connectivity)),
          BlocProvider(create: (_) => LogVisitCubit(repository)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FieldLog',
          theme: fieldLogTheme(Brightness.light),
          darkTheme: fieldLogTheme(Brightness.dark),
          themeMode: ThemeMode.system,
          home: const TodayVisitsPage(),
        ),
      ),
    );
  }
}
