import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import 'currency_model.dart';

/// Currencies are read-only reference data: the `currencies` table carries
/// no editable columns of its own (see backend `CurrencyApiController`), so
/// there is no create/update/delete for this area — just live exchange rates.
class CurrencyRepository {
  final ApiClient _client;

  CurrencyRepository(this._client);

  Future<List<CurrencyModel>> list() async {
    final data = await _client.get('/currencies');
    return (data as List).map((e) => CurrencyModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}

final currencyRepositoryProvider = Provider<CurrencyRepository>((ref) {
  return CurrencyRepository(ref.watch(apiClientProvider));
});
