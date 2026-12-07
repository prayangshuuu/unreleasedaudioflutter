import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/router/route_names.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';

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
    icon: LucideIcons.music,
    route: Routes.catalogGenres,
  ),
  _CatalogEntry(
    title: 'Languages',
    subtitle: 'Release language options',
    icon: LucideIcons.languages,
    route: Routes.catalogLanguages,
  ),
  _CatalogEntry(
    title: 'Territories',
    subtitle: 'Continents and countries',
    icon: LucideIcons.globe,
    route: Routes.catalogTerritories,
  ),
  _CatalogEntry(
    title: 'Stores',
    subtitle: 'Distribution stores & logos',
    icon: LucideIcons.store,
    route: Routes.catalogStores,
  ),
  _CatalogEntry(
    title: 'Credit categories',
    subtitle: 'Categories and credit roles',
    icon: LucideIcons.badgeCheck,
    route: Routes.catalogCreditCategories,
  ),
  _CatalogEntry(
    title: 'Currencies',
    subtitle: 'Live exchange rates (read-only)',
    icon: LucideIcons.dollarSign,
    route: Routes.catalogCurrencies,
  ),
  _CatalogEntry(
    title: 'Plans',
    subtitle: 'Subscription plans & limits',
    icon: LucideIcons.award,
    route: Routes.catalogPlans,
  ),
  _CatalogEntry(
    title: 'Services',
    subtitle: 'Landing-page add-on services',
    icon: LucideIcons.wrench,
    route: Routes.catalogServices,
  ),
];

/// Simple menu hub linking to each catalog/lookup-metadata admin area.
class CatalogHubScreen extends StatelessWidget {
  const CatalogHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Catalog metadata')),
      body: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
        itemCount: _entries.length,
        separatorBuilder: (context, index) => SizedBox(height: tokens.spaceSm),
        itemBuilder: (context, index) {
          final entry = _entries[index];
          return UACard(
            onTap: () => context.push(entry.route),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: EdgeInsets.all(tokens.spaceSm),
                decoration: BoxDecoration(
                  color: tokens.chipFill,
                  borderRadius: UARadius.smAll,
                ),
                child: Icon(entry.icon, color: tokens.chipText),
              ),
              title: Text(entry.title),
              subtitle: Text(entry.subtitle),
              trailing: const Icon(LucideIcons.chevronRight),
            ),
          );
        },
      ),
    );
  }
}
