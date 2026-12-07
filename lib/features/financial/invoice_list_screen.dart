import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'models/invoice.dart';
import 'repositories/invoice_repository.dart';

/// `Routes.invoices` — same data source for both roles (the endpoint
/// branches server-side); admins additionally see every user's invoices with
/// a status filter.
class InvoiceListScreen extends ConsumerStatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  ConsumerState<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends ConsumerState<InvoiceListScreen> {
  final _listKey = GlobalKey<PaginatedListViewState<Invoice>>();
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      body: Column(
        children: [
          if (isAdmin)
            Padding(
              padding: EdgeInsets.only(left: tokens.screenHorizontal, top: tokens.spaceMd, right: tokens.screenHorizontal),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: tokens.spaceSm,
                  children: [
                    for (final status in const [null, 'unpaid', 'paid', 'void'])
                      ChoiceChip(
                        label: Text(status == null ? 'All' : '${status[0].toUpperCase()}${status.substring(1)}'),
                        selected: _statusFilter == status,
                        onSelected: (_) {
                          setState(() => _statusFilter = status);
                          _listKey.currentState?.refresh();
                        },
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: PaginatedListView<Invoice>(
              key: _listKey,
              fetchPage: (page) => ref
                  .read(invoiceRepositoryProvider)
                  .list(isAdmin: isAdmin, page: page, status: _statusFilter),
              emptyIcon: LucideIcons.receiptText,
              emptyTitle: 'No invoices yet.',
              itemBuilder: (context, invoice) => Card(
                child: ListTile(
                  title: Text(invoice.invoiceNumber),
                  subtitle: Text([
                    if (isAdmin && invoice.user != null) invoice.user!.name,
                    AppFormatters.date(invoice.issuedAt),
                  ].join(' · ')),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(AppFormatters.currency(invoice.total), style: textTheme.titleSmall),
                      SizedBox(height: tokens.spaceXs),
                      StatusBadge(status: invoice.status),
                    ],
                  ),
                  onTap: () => context.push('/billing/invoices/${invoice.id}'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
