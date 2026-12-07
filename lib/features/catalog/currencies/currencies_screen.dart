import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/paginated.dart';
import 'currency_model.dart';
import 'currency_repository.dart';

/// Read-only list — no create/edit/delete exists for currencies (see
/// [CurrencyRepository]), so this screen is just a live-rate viewer.
class CurrenciesScreen extends ConsumerWidget {
  const CurrenciesScreen({super.key});

  Future<Paginated<CurrencyModel>> _fetchPage(WidgetRef ref, int page) async {
    final items = await ref.read(currencyRepositoryProvider).list();
    return Paginated<CurrencyModel>(items: items, currentPage: 1, lastPage: 1, total: items.length);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: const Text('Currencies')),
      body: PaginatedListView<CurrencyModel>(
        fetchPage: (page) => _fetchPage(ref, page),
        emptyIcon: LucideIcons.dollarSign,
        emptyTitle: 'No currencies available',
        itemBuilder: (context, currency) => UACard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: tokens.chipFill,
              foregroundColor: tokens.chipText,
              child: Text(currency.code.substring(0, currency.code.length.clamp(0, 3))),
            ),
            title: Text(currency.code),
            subtitle: Text('vs ${currency.baseCurrency}'),
            trailing: Text(
              currency.exchangeRate != null ? currency.exchangeRate!.toStringAsFixed(4) : '—',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ),
    );
  }
}
