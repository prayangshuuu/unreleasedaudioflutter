import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/widgets.dart';
import 'faq_models.dart';
import 'faq_repository.dart';

final _faqCategoriesProvider = FutureProvider.autoDispose<List<FaqCategory>>((ref) {
  return ref.watch(faqRepositoryProvider).categories();
});

/// Two-level browse: category list (expandable) -> published articles ->
/// article detail. Read-only — no admin CRUD is exposed on mobile.
class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(_faqCategoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: AsyncValueView<List<FaqCategory>>(
        value: categoriesAsync,
        onRetry: () => ref.invalidate(_faqCategoriesProvider),
        isEmpty: (data) => data.isEmpty,
        emptyBuilder: (context) => const EmptyState(
          icon: Icons.help_outline_rounded,
          title: 'No FAQ content yet',
        ),
        data: (categories) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                title: Text(category.name, style: Theme.of(context).textTheme.titleSmall),
                subtitle: category.description != null && category.description!.isNotEmpty
                    ? Text(category.description!, maxLines: 2, overflow: TextOverflow.ellipsis)
                    : null,
                children: category.articles.isEmpty
                    ? const [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Text('No articles in this category yet.'),
                        ),
                      ]
                    : [
                        for (final article in category.articles)
                          ListTile(
                            title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => FaqArticleDetailScreen(
                                  article: article,
                                  siblings: category.articles,
                                ),
                              ),
                            ),
                          ),
                      ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Article detail. Content is already embedded in the category payload, so
/// this reuses the data already fetched rather than re-hitting the API.
/// "Related articles" are derived client-side from the same category's list.
class FaqArticleDetailScreen extends StatelessWidget {
  final FaqArticle article;
  final List<FaqArticle> siblings;

  const FaqArticleDetailScreen({super.key, required this.article, this.siblings = const []});

  @override
  Widget build(BuildContext context) {
    final related = siblings.where((a) => a.id != article.id).take(5).toList();

    return Scaffold(
      appBar: AppBar(title: Text(article.category?.name ?? 'FAQ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(article.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(article.content, style: Theme.of(context).textTheme.bodyMedium),
          if (related.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Related articles', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final other in related)
              Card(
                child: ListTile(
                  title: Text(other.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => FaqArticleDetailScreen(article: other, siblings: siblings),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
