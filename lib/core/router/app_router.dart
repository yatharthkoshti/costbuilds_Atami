import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'atami_transition.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/map_picker/trip_wizard_screen.dart';
import '../../features/map_picker/places_search_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/profile/privacy_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash', // Fix: Make sure it opens splash first!
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 300),
          child: const LoginScreen(),
          transitionsBuilder: atamiTransitionBuilder,
        ),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 300),
          child: const DashboardScreen(),
          transitionsBuilder: atamiTransitionBuilder,
        ),
      ),
      GoRoute(
        path: '/trip_wizard',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 300),
          child: const TripWizardScreen(),
          transitionsBuilder: atamiTransitionBuilder,
        ),
      ),
      GoRoute(
        path: '/places_search',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 300),
          child: const PlacesSearchScreen(),
          transitionsBuilder: atamiTransitionBuilder,
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 300),
          child: const SettingsScreen(),
          transitionsBuilder: atamiTransitionBuilder,
        ),
      ),
      GoRoute(
        path: '/privacy',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 300),
          child: const PrivacyScreen(),
          transitionsBuilder: atamiTransitionBuilder,
        ),
      ),
    ],
  );
});
