import 'package:flutter/material.dart';

import '../../data/fake_remote_visit_source.dart';

class DebugSyncControls extends StatelessWidget {
  const DebugSyncControls(
      {super.key, required this.remote, required this.onChanged});

  final FakeRemoteVisitSource remote;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<FakeFailureMode>(
      tooltip: 'Demo remote failure controls',
      icon: const Icon(Icons.bug_report_outlined),
      onSelected: (mode) {
        remote.failureMode = mode;
        onChanged();
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
            value: FakeFailureMode.none, child: Text('Remote: available')),
        PopupMenuItem(
            value: FakeFailureMode.failNext, child: Text('Fail next upload')),
        PopupMenuItem(
            value: FakeFailureMode.failAll, child: Text('Fail all uploads')),
      ],
    );
  }
}
