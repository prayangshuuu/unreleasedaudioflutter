import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';
import '../../models/paginated.dart';
import 'faq_models.dart';

class FaqRepository {
  final ApiClient _client;

  FaqRepository(this._client);

  /// `/faqs/categories` returns a plain array (not a paginator), each
  /// category already embedding its published articles.
  Future<List<FaqCategory>> categories() async {
    final data = await _client.get('/faqs/categories');
    final rawList = data is List
        ? data
        : (data is Map && data['data'] is List ? data['data'] as List : const []);
    return rawList.map((e) => FaqCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FaqCategory> category(String slug) async {
    final data = await _client.get('/faqs/categories/$slug');
    return FaqCategory.fromJson(data as Map<String, dynamic>);
  }

  Future<Paginated<FaqArticle>> articles({int page = 1, String? search, String? category}) async {
    final data = await _client.get('/faqs/articles', query: {
      'page': page,
      if (search != null && search.isNotEmpty) 'search': search,
      'category': ?category,
    });
    if (data is List) {
      return Paginated.fromList(data, FaqArticle.fromJson);
    }
    return Paginated.fromJson(data as Map<String, dynamic>, FaqArticle.fromJson);
  }

  Future<FaqArticle> article(String slug) async {
    final data = await _client.get('/faqs/articles/$slug');
    return FaqArticle.fromJson(data as Map<String, dynamic>);
  }
}

final faqRepositoryProvider = Provider<FaqRepository>((ref) {
  return FaqRepository(ref.watch(apiClientProvider));
});
