import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_drawer.dart';

/// Scaffold wrapping the 4 bottom-nav tabs (StatefulShellRoute branches).
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  static const _titles = ['Home', 'Releases', 'Financial', 'Alerts'];
  static const _destinations = [
    NavigationDestination(
      icon: Icon(LucideIcons.layoutDashboard),
      selectedIcon: Icon(LucideIcons.layoutDashboard),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(LucideIcons.disc3),
      selectedIcon: Icon(LucideIcons.disc3),
      label: 'Releases',
    ),
    NavigationDestination(
      icon: Icon(LucideIcons.wallet),
      selectedIcon: Icon(LucideIcons.wallet),
      label: 'Financial',
    ),
    NavigationDestination(
      icon: Icon(LucideIcons.bell),
      selectedIcon: Icon(LucideIcons.bell),
      label: 'Alerts',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[navigationShell.currentIndex])),
      drawer: const AppDrawer(),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        destinations: _destinations,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
