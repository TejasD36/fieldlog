import 'sync_status.dart';

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitedAt,
    required this.syncStatus,
    required this.attemptCount,
    this.lastSyncError,
  });

  final String id;
  final String shopName;
  final String outcome;
  final String note;
  final DateTime visitedAt;
  final SyncStatus syncStatus;
  final int attemptCount;
  final String? lastSyncError;

  Visit copyWith({
    SyncStatus? syncStatus,
    int? attemptCount,
    String? lastSyncError,
    bool clearError = false,
  }) {
    return Visit(
      id: id,
      shopName: shopName,
      outcome: outcome,
      note: note,
      visitedAt: visitedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      attemptCount: attemptCount ?? this.attemptCount,
      lastSyncError: clearError ? null : lastSyncError ?? this.lastSyncError,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'shopName': shopName,
        'outcome': outcome,
        'note': note,
        'visitedAt': visitedAt.toUtc().toIso8601String(),
        'syncStatus': syncStatus.name,
        'attemptCount': attemptCount,
        'lastSyncError': lastSyncError,
      };

  factory Visit.fromMap(Map<dynamic, dynamic> map) {
    return Visit(
      id: map['id'] as String,
      shopName: map['shopName'] as String,
      outcome: map['outcome'] as String,
      note: (map['note'] as String?) ?? '',
      visitedAt: DateTime.parse(map['visitedAt'] as String).toLocal(),
      syncStatus: SyncStatus.values.byName(map['syncStatus'] as String),
      attemptCount: (map['attemptCount'] as int?) ?? 0,
      lastSyncError: map['lastSyncError'] as String?,
    );
  }
}
