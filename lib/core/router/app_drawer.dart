import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/user.dart';
import '../auth/auth_provider.dart';
import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import '../widgets/widgets.dart';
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

/// Full app navigation drawer.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const Drawer();

    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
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
                        padding: EdgeInsets.fromLTRB(
                          tokens.spaceBase,
                          tokens.spaceBase,
                          tokens.spaceBase,
                          tokens.spaceXs,
                        ),
                        child: Text(
                          section.title!.toUpperCase(),
                          style: textTheme.labelSmall?.copyWith(color: tokens.mutedInk),
                        ),
                      ),
                    for (final item in section.items)
                      ListTile(
                        leading: Icon(item.icon, size: UAIconSize.md),
                        title: Text(item.label),
                        onTap: () {
                          Navigator.pop(context);
                          context.push(item.route);
                        },
                      ),
                    Divider(height: tokens.spaceSm),
                  ],
                ],
              ),
            ),
            ListTile(
              leading: const Icon(LucideIcons.logOut, size: UAIconSize.md),
              title: const Text('Log out'),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authProvider.notifier).logout();
              },
            ),
            SizedBox(height: tokens.spaceSm),
          ],
        ),
      ),
    );
  }

  List<_DrawerSection> _sectionsFor(AppUser user) {
    final common = _DrawerSection([
      const _DrawerItem('Artists', LucideIcons.mic, Routes.artists),
      const _DrawerItem('Labels', LucideIcons.disc3, Routes.labels),
      const _DrawerItem('Smart links', LucideIcons.link, Routes.smartLinks),
      const _DrawerItem('Support tickets', LucideIcons.lifeBuoy, Routes.tickets),
      const _DrawerItem('Downloads', LucideIcons.download, Routes.downloads),
      const _DrawerItem('FAQ & help', LucideIcons.circleHelp, Routes.faqs),
      const _DrawerItem('Billing & invoices', LucideIcons.receiptText, Routes.billing),
      const _DrawerItem('Webhooks', LucideIcons.webhook, Routes.webhooks),
    ], title: 'Workspace');

    final profile = _DrawerSection([
      const _DrawerItem('Profile', LucideIcons.user, Routes.profile),
      const _DrawerItem('API tokens', LucideIcons.keyRound, Routes.apiTokens),
    ], title: 'Account');

    if (!user.isAdmin) {
      return [common, profile];
    }

    final admin = _DrawerSection([
      const _DrawerItem('Users', LucideIcons.users, Routes.adminUsers),
      const _DrawerItem('Royalties & payouts', LucideIcons.banknote, Routes.adminRoyalties),
      const _DrawerItem('Payments', LucideIcons.creditCard, Routes.adminPayments),
      const _DrawerItem('Subscriptions', LucideIcons.repeat, Routes.adminSubscriptions),
      const _DrawerItem('Coupons', LucideIcons.tag, Routes.adminCoupons),
      const _DrawerItem('Catalog metadata', LucideIcons.layers, Routes.catalogMetadata),
      const _DrawerItem('FAQ management', LucideIcons.bookOpen, Routes.adminFaqs),
      const _DrawerItem('Audit logs', LucideIcons.history, Routes.adminAuditLogs),
      const _DrawerItem('System settings', LucideIcons.settings, Routes.adminSettings),
    ], title: 'Admin');

    return [common, admin, profile];
  }
}

class _DrawerHeader extends StatelessWidget {
  final AppUser user;

  const _DrawerHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceLg,
        tokens.spaceLg,
        tokens.spaceBase,
      ),
      decoration: BoxDecoration(
        color: isDark ? tokens.floral.withValues(alpha: 0.06) : tokens.coral20,
        border: Border(bottom: BorderSide(color: tokens.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const UALogo(
            variant: UALogoVariant.horizontal,
            width: 168,
            includeClearSpace: false,
          ),
          SizedBox(height: tokens.spaceBase),
          if (user.profilePhotoUrl != null)
            UAPhoto(
              networkUrl: user.profilePhotoUrl,
              semanticLabel: '${user.name} photo',
              width: 52,
              height: 52,
              radius: UARadius.pill,
              grain: false,
              fallbackIcon: LucideIcons.user,
            )
          else
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.coral,
                shape: BoxShape.circle,
              ),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: textTheme.headlineSmall?.copyWith(color: tokens.jet),
              ),
            ),
          SizedBox(height: tokens.spaceMd),
          Text(user.name, style: textTheme.titleMedium),
          Text(
            user.email,
            style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
          ),
          SizedBox(height: tokens.spaceSm),
          UATag(
            text: user.isAdmin ? 'Admin' : 'Creator',
            variant: UATagVariant.coral,
          ),
        ],
      ),
    );
  }
}
