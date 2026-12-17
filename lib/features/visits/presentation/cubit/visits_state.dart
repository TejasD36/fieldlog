import '../../domain/visit.dart';

class VisitsState {
  const VisitsState({
    this.allVisits = const [],
    required this.selectedDate,
    this.searchQuery = '',
    this.selectedOutcome,
    this.isLoading = true,
    this.isSyncing = false,
    this.error,
  });

  factory VisitsState.initial() => VisitsState(selectedDate: DateTime.now());

  final List<Visit> allVisits;
  final DateTime selectedDate;
  final String searchQuery;
  final String? selectedOutcome;
  final bool isLoading;
  final bool isSyncing;
  final String? error;

  List<Visit> get visibleVisits {
    final query = searchQuery.trim().toLowerCase();
    return allVisits.where((visit) {
      final sameDate = visit.visitedAt.year == selectedDate.year &&
          visit.visitedAt.month == selectedDate.month &&
          visit.visitedAt.day == selectedDate.day;
      final matchesOutcome =
          selectedOutcome == null || visit.outcome == selectedOutcome;
      final matchesSearch = query.isEmpty ||
          visit.shopName.toLowerCase().contains(query) ||
          visit.note.toLowerCase().contains(query);
      return sameDate && matchesOutcome && matchesSearch;
    }).toList();
  }

  VisitsState copyWith({
    List<Visit>? allVisits,
    DateTime? selectedDate,
    String? searchQuery,
    Object? selectedOutcome = _unchanged,
    bool? isLoading,
    bool? isSyncing,
    String? error,
    bool clearError = false,
  }) =>
      VisitsState(
        allVisits: allVisits ?? this.allVisits,
        selectedDate: selectedDate ?? this.selectedDate,
        searchQuery: searchQuery ?? this.searchQuery,
        selectedOutcome: identical(selectedOutcome, _unchanged)
            ? this.selectedOutcome
            : selectedOutcome as String?,
        isLoading: isLoading ?? this.isLoading,
        isSyncing: isSyncing ?? this.isSyncing,
        error: clearError ? null : error ?? this.error,
      );
}

const _unchanged = Object();
