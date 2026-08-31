class FaqCategoryRef {
  final int id;
  final String name;
  final String slug;

  FaqCategoryRef({required this.id, required this.name, required this.slug});

  factory FaqCategoryRef.fromJson(Map<String, dynamic> json) => FaqCategoryRef(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
      );
}

class FaqArticle {
  final int id;
  final int faqCategoryId;
  final String title;
  final String slug;
  final String content;
  final bool isPublished;
  final FaqCategoryRef? category;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<FaqArticle> relatedArticles;

  FaqArticle({
    required this.id,
    required this.faqCategoryId,
    required this.title,
    required this.slug,
    required this.content,
    required this.isPublished,
    this.category,
    this.createdAt,
    this.updatedAt,
    this.relatedArticles = const [],
  });

  factory FaqArticle.fromJson(Map<String, dynamic> json) => FaqArticle(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        faqCategoryId: json['faq_category_id'] is int
            ? json['faq_category_id'] as int
            : int.tryParse(json['faq_category_id']?.toString() ?? '') ?? 0,
        title: json['title']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        content: json['content']?.toString() ?? '',
        isPublished: json['is_published'] is bool
            ? json['is_published'] as bool
            : (json['is_published'] == 1 || json['is_published'] == '1'),
        category: json['category'] is Map<String, dynamic>
            ? FaqCategoryRef.fromJson(json['category'] as Map<String, dynamic>)
            : null,
        createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
        updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
        relatedArticles: (json['related_articles'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map((e) => FaqArticle.fromJson(e))
                .toList() ??
            const [],
      );
}

class FaqCategory {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final int? articlesCount;
  final List<FaqArticle> articles;

  FaqCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.articlesCount,
    this.articles = const [],
  });

  factory FaqCategory.fromJson(Map<String, dynamic> json) => FaqCategory(
        id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
        name: json['name']?.toString() ?? '',
        slug: json['slug']?.toString() ?? '',
        description: json['description']?.toString(),
        articlesCount: json['articles_count'] is int
            ? json['articles_count'] as int
            : int.tryParse(json['articles_count']?.toString() ?? ''),
        articles: (json['articles'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .map((e) => FaqArticle.fromJson(e))
                .toList() ??
            const [],
      );
}
