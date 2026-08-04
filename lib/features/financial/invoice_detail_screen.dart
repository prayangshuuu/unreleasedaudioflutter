import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/api_providers.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/invoice.dart';
import 'repositories/invoice_repository.dart';

/// `Routes.invoiceDetail` — invoice line items + status, with admin
/// mark-paid/mark-void/update-notes actions and a PDF download for everyone.
class InvoiceDetailScreen extends ConsumerStatefulWidget {
  final int invoiceId;

  const InvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  ConsumerState<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends ConsumerState<InvoiceDetailScreen> {
  Invoice? _invoice;
  bool _loading = true;
  Object? _error;
  bool _busy = false;

  bool get _isAdmin => ref.read(authProviderUserOrThrow).isAdmin;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final invoice = await ref.read(invoiceRepositoryProvider).show(isAdmin: _isAdmin, id: widget.invoiceId);
      if (!mounted) return;
      setState(() {
        _invoice = invoice;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _run(Future<void> Function() action, {String? successMessage}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (successMessage != null && mounted) showAppSnackBar(context, successMessage);
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markPaid() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Mark as paid',
      message: 'Mark invoice ${_invoice?.invoiceNumber} as paid?',
      confirmLabel: 'Mark paid',
      isDestructive: false,
    );
    if (!confirmed) return;
    await _run(() async {
      final updated = await ref.read(invoiceRepositoryProvider).markPaid(widget.invoiceId);
      if (mounted) setState(() => _invoice = updated);
    }, successMessage: 'Invoice marked as paid.');
  }

  Future<void> _markVoid() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Mark as void',
      message: 'Mark invoice ${_invoice?.invoiceNumber} as void? This cannot be undone.',
      confirmLabel: 'Mark void',
    );
    if (!confirmed) return;
    await _run(() async {
      final updated = await ref.read(invoiceRepositoryProvider).markVoid(widget.invoiceId);
      if (mounted) setState(() => _invoice = updated);
    }, successMessage: 'Invoice marked as void.');
  }

  Future<void> _editNotes() async {
    final controller = TextEditingController(text: _invoice?.notes ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Internal notes'),
        content: TextField(controller: controller, maxLines: 4, decoration: const InputDecoration(labelText: 'Notes')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (saved != true) return;
    await _run(() async {
      final updated = await ref.read(invoiceRepositoryProvider).updateNotes(widget.invoiceId, controller.text.trim());
      if (mounted) setState(() => _invoice = updated);
    }, successMessage: 'Notes updated.');
  }

  Future<void> _delete() async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete invoice',
      message: 'Permanently delete invoice ${_invoice?.invoiceNumber}? This also cancels the linked subscription plan.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;
    await _run(() async {
      await ref.read(invoiceRepositoryProvider).delete(widget.invoiceId);
      if (mounted) Navigator.of(context).pop();
    }, successMessage: 'Invoice deleted.');
  }

  Future<void> _downloadPdf() async {
    final path = ref.read(invoiceRepositoryProvider).downloadPath(isAdmin: _isAdmin, id: widget.invoiceId);
    await downloadAndOpen(
      context,
      client: ref.read(apiClientProvider),
      path: path,
      fileName: 'invoice-${_invoice?.invoiceNumber ?? widget.invoiceId}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(_invoice?.invoiceNumber ?? 'Invoice'),
        actions: [
          IconButton(icon: const Icon(Icons.picture_as_pdf_outlined), tooltip: 'Download PDF', onPressed: _downloadPdf),
        ],
      ),
      body: _loading
          ? const LoadingState()
          : _error != null
              ? ErrorState(
                  message: _error is ApiException ? (_error as ApiException).message : 'Failed to load.',
                  onRetry: _load,
                )
              : AbsorbPointer(
                  absorbing: _busy,
                  child: _buildBody(context, _invoice!, isAdmin),
                ),
    );
  }

  Widget _buildBody(BuildContext context, Invoice invoice, bool isAdmin) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppFormatters.currency(invoice.total), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            StatusBadge(status: invoice.status),
          ],
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Details',
          child: Column(
            children: [
              LabeledValue(label: 'Invoice #', value: invoice.invoiceNumber),
              if (invoice.user != null) LabeledValue(label: 'Customer', value: invoice.user!.name),
              if (invoice.plan != null) LabeledValue(label: 'Plan', value: invoice.plan!.name),
              LabeledValue(label: 'Issued', value: AppFormatters.date(invoice.issuedAt)),
              LabeledValue(label: 'Due', value: AppFormatters.date(invoice.dueAt)),
              if (invoice.paidAt != null) LabeledValue(label: 'Paid', value: AppFormatters.date(invoice.paidAt)),
              LabeledValue(label: 'Currency', value: invoice.currency),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Amounts',
          child: Column(
            children: [
              LabeledValue(label: 'Subtotal', value: AppFormatters.currency(invoice.subtotal)),
              LabeledValue(label: 'Discount', value: '-${AppFormatters.currency(invoice.discountAmount)}'),
              LabeledValue(label: 'Tax', value: AppFormatters.currency(invoice.taxAmount)),
              if (invoice.prorationCredit != null && invoice.prorationCredit != 0)
                LabeledValue(label: 'Proration credit', value: AppFormatters.currency(invoice.prorationCredit)),
              LabeledValue(label: 'Total', value: AppFormatters.currency(invoice.total)),
            ],
          ),
        ),
        if (invoice.lineItems.isNotEmpty) ...[
          const SizedBox(height: 16),
          SectionCard(
            title: 'Line items',
            child: Column(
              children: [
                for (final item in invoice.lineItems)
                  if (item is Map)
                    LabeledValue(
                      label: item['description']?.toString() ?? item['label']?.toString() ?? 'Item',
                      value: AppFormatters.currency(item['amount'] ?? item['total']),
                    ),
              ],
            ),
          ),
        ],
        if (invoice.prorationNote != null && invoice.prorationNote!.isNotEmpty) ...[
          const SizedBox(height: 16),
          SectionCard(title: 'Proration note', child: Text(invoice.prorationNote!)),
        ],
        if (isAdmin) ...[
          const SizedBox(height: 16),
          SectionCard(
            title: 'Internal notes',
            trailing: TextButton(onPressed: _editNotes, child: const Text('Edit')),
            child: Text(invoice.notes?.isNotEmpty == true ? invoice.notes! : 'No notes.'),
          ),
          const SizedBox(height: 20),
          if (!invoice.isPaid && !invoice.isVoid)
            Row(
              children: [
                Expanded(
                  child: AppOutlinedButton(label: 'Mark void', icon: Icons.block_outlined, onPressed: _markVoid),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Mark paid',
                    icon: Icons.check_circle_outline_rounded,
                    color: const Color(0xFF2ECC71),
                    onPressed: _markPaid,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Delete invoice',
            icon: Icons.delete_outline_rounded,
            color: Theme.of(context).colorScheme.error,
            onPressed: _delete,
          ),
        ],
      ],
    );
  }
}
