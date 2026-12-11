import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/profile/data/profile_notifier.dart';
import '../../l10n/generated/app_localizations.dart';
import 'router.dart';

/// The persistent frame around the four main sections: an AppBar, a
/// Drawer with secondary destinations, and a bottom NavigationBar.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// Section titles, translated. Built in `build` because
  /// AppLocalizations needs a BuildContext.
  static List<String> _titles(AppLocalizations l10n) => [
    l10n.navEvents,
    l10n.navNotes,
    l10n.navLostFound,
    l10n.navProfile,
  ];

  void _goBranch(int index) {
    // Tapping the current tab again pops that branch to its first route.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles(AppLocalizations.of(context))[navigationShell.currentIndex],
        ),
      ),
      drawer: const AppDrawer(),
      body: navigationShell,
      // NavigationBar is the Material 3 successor of BottomNavigationBar.
      // The older widget still exists; the API is nearly identical
      // (items/currentIndex/onTap vs destinations/selectedIndex/
      // onDestinationSelected).
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _goBranch,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.event_outlined),
            selectedIcon: const Icon(Icons.event),
            label: AppLocalizations.of(context).navEvents,
          ),
          NavigationDestination(
            icon: const Icon(Icons.note_outlined),
            selectedIcon: const Icon(Icons.note),
            label: AppLocalizations.of(context).navNotes,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_outlined),
            selectedIcon: const Icon(Icons.search),
            label: AppLocalizations.of(context).navLostFound,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: AppLocalizations.of(context).navProfile,
          ),
        ],
      ),
    );
  }
}

/// Secondary destinations. A Drawer is a Scaffold slot; the ListView inside
/// scrolls if the list outgrows a small screen.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // One ref.watch and the drawer follows the profile everywhere.
    final name = ref.watch(profileProvider.select((p) => p.name));
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Campus Companion',
                    style: TextStyle(fontSize: 22),
                  ),
                  Text(name),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.how_to_reg),
            title: const Text('Check-in'),
            onTap: () {
              Navigator.pop(context); // close the drawer first
              context.push(Routes.checkIn);
            },
          ),
          ListTile(
            leading: const Icon(Icons.touch_app_outlined),
            title: const Text('Gesture playground'),
            onTap: () {
              Navigator.pop(context);
              context.push(Routes.playground);
            },
          ),
          ListTile(
            leading: const Icon(Icons.speed_outlined),
            title: const Text('Rebuild scope'),
            onTap: () {
              Navigator.pop(context);
              context.push(Routes.performance);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context);
              context.push(Routes.about);
            },
          ),
          const Divider(),
          const AboutListTile(
            icon: Icon(Icons.copyright),
            applicationName: 'Campus Companion',
            applicationVersion: '0.12.0',
            child: Text('Licences'),
          ),
        ],
      ),
    );
  }
}
