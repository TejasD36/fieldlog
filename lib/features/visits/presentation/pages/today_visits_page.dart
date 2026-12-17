import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/fake_remote_visit_source.dart';
import '../cubit/log_visit_cubit.dart';
import '../cubit/visits_cubit.dart';
import '../cubit/visits_state.dart';
import '../widgets/debug_sync_controls.dart';
import '../widgets/visit_card.dart';
import 'log_visit_page.dart';

class TodayVisitsPage extends StatefulWidget {
  const TodayVisitsPage({super.key});

  @override
  State<TodayVisitsPage> createState() => _TodayVisitsPageState();
}

class _TodayVisitsPageState extends State<TodayVisitsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<VisitsCubit>().load());
  }

  Future<void> _openLogVisit() async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BlocProvider.value(
            value: context.read<LogVisitCubit>(),
            child: const LogVisitPage())));
    if (mounted) context.read<VisitsCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    final remote = context.read<FakeRemoteVisitSource>();
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FieldLog'),
            Text("Today's visits",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal))
          ],
        ),
        actions: [
          DebugSyncControls(remote: remote, onChanged: () => setState(() {})),
          BlocBuilder<VisitsCubit, VisitsState>(
            buildWhen: (previous, current) =>
                previous.isSyncing != current.isSyncing,
            builder: (context, state) => IconButton(
              tooltip: 'Sync pending visits',
              onPressed:
                  state.isSyncing ? null : context.read<VisitsCubit>().sync,
              icon: state.isSyncing
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.sync),
            ),
          ),
        ],
      ),
      body: BlocBuilder<VisitsCubit, VisitsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.visits.isEmpty) {
            return RefreshIndicator(
              onRefresh: context.read<VisitsCubit>().refresh,
              child: ListView(children: const [
                SizedBox(height: 180),
                Icon(Icons.storefront_outlined, size: 56),
                SizedBox(height: 16),
                Center(child: Text('No visits logged today')),
                SizedBox(height: 8),
                Center(child: Text('Tap + to record your first visit.'))
              ]),
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<VisitsCubit>().refresh,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: state.visits.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) => VisitCard(visit: state.visits[index]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openLogVisit,
        icon: const Icon(Icons.add),
        label: const Text('Log visit'),
      ),
    );
  }
}
