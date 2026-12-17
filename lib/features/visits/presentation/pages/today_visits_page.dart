import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/date/date_label.dart';
import '../../data/fake_remote_visit_source.dart';
import '../../domain/sync_status.dart';
import '../cubit/log_visit_cubit.dart';
import '../cubit/visits_cubit.dart';
import '../cubit/visits_state.dart';
import '../widgets/debug_sync_controls.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/visit_card.dart';
import 'log_visit_page.dart';

class TodayVisitsPage extends StatefulWidget {
  const TodayVisitsPage({super.key});

  @override
  State<TodayVisitsPage> createState() => _TodayVisitsPageState();
}

class _TodayVisitsPageState extends State<TodayVisitsPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  Future<void> _selectDate(DateTime selectedDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Choose visit date',
    );
    if (picked != null && mounted) {
      context.read<VisitsCubit>().setSelectedDate(picked);
    }
  }

  Future<void> _openFilters(String? currentOutcome) async {
    final result = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      builder: (_) => FilterBottomSheet(initialOutcome: currentOutcome),
    );
    if (!mounted || result == null) return;
    if (result == '__clear__') {
      context.read<VisitsCubit>().setOutcomeFilter(null);
    } else {
      context.read<VisitsCubit>().setOutcomeFilter(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final remote = context.read<FakeRemoteVisitSource>();
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<VisitsCubit, VisitsState>(
            buildWhen: (previous, current) =>
                previous.selectedDate != current.selectedDate,
            builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FieldLog'),
                    Text('${dateLabel(state.selectedDate)} visits',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.normal))
                  ],
                )),
        actions: [
          BlocBuilder<VisitsCubit, VisitsState>(
              buildWhen: (previous, current) =>
                  previous.selectedDate != current.selectedDate,
              builder: (context, state) => IconButton(
                    tooltip: 'Choose date',
                    onPressed: () => _selectDate(state.selectedDate),
                    icon: const Icon(Icons.calendar_month_outlined),
                  )),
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
          final visits = state.visibleVisits;
          return RefreshIndicator(
            onRefresh: context.read<VisitsCubit>().refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                _SearchAndFilterRow(
                  controller: _searchController,
                  hasActiveFilter: state.selectedOutcome != null,
                  onQueryChanged: (query) {
                    context.read<VisitsCubit>().setSearchQuery(query);
                    setState(() {});
                  },
                  onClearQuery: () {
                    _searchController.clear();
                    context.read<VisitsCubit>().setSearchQuery('');
                    setState(() {});
                  },
                  onFilter: () => _openFilters(state.selectedOutcome),
                ),
                const SizedBox(height: 16),
                if (visits.isEmpty)
                  _EmptyVisits(
                    hasFilters: state.searchQuery.isNotEmpty ||
                        state.selectedOutcome != null,
                    onReset: () {
                      _searchController.clear();
                      context.read<VisitsCubit>().setSearchQuery('');
                      context.read<VisitsCubit>().setOutcomeFilter(null);
                      setState(() {});
                    },
                  )
                else
                  ...visits.map((visit) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: VisitCard(
                          visit: visit,
                          onRetry: visit.syncStatus == SyncStatus.failed &&
                                  !state.isSyncing
                              ? context.read<VisitsCubit>().sync
                              : null,
                        ),
                      )),
              ],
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

class _SearchAndFilterRow extends StatelessWidget {
  const _SearchAndFilterRow({
    required this.controller,
    required this.hasActiveFilter,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onFilter,
  });

  final TextEditingController controller;
  final bool hasActiveFilter;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onQueryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search visits',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClearQuery,
                      icon: const Icon(Icons.clear),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          children: [
            IconButton.filledTonal(
              tooltip: 'Filter visits',
              onPressed: onFilter,
              icon: const Icon(Icons.filter_list),
            ),
            if (hasActiveFilter)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmptyVisits extends StatelessWidget {
  const _EmptyVisits({required this.hasFilters, required this.onReset});

  final bool hasFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 100),
      child: Column(
        children: [
          Icon(Icons.storefront_outlined,
              size: 56, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(hasFilters ? 'No matching visits' : 'No visits on this date'),
          const SizedBox(height: 8),
          Text(hasFilters
              ? 'Try clearing a filter or changing your search.'
              : 'Tap + to record a visit.'),
          if (hasFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Clear search and filter'),
            ),
          ],
        ],
      ),
    );
  }
}
