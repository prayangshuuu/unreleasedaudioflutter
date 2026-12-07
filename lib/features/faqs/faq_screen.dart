import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'faq_models.dart';
import 'faq_repository.dart';

final _faqCategoriesProvider = FutureProvider.autoDispose<List<FaqCategory>>((ref) {
  return ref.watch(faqRepositoryProvider).categories();
});

class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(_faqCategoriesProvider);
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: AsyncValueView<List<FaqCategory>>(
        value: categoriesAsync,
        onRetry: () => ref.invalidate(_faqCategoriesProvider),
        isEmpty: (data) => data.isEmpty,
        emptyBuilder: (context) => const EmptyState(
          icon: LucideIcons.circleHelp,
          title: 'No FAQ articles yet.',
        ),
        data: (categories) => ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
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
                    ? [
                        Padding(
                          padding: EdgeInsets.only(left: tokens.spaceBase, right: tokens.spaceBase, bottom: tokens.spaceBase),
                          child: const Text('No articles in this category yet.'),
                        ),
                      ]
                    : [
                        for (final article in category.articles)
                          ListTile(
                            title: Text(article.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(LucideIcons.chevronRight, size: UAIconSize.md),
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

class FaqArticleDetailScreen extends StatelessWidget {
  final FaqArticle article;
  final List<FaqArticle> siblings;

  const FaqArticleDetailScreen({super.key, required this.article, this.siblings = const []});

  @override
  Widget build(BuildContext context) {
    final related = siblings.where((a) => a.id != article.id).take(5).toList();
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: Text(article.category?.name ?? 'FAQ')),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        children: [
          Text(article.title, style: Theme.of(context).textTheme.headlineSmall),
          SizedBox(height: tokens.spaceBase),
          Text(article.content, style: Theme.of(context).textTheme.bodyMedium),
          if (related.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            Text('Related articles', style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: tokens.spaceSm),
            for (final other in related)
              Card(
                child: ListTile(
                  title: Text(other.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(LucideIcons.chevronRight, size: UAIconSize.md),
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
