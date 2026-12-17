import 'package:flutter/material.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key, this.initialOutcome});

  final String? initialOutcome;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  static const outcomes = [
    'Successful',
    'No answer',
    'Closed',
    'Follow-up needed',
  ];

  late String? selectedOutcome = widget.initialOutcome;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Filter visits',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop('__clear__'),
                  child: const Text('Clear filter'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: outcomes
                  .map((outcome) => FilterChip(
                        label: Text(outcome),
                        selected: selectedOutcome == outcome,
                        onSelected: (_) =>
                            setState(() => selectedOutcome = outcome),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(selectedOutcome),
                child: const Text('Apply filter'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
