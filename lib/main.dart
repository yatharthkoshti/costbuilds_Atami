import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/atami_theme.dart';
import 'core/router/app_router.dart';
import 'core/state/database_service.dart';
import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase (Assuming google-services.json is correctly placed)
  await Firebase.initializeApp();

  // Initialize Isar Database
  final databaseService = DatabaseService();
  await databaseService.init();

  // Initialize Notifications
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    ProviderScope(
      overrides: [
        databaseServiceProvider.overrideWithValue(databaseService),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const ATAMIApp(),
    ),
  );
}

class ATAMIApp extends ConsumerWidget {
  const ATAMIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    return MaterialApp.router(
      title: 'ATAMI',
      theme: AtamiTheme.darkTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
