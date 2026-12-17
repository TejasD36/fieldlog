import '../../domain/visit.dart';

class VisitsState {
  const VisitsState({
    this.visits = const [],
    this.isLoading = true,
    this.isSyncing = false,
    this.error,
  });

  final List<Visit> visits;
  final bool isLoading;
  final bool isSyncing;
  final String? error;

  VisitsState copyWith({
    List<Visit>? visits,
    bool? isLoading,
    bool? isSyncing,
    String? error,
    bool clearError = false,
  }) =>
      VisitsState(
        visits: visits ?? this.visits,
        isLoading: isLoading ?? this.isLoading,
        isSyncing: isSyncing ?? this.isSyncing,
        error: clearError ? null : error ?? this.error,
      );
}
