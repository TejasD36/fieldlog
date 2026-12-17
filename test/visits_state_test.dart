import 'package:flutter_test/flutter_test.dart';

import 'package:fieldlog/core/date/date_label.dart';
import 'package:fieldlog/features/visits/domain/sync_status.dart';
import 'package:fieldlog/features/visits/domain/visit.dart';
import 'package:fieldlog/features/visits/presentation/cubit/visits_state.dart';

Visit visit({
  required String shopName,
  required DateTime date,
  String outcome = 'Successful',
  String note = '',
}) =>
    Visit(
      id: shopName,
      shopName: shopName,
      outcome: outcome,
      note: note,
      visitedAt: date,
      syncStatus: SyncStatus.synced,
      attemptCount: 0,
    );

void main() {
  final today = DateTime(2026, 9, 8, 10);

  test('shows only the selected date and searches shop names and notes', () {
    final state = VisitsState(
      selectedDate: today,
      searchQuery: 'market',
      allVisits: [
        visit(shopName: 'Morning Market', date: today),
        visit(shopName: 'Corner Shop', date: today, note: 'market display'),
        visit(shopName: 'Old Market', date: DateTime(2026, 9, 7)),
      ],
    );

    expect(state.visibleVisits.map((item) => item.shopName),
        ['Morning Market', 'Corner Shop']);
  });

  test('filters selected date by outcome', () {
    final state = VisitsState(
      selectedDate: today,
      selectedOutcome: 'No answer',
      allVisits: [
        visit(shopName: 'A', date: today),
        visit(shopName: 'B', date: today, outcome: 'No answer'),
        visit(shopName: 'C', date: DateTime(2026, 9, 7), outcome: 'No answer'),
      ],
    );

    expect(state.visibleVisits.map((item) => item.shopName), ['B']);
  });

  test('formats today, yesterday, and older dates', () {
    expect(dateLabel(DateTime(2026, 9, 8), now: today), 'Today');
    expect(dateLabel(DateTime(2026, 9, 7), now: today), 'Yesterday');
    expect(dateLabel(DateTime(2026, 9, 6), now: today), '6th Sept, 2026');
  });
}
