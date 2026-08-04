import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../models/billing_profile.dart';
import '../models/tax_information.dart';

/// The authenticated customer's own billing profile & tax information.
class BillingRepository {
  final ApiClient _client;

  BillingRepository(this._client);

  Future<BillingProfileOverview> billingProfile() async {
    final data = await _client.get('/profile/billing/details');
    return BillingProfileOverview.fromJson(data as Map<String, dynamic>);
  }

  Future<BillingProfile> updateBillingProfile({
    String? billingAddress,
    required String billingCountry,
    String? vatNumber,
    double? taxRate,
  }) async {
    final data = await _client.put('/profile/billing/details', data: {
      'billing_address': billingAddress,
      'billing_country': billingCountry,
      'vat_number': vatNumber,
      'tax_rate': taxRate,
    });
    return BillingProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<TaxInformation?> taxInformation() async {
    final data = await _client.get('/profile/billing/tax');
    if (data == null) return null;
    return TaxInformation.fromJson(data as Map<String, dynamic>);
  }

  Future<TaxInformation> submitTaxInformation({
    required String formType,
    required String legalName,
    String? entityType,
    required String tinEncrypted,
    required String addressLine1,
    String? addressLine2,
    required String city,
    String? state,
    String? postalCode,
    required String country,
    bool treatyBenefitsClaimed = false,
    required String digitalSignature,
    String? documentFilePath,
  }) async {
    final fields = <String, dynamic>{
      'form_type': formType,
      'legal_name': legalName,
      if (entityType != null) 'entity_type': entityType,
      'tin_encrypted': tinEncrypted,
      'address_line_1': addressLine1,
      if (addressLine2 != null) 'address_line_2': addressLine2,
      'city': city,
      if (state != null) 'state': state,
      if (postalCode != null) 'postal_code': postalCode,
      'country': country,
      'treaty_benefits_claimed': treatyBenefitsClaimed ? '1' : '0',
      'digital_signature': digitalSignature,
    };

    final data = documentFilePath != null
        ? await _client.multipart(
            '/profile/billing/tax',
            fields: fields,
            files: {'document_file': documentFilePath},
          )
        : await _client.post('/profile/billing/tax', data: fields);

    return TaxInformation.fromJson(data as Map<String, dynamic>);
  }
}

final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  return BillingRepository(ref.watch(apiClientProvider));
});

final billingProfileProvider = FutureProvider.autoDispose<BillingProfileOverview>((ref) {
  return ref.watch(billingRepositoryProvider).billingProfile();
});

final taxInformationProvider = FutureProvider.autoDispose<TaxInformation?>((ref) {
  return ref.watch(billingRepositoryProvider).taxInformation();
});
