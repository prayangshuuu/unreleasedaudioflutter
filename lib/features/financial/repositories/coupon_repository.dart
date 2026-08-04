import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../models/paginated.dart';
import '../models/coupon.dart';

/// Wraps every `/admin/coupons/*` endpoint.
class CouponRepository {
  final ApiClient _client;

  CouponRepository(this._client);

  Future<Paginated<Coupon>> list({int page = 1}) async {
    final data = await _client.get('/admin/coupons', query: {'page': page});
    return Paginated.fromJson(data as Map<String, dynamic>, Coupon.fromJson);
  }

  Future<Coupon> show(int id) async {
    final data = await _client.get('/admin/coupons/$id');
    return Coupon.fromJson(data as Map<String, dynamic>);
  }

  Future<Coupon> create({
    required String code,
    required String type,
    required double value,
    String? currency,
    int? maxUses,
    String? expiresAt,
    bool isActive = true,
  }) async {
    final data = await _client.post('/admin/coupons', data: {
      'code': code,
      'type': type,
      'value': value,
      if (currency != null) 'currency': currency,
      if (maxUses != null) 'max_uses': maxUses,
      if (expiresAt != null) 'expires_at': expiresAt,
      'is_active': isActive,
    });
    return Coupon.fromJson(data as Map<String, dynamic>);
  }

  Future<Coupon> update(
    int id, {
    String? code,
    String? type,
    double? value,
    String? currency,
    int? maxUses,
    String? expiresAt,
    bool? isActive,
  }) async {
    final data = await _client.put('/admin/coupons/$id', data: {
      if (code != null) 'code': code,
      if (type != null) 'type': type,
      if (value != null) 'value': value,
      if (currency != null) 'currency': currency,
      if (maxUses != null) 'max_uses': maxUses,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (isActive != null) 'is_active': isActive,
    });
    return Coupon.fromJson(data as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _client.delete('/admin/coupons/$id');
}

final couponRepositoryProvider = Provider<CouponRepository>((ref) {
  return CouponRepository(ref.watch(apiClientProvider));
});
