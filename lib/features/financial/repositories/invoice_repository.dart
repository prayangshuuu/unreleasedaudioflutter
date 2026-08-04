import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../models/paginated.dart';
import '../models/invoice.dart';

/// Invoices — same controller/data shape for both roles; admins additionally
/// get delete/mark-paid/mark-void/update-notes.
class InvoiceRepository {
  final ApiClient _client;

  InvoiceRepository(this._client);

  Future<Paginated<Invoice>> list({required bool isAdmin, int page = 1, String? status}) async {
    final path = isAdmin ? '/admin/invoices' : '/profile/billing/invoices';
    final data = await _client.get(path, query: {
      'page': page,
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return Paginated.fromJson(data as Map<String, dynamic>, Invoice.fromJson);
  }

  Future<Invoice> show({required bool isAdmin, required int id}) async {
    final path = isAdmin ? '/admin/invoices/$id' : '/profile/billing/invoices/$id';
    final data = await _client.get(path);
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  String downloadPath({required bool isAdmin, required int id}) {
    return isAdmin ? '/admin/invoices/$id/pdf' : '/profile/billing/invoices/$id/pdf';
  }

  Future<void> delete(int id) => _client.delete('/admin/invoices/$id');

  Future<Invoice> markPaid(int id) async {
    final data = await _client.post('/admin/invoices/$id/mark-paid');
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> markVoid(int id) async {
    final data = await _client.post('/admin/invoices/$id/mark-void');
    return Invoice.fromJson(data as Map<String, dynamic>);
  }

  Future<Invoice> updateNotes(int id, String? notes) async {
    final data = await _client.post('/admin/invoices/$id/update-notes', data: {'notes': notes});
    return Invoice.fromJson(data as Map<String, dynamic>);
  }
}

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository(ref.watch(apiClientProvider));
});
