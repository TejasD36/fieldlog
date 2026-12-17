import 'package:flutter/material.dart';

import '../../domain/visit.dart';
import '../../../../core/date/date_label.dart';
import 'sync_status_chip.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, this.onRetry});

  final Visit visit;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(visit.visitedAt),
      alwaysUse24HourFormat: false,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    visit.shopName,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                SyncStatusChip(status: visit.syncStatus, onRetry: onRetry),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(visit.outcome,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary)),
                Text('• ${dateLabel(visit.visitedAt)} • $time',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(visit.note, style: Theme.of(context).textTheme.bodyMedium),
            ],
            if (visit.lastSyncError != null) ...[
              const SizedBox(height: 8),
              Text(
                visit.lastSyncError!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
