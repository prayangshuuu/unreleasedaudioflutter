import 'package:go_router/go_router.dart';

import '../../core/router/route_names.dart';
import 'catalog_hub_screen.dart';
import 'credit_categories/credit_categories_screen.dart';
import 'credit_categories/credit_category_detail_screen.dart';
import 'currencies/currencies_screen.dart';
import 'genres/genre_detail_screen.dart';
import 'genres/genres_screen.dart';
import 'languages/languages_screen.dart';
import 'plans/plan_form_screen.dart';
import 'plans/plans_screen.dart';
import 'services/service_form_screen.dart';
import 'services/services_screen.dart';
import 'stores/store_form_screen.dart';
import 'stores/stores_screen.dart';
import 'territories/territories_screen.dart';
import 'territories/territory_detail_screen.dart';

/// Routes for the catalog / lookup-metadata admin area (Genres, Languages,
/// Territories, Stores, Credit Categories, Currencies, Plans, Services) plus
/// the hub screen that links to all of them. Spliced into the main router in
/// place of the batch-1 placeholder routes registered under
/// [Routes.catalogMetadata] and its siblings.
List<RouteBase> catalogRoutes = [
  GoRoute(path: Routes.catalogMetadata, builder: (context, state) => const CatalogHubScreen()),

  // Genres (+ sub-genres managed on the detail screen)
  GoRoute(path: Routes.catalogGenres, builder: (context, state) => const GenresScreen()),
  GoRoute(
    path: '${Routes.catalogGenres}/:id',
    builder: (context, state) => GenreDetailScreen(genreId: int.parse(state.pathParameters['id']!)),
  ),

  // Languages (flat CRUD via dialogs on the list screen)
  GoRoute(path: Routes.catalogLanguages, builder: (context, state) => const LanguagesScreen()),

  // Territories (continents + countries managed on the detail screen)
  GoRoute(path: Routes.catalogTerritories, builder: (context, state) => const TerritoriesScreen()),
  GoRoute(
    path: '${Routes.catalogTerritories}/:id',
    builder: (context, state) => TerritoryDetailScreen(territoryId: int.parse(state.pathParameters['id']!)),
  ),

  // Stores (logo upload via multipart)
  GoRoute(path: Routes.catalogStores, builder: (context, state) => const StoresScreen()),
  GoRoute(path: '${Routes.catalogStores}/new', builder: (context, state) => const StoreFormScreen()),
  GoRoute(
    path: '${Routes.catalogStores}/:id',
    builder: (context, state) => StoreFormScreen(storeId: state.pathParameters['id']),
  ),

  // Credit categories (+ credit roles managed on the detail screen)
  GoRoute(path: Routes.catalogCreditCategories, builder: (context, state) => const CreditCategoriesScreen()),
  GoRoute(
    path: '${Routes.catalogCreditCategories}/:id',
    builder: (context, state) =>
        CreditCategoryDetailScreen(creditCategoryId: int.parse(state.pathParameters['id']!)),
  ),

  // Currencies (read-only)
  GoRoute(path: Routes.catalogCurrencies, builder: (context, state) => const CurrenciesScreen()),

  // Plans
  GoRoute(path: Routes.catalogPlans, builder: (context, state) => const PlansScreen()),
  GoRoute(path: '${Routes.catalogPlans}/new', builder: (context, state) => const PlanFormScreen()),
  GoRoute(
    path: '${Routes.catalogPlans}/:id',
    builder: (context, state) => PlanFormScreen(planId: int.parse(state.pathParameters['id']!)),
  ),

  // Services (icon upload + separate toggle-status action)
  GoRoute(path: Routes.catalogServices, builder: (context, state) => const ServicesScreen()),
  GoRoute(path: '${Routes.catalogServices}/new', builder: (context, state) => const ServiceFormScreen()),
  GoRoute(
    path: '${Routes.catalogServices}/:id',
    builder: (context, state) => ServiceFormScreen(serviceId: int.parse(state.pathParameters['id']!)),
  ),
];
