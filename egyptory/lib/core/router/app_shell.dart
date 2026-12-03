import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'routes.dart';

/// Traveler bottom navigation (every wireframe): Explore, Trips, [camera],
/// Passport, Profile. The gold centre button opens Snap and Listen full
/// screen. Each tab keeps its own navigation stack (StatefulShellRoute).
class TravelerShell extends StatelessWidget {
  const TravelerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  // nav index -> branch index (index 2 is the camera, not a branch)
  static const _navToBranch = {0: 0, 1: 1, 3: 2, 4: 3};

  int get _navIndex => shell.currentIndex >= 2 ? shell.currentIndex + 1 : shell.currentIndex;

  void _onTap(BuildContext context, int i) {
    if (i == 2) {
      context.push(AppRoutes.snap);
      return;
    }
    final branch = _navToBranch[i]!;
    // Tapping the active tab again pops it back to its root.
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => _onTap(context, i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.explore_outlined), selectedIcon: const Icon(Icons.explore), label: l10n.nav_explore),
          NavigationDestination(icon: const Icon(Icons.route_outlined), selectedIcon: const Icon(Icons.route), label: l10n.nav_trips),
          NavigationDestination(
            icon: Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(color: AppColors.sunGold, shape: BoxShape.circle),
              child: const Icon(Icons.photo_camera, color: AppColors.nileNavy),
            ),
            label: '',
            tooltip: l10n.nav_snap,
          ),
          NavigationDestination(icon: const Icon(Icons.badge_outlined), selectedIcon: const Icon(Icons.badge), label: l10n.nav_passport),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: l10n.nav_profile),
        ],
      ),
    );
  }
}

/// Bottom navigation for the restaurant owner area (Fig. 11).
class OwnerShell extends StatelessWidget {
  const OwnerShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.storefront_outlined), label: l10n.nav_listing),
          NavigationDestination(icon: const Icon(Icons.campaign_outlined), label: l10n.nav_featuring),
          NavigationDestination(icon: const Icon(Icons.star_outline), label: l10n.nav_reviews),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: l10n.nav_profile),
        ],
      ),
    );
  }
}
