import 'billing_profile.dart';
import 'parsing.dart';

/// Mirrors `InvoiceResource`. `status` is one of `unpaid`, `paid`, `void`.
class Invoice {
  final int id;
  final String invoiceNumber;
  final RefSummary? user;
  final RefSummary? plan;
  final BillingProfile? billingProfile;
  final double subtotal;
  final double discountAmount;
  final double taxAmount;
  final double total;
  final double? prorationCredit;
  final String? prorationNote;
  final List<dynamic> lineItems;
  final String currency;
  final String? baseCurrency;
  final double? exchangeRate;
  final String status;
  final bool isProforma;
  final String? issuedAt;
  final String? dueAt;
  final String? paidAt;
  final String? notes;
  final String? createdAt;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    this.user,
    this.plan,
    this.billingProfile,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.total,
    this.prorationCredit,
    this.prorationNote,
    this.lineItems = const [],
    required this.currency,
    this.baseCurrency,
    this.exchangeRate,
    required this.status,
    required this.isProforma,
    this.issuedAt,
    this.dueAt,
    this.paidAt,
    this.notes,
    this.createdAt,
  });

  bool get isPaid => status == 'paid';
  bool get isVoid => status == 'void';

  factory Invoice.fromJson(Map<String, dynamic> json) {
    final billingProfileJson = json['billing_profile'];
    return Invoice(
      id: asInt(json['id']),
      invoiceNumber: json['invoice_number']?.toString() ?? '',
      user: RefSummary.fromJsonOrNull(json['user']),
      plan: RefSummary.fromJsonOrNull(json['plan']),
      billingProfile: (billingProfileJson is Map && billingProfileJson.isNotEmpty)
          ? BillingProfile.fromJson(billingProfileJson.cast<String, dynamic>())
          : null,
      subtotal: asDouble(json['subtotal']),
      discountAmount: asDouble(json['discount_amount']),
      taxAmount: asDouble(json['tax_amount']),
      total: asDouble(json['total']),
      prorationCredit: asDoubleOrNull(json['proration_credit']),
      prorationNote: json['proration_note']?.toString(),
      lineItems: (json['line_items'] is List) ? json['line_items'] as List : const [],
      currency: json['currency']?.toString() ?? 'USD',
      baseCurrency: json['base_currency']?.toString(),
      exchangeRate: asDoubleOrNull(json['exchange_rate']),
      status: json['status']?.toString() ?? 'unpaid',
      isProforma: json['is_proforma'] as bool? ?? false,
      issuedAt: json['issued_at']?.toString(),
      dueAt: json['due_at']?.toString(),
      paidAt: json['paid_at']?.toString(),
      notes: json['notes']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
