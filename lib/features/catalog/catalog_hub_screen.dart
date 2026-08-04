import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';

class _CatalogEntry {
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;

  const _CatalogEntry({required this.title, required this.subtitle, required this.icon, required this.route});
}

const _entries = [
  _CatalogEntry(
    title: 'Genres',
    subtitle: 'Genres and their sub-genres',
    icon: Icons.library_music_outlined,
    route: Routes.catalogGenres,
  ),
  _CatalogEntry(
    title: 'Languages',
    subtitle: 'Release language options',
    icon: Icons.language_outlined,
    route: Routes.catalogLanguages,
  ),
  _CatalogEntry(
    title: 'Territories',
    subtitle: 'Continents and countries',
    icon: Icons.public_outlined,
    route: Routes.catalogTerritories,
  ),
  _CatalogEntry(
    title: 'Stores',
    subtitle: 'Distribution stores & logos',
    icon: Icons.storefront_outlined,
    route: Routes.catalogStores,
  ),
  _CatalogEntry(
    title: 'Credit Categories',
    subtitle: 'Categories and credit roles',
    icon: Icons.badge_outlined,
    route: Routes.catalogCreditCategories,
  ),
  _CatalogEntry(
    title: 'Currencies',
    subtitle: 'Live exchange rates (read-only)',
    icon: Icons.attach_money_outlined,
    route: Routes.catalogCurrencies,
  ),
  _CatalogEntry(
    title: 'Plans',
    subtitle: 'Subscription plans & limits',
    icon: Icons.workspace_premium_outlined,
    route: Routes.catalogPlans,
  ),
  _CatalogEntry(
    title: 'Services',
    subtitle: 'Landing-page add-on services',
    icon: Icons.miscellaneous_services_outlined,
    route: Routes.catalogServices,
  ),
];

/// Simple menu hub linking to each catalog/lookup-metadata admin area.
class CatalogHubScreen extends StatelessWidget {
  const CatalogHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Catalog Metadata')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _entries.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final entry = _entries[index];
          return Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: theme.colorScheme.primary),
              ),
              title: Text(entry.title),
              subtitle: Text(entry.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(entry.route),
            ),
          );
        },
      ),
    );
  }
}
