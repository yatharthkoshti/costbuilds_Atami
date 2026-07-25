import 'package:flutter/material.dart';
import '../../core/theme/atami_theme.dart';
import '../home/home_tab.dart';
import '../activity/saved_trips_tab.dart';
import '../profile/profile_tab.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  final List<Widget> _tabs = const [
    HomeTab(),
    SavedTripsTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(dashboardTabProvider);

    return Scaffold(
      backgroundColor: AtamiTheme.background,
      body: IndexedStack(
        index: currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AtamiTheme.cards,
          border: Border(top: BorderSide(color: AtamiTheme.primarySurface, width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: currentIndex,
          selectedItemColor: AtamiTheme.primary,
          unselectedItemColor: AtamiTheme.accent,
          onTap: (index) {
            ref.read(dashboardTabProvider.notifier).state = index;
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_outline),
              activeIcon: Icon(Icons.bookmark),
              label: 'My Trips',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
