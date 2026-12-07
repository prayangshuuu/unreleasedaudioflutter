import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'ticket_models.dart';
import 'ticket_repository.dart';

class TicketCreateScreen extends ConsumerStatefulWidget {
  const TicketCreateScreen({super.key});

  @override
  ConsumerState<TicketCreateScreen> createState() => _TicketCreateScreenState();
}

class _TicketCreateScreenState extends ConsumerState<TicketCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _category = kTicketCategories.keys.first;
  String _priority = 'medium';
  bool _submitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await ref.read(ticketRepositoryProvider).create(
            subject: _subjectController.text.trim(),
            category: _category,
            priority: _priority,
            content: _messageController.text.trim(),
          );
      if (mounted) context.pop(true);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Scaffold(
      appBar: AppBar(title: const Text('New ticket')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(labelText: 'Subject'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Subject is required.' : null,
            ),
            SizedBox(height: tokens.spaceBase),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category / department'),
              items: [
                for (final entry in kTicketCategories.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            SizedBox(height: tokens.spaceBase),
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: [
                for (final entry in kTicketPriorities.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: (v) => setState(() => _priority = v ?? _priority),
            ),
            SizedBox(height: tokens.spaceBase),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(labelText: 'Describe your issue', alignLabelWithHint: true),
              maxLines: 6,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Describe your issue.' : null,
            ),
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(label: 'Send ticket', isLoading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
