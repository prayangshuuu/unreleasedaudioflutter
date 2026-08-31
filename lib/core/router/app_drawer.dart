import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user.dart';
import '../auth/auth_provider.dart';
import 'route_names.dart';

class _DrawerItem {
  final String label;
  final IconData icon;
  final String route;

  const _DrawerItem(this.label, this.icon, this.route);
}

class _DrawerSection {
  final String? title;
  final List<_DrawerItem> items;

  const _DrawerSection(this.items, {this.title});
}

/// Full app navigation — the bottom nav only surfaces the 4 most-used
/// destinations, everything else (catalog, financial admin, support,
/// platform admin) lives here.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const Drawer();

    final sections = _sectionsFor(user);

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(user: user),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final section in sections) ...[
                    if (section.title != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Text(
                          section.title!,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    for (final item in section.items)
                      ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.label),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(item.route);
                        },
                      ),
                    const Divider(height: 8),
                  ],
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Log out'),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authProvider.notifier).logout();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  List<_DrawerSection> _sectionsFor(AppUser user) {
    final common = _DrawerSection([
      const _DrawerItem('Artists', Icons.mic_external_on_outlined, Routes.artists),
      const _DrawerItem('Labels', Icons.album_outlined, Routes.labels),
      const _DrawerItem('Smart Links', Icons.link_rounded, Routes.smartLinks),
      const _DrawerItem('Support Tickets', Icons.support_agent_rounded, Routes.tickets),
      const _DrawerItem('Downloads', Icons.download_outlined, Routes.downloads),
      const _DrawerItem('FAQ / Help', Icons.help_outline_rounded, Routes.faqs),
      const _DrawerItem('Billing & Invoices', Icons.receipt_long_outlined, Routes.billing),
      const _DrawerItem('Webhooks', Icons.webhook_outlined, Routes.webhooks),
    ], title: 'Workspace');

    final profile = _DrawerSection([
      const _DrawerItem('Profile', Icons.person_outline_rounded, Routes.profile),
      const _DrawerItem('API Tokens', Icons.vpn_key_outlined, Routes.apiTokens),
    ], title: 'Account');

    if (!user.isAdmin) {
      return [common, profile];
    }

    final admin = _DrawerSection([
      const _DrawerItem('Users', Icons.group_outlined, Routes.adminUsers),
      const _DrawerItem('Royalties & Payouts', Icons.payments_outlined, Routes.adminRoyalties),
      const _DrawerItem('Payments', Icons.credit_card_outlined, Routes.adminPayments),
      const _DrawerItem('Subscriptions', Icons.card_membership_outlined, Routes.adminSubscriptions),
      const _DrawerItem('Coupons', Icons.local_offer_outlined, Routes.adminCoupons),
      const _DrawerItem('Catalog Metadata', Icons.category_outlined, Routes.catalogMetadata),
      const _DrawerItem('FAQ Management', Icons.quiz_outlined, Routes.adminFaqs),
      const _DrawerItem('Audit Logs', Icons.history_rounded, Routes.adminAuditLogs),
      const _DrawerItem('System Settings', Icons.settings_outlined, Routes.adminSettings),
    ], title: 'Admin');

    return [common, admin, profile];
  }
}

class _DrawerHeader extends StatelessWidget {
  final AppUser user;

  const _DrawerHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            isDark ? 'assets/images/logo_dark.png' : 'assets/images/logo_white.png',
            height: 32,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 26,
            backgroundColor: theme.colorScheme.primary,
            backgroundImage: user.profilePhotoUrl != null ? NetworkImage(user.profilePhotoUrl!) : null,
            child: user.profilePhotoUrl == null
                ? Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          const SizedBox(height: 10),
          Text(user.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          Text(user.email, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user.isAdmin ? 'Admin' : 'Creator',
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
