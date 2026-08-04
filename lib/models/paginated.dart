/// Wraps a Laravel paginator response: `{ data, links, meta }`.
class Paginated<T> {
  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasMore;

  Paginated({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  }) : hasMore = currentPage < lastPage;

  factory Paginated.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final rawItems = (json['data'] as List? ?? const [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();

    // Most endpoints wrap pagination info under `meta`. A few controllers
    // return a raw Laravel paginator instead (current_page/last_page/total
    // sitting at the top level, alongside `data`) — fall back to those.
    final meta = json['meta'] as Map<String, dynamic>?;

    return Paginated<T>(
      items: rawItems,
      currentPage: meta?['current_page'] as int? ?? json['current_page'] as int? ?? 1,
      lastPage: meta?['last_page'] as int? ?? json['last_page'] as int? ?? 1,
      total: meta?['total'] as int? ?? json['total'] as int? ?? rawItems.length,
    );
  }

  /// For endpoints that return a plain JSON array instead of a paginator.
  factory Paginated.fromList(
    List<dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final items = json.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    return Paginated<T>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  Paginated<T> appending(Paginated<T> next) {
    return Paginated<T>(
      items: [...items, ...next.items],
      currentPage: next.currentPage,
      lastPage: next.lastPage,
      total: next.total,
    );
  }
}
