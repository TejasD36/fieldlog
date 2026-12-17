import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fieldlog/features/visits/domain/sync_status.dart';
import 'package:fieldlog/features/visits/domain/visit.dart';
import 'package:fieldlog/features/visits/presentation/widgets/visit_card.dart';

void main() {
  testWidgets('Retry needed chip invokes synchronization callback',
      (tester) async {
    var retryTapped = false;
    final visit = Visit(
      id: 'failed-visit',
      shopName: 'Corner Shop',
      outcome: 'No answer',
      note: '',
      visitedAt: DateTime(2026, 9, 8, 10),
      syncStatus: SyncStatus.failed,
      attemptCount: 1,
      lastSyncError: 'Remote unavailable',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: VisitCard(
          visit: visit,
          onRetry: () => retryTapped = true,
        ),
      ),
    ));

    await tester.tap(find.text('Retry needed'));
    expect(retryTapped, isTrue);
  });
}
