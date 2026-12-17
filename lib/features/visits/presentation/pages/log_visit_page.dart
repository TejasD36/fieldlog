import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/log_visit_cubit.dart';

class LogVisitPage extends StatefulWidget {
  const LogVisitPage({super.key});

  @override
  State<LogVisitPage> createState() => _LogVisitPageState();
}

class _LogVisitPageState extends State<LogVisitPage> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  String? _outcome;
  static const outcomes = [
    'Successful',
    'Follow-up needed',
    'No answer',
    'Closed'
  ];

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<LogVisitCubit>().save(
          shopName: _shopController.text,
          outcome: _outcome!,
          note: _noteController.text,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log a visit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text('Capture the visit while it is fresh.',
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            TextFormField(
              controller: _shopController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  labelText: 'Shop name',
                  hintText: 'e.g. Green Valley Grocers'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a shop name'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _outcome,
              decoration: const InputDecoration(labelText: 'Visit outcome'),
              items: outcomes
                  .map((value) =>
                      DropdownMenuItem(value: value, child: Text(value)))
                  .toList(),
              onChanged: (value) => setState(() => _outcome = value),
              validator: (value) => value == null ? 'Choose an outcome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Add useful context for the next visit'),
            ),
            const SizedBox(height: 28),
            BlocBuilder<LogVisitCubit, bool>(
              builder: (context, saving) => FilledButton.icon(
                onPressed: saving ? null : _save,
                icon: saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save_outlined),
                label: Text(saving ? 'Saving locally…' : 'Save visit'),
              ),
            ),
            const SizedBox(height: 12),
            Text('Your visit is saved on this device first and can sync later.',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
