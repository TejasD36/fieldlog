import 'package:flutter/material.dart';

import '../../domain/sync_status.dart';

class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key, required this.status, this.onRetry});

  final SyncStatus status;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = switch (status) {
      SyncStatus.synced => (Colors.green, Icons.check_circle_outline),
      SyncStatus.failed => (Colors.deepOrange, Icons.sync_problem_outlined),
      SyncStatus.syncing => (Colors.blue, Icons.sync),
      SyncStatus.pending => (Colors.blueGrey, Icons.schedule_outlined),
    };
    final chip = Chip(
      avatar: Icon(colors.$2, size: 16, color: colors.$1),
      label: Text(status.label),
      labelStyle: TextStyle(color: colors.$1, fontWeight: FontWeight.w600),
      side: BorderSide(color: colors.$1.withValues(alpha: 0.25)),
      backgroundColor: colors.$1.withValues(alpha: 0.08),
      visualDensity: VisualDensity.compact,
    );
    return Semantics(
      button: onRetry != null,
      label: onRetry == null
          ? 'Synchronization status: ${status.label}'
          : 'Synchronization status: ${status.label}. Tap to retry synchronization.',
      child: onRetry == null
          ? chip
          : InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onRetry,
              child: chip,
            ),
    );
  }
}
