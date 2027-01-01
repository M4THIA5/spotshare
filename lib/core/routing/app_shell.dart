import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/breakpoints.dart';

/// Cadre commun aux onglets : `NavigationBar` en bas sur téléphone,
/// `NavigationRail` à gauche à partir de la taille `medium`.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  /// Fourni par `go_router` : affiche l'onglet courant et permet d'en changer.
  final StatefulNavigationShell navigationShell;

  /// Toucher l'onglet déjà actif ramène à sa première page.
  void _selectTab(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    if (context.windowSizeClass == WindowSizeClass.compact) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: _BottomBar(
          selectedIndex: navigationShell.currentIndex,
          onSelected: _selectTab,
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        // Haut et bas : gérés par le rail et par chaque page.
        top: false,
        bottom: false,
        child: Row(
          children: [
            _SideRail(
              selectedIndex: navigationShell.currentIndex,
              onSelected: _selectTab,
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );
  }
}

typedef _Tab = ({IconData icon, IconData selectedIcon, String label});

/// Onglets, dans l'ordre des branches du `StatefulShellRoute`.
List<_Tab> _tabs(AppLocalizations l10n) => [
  (
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: l10n.tabFeed,
  ),
  (icon: Icons.map_outlined, selectedIcon: Icons.map, label: l10n.tabMap),
  (
    icon: Icons.bookmarks_outlined,
    selectedIcon: Icons.bookmarks,
    label: l10n.tabDashboard,
  ),
];

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      destinations: [
        for (final tab in _tabs(context.l10n))
          NavigationDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: tab.label,
          ),
      ],
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      labelType: NavigationRailLabelType.all,
      destinations: [
        for (final tab in _tabs(context.l10n))
          NavigationRailDestination(
            icon: Icon(tab.icon),
            selectedIcon: Icon(tab.selectedIcon),
            label: Text(tab.label),
          ),
      ],
    );
  }
}
