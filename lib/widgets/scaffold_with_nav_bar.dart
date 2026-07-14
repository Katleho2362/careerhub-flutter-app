import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Renders the persistent NavigationBar around whichever branch is active.
/// The selected index comes from navigationShell.currentIndex — driven by
/// router state, never local widget state — so the bar can never show a
/// tab as selected that the router doesn't agree with.
class ScaffoldWithNavBar extends StatelessWidget {
  //Highlight whichever tab I'm actually standing in" — this comes from the router, not from a variable you're keeping track of yourself
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({super.key, required this.navigationShell});
  // When a tab is tapped, switch to it. But if it's the tab I'm already on,
  // reset that tab back to its starting screen
  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the tab that's already active resets that branch's own
      // stack back to its root instead of doing nothing.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.work_outline_rounded),
            selectedIcon: Icon(Icons.work_rounded),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
