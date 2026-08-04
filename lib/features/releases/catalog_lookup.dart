/// Lightweight read-only lookups used to populate pickers on the Release and
/// Track forms (labels, genres, languages, artists, credit roles). These
/// endpoints belong to other feature areas (Labels/Artists/Catalog) but are
/// read-open to any authenticated user per REST_API.md, so it's safe to read
/// them here for picker UI without touching those features' files.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_providers.dart';

/// A generic id/name pair for simple dropdown pickers.
class LookupItem {
  final String id;
  final String name;

  LookupItem({required this.id, required this.name});

  factory LookupItem.fromJson(Map<String, dynamic> json, {String idKey = 'id', String nameKey = 'name'}) =>
      LookupItem(id: json[idKey]?.toString() ?? '', name: json[nameKey]?.toString() ?? '');
}

class GenreLookup {
  final String id;
  final String name;
  final List<LookupItem> subGenres;

  GenreLookup({required this.id, required this.name, this.subGenres = const []});

  factory GenreLookup.fromJson(Map<String, dynamic> json) => GenreLookup(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        subGenres: (json['sub_genres'] as List?)?.map((e) => LookupItem.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
      );
}

/// A credit role, flattened with its parent category name for display
/// (e.g. "Composer — Lyricist").
class CreditRoleLookup {
  final String id;
  final String name;
  final String categoryName;

  CreditRoleLookup({required this.id, required this.name, required this.categoryName});

  String get label => '$categoryName — $name';
}

class CatalogLookupRepository {
  final ApiClient _client;

  CatalogLookupRepository(this._client);

  Future<List<LookupItem>> labels() => _fetchAllPages('/labels');

  Future<List<LookupItem>> artists() => _fetchAllPages('/artists', nameFallback: 'stage_name');

  Future<List<GenreLookup>> genres() async {
    final data = await _client.get('/genres');
    return (data as List).map((e) => GenreLookup.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<LookupItem>> languages() async {
    final data = await _client.get('/languages');
    return (data as List).map((e) => LookupItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<CreditRoleLookup>> creditRoles() async {
    final categoriesRaw = await _client.get('/credit-categories');
    final categories = (categoriesRaw as List).cast<Map<String, dynamic>>();

    final rolesByCategory = await Future.wait(categories.map((cat) async {
      final catId = cat['id'];
      final catName = cat['name']?.toString() ?? '';
      final rolesRaw = await _client.get('/credit-categories/$catId/roles');
      return (rolesRaw as List).cast<Map<String, dynamic>>().map((r) => CreditRoleLookup(
            id: r['id']?.toString() ?? '',
            name: r['name']?.toString() ?? '',
            categoryName: catName,
          ));
    }));

    return rolesByCategory.expand((e) => e).toList();
  }

  /// Fetches up to a handful of pages of a Laravel-paginated list endpoint —
  /// enough for a picker without pulling the entire catalog.
  Future<List<LookupItem>> _fetchAllPages(String path, {String? nameFallback}) async {
    final items = <LookupItem>[];
    var page = 1;
    while (page <= 5) {
      final data = await _client.get(path, query: {'page': page}) as Map<String, dynamic>;
      final rows = (data['data'] as List? ?? const []).cast<Map<String, dynamic>>();
      for (final row in rows) {
        final name = row['name']?.toString() ?? (nameFallback != null ? row[nameFallback]?.toString() : null) ?? '';
        items.add(LookupItem(id: row['id']?.toString() ?? '', name: name));
      }
      final meta = data['meta'] as Map<String, dynamic>?;
      final lastPage = meta?['last_page'] as int? ?? 1;
      if (page >= lastPage) break;
      page++;
    }
    return items;
  }
}

final catalogLookupRepositoryProvider = Provider<CatalogLookupRepository>((ref) {
  return CatalogLookupRepository(ref.watch(apiClientProvider));
});
