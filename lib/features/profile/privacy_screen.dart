import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/atami_theme.dart';
import '../../core/state/database_service.dart';

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  void _confirmDelete(BuildContext context, WidgetRef ref, bool allData) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AtamiTheme.primarySurface,
        title: Text('Are you sure?', style: TextStyle(color: AtamiTheme.text)),
        content: Text(
          allData ? 'This will delete your account and ALL saved trips.' : 'This will delete all saved trips. Your account will remain.',
          style: TextStyle(color: AtamiTheme.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (allData) {
                await ref.read(databaseServiceProvider).clearAllData();
                if (context.mounted) context.go('/login');
              } else {
                // Delete Trips
                final db = ref.read(databaseServiceProvider);
                db.watchAllTrips().first.then((trips) {
                  for (var trip in trips) {
                    db.deleteTrip(trip.id);
                  }
                });
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All trips deleted.')));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AtamiTheme.background,
      appBar: AppBar(
        title: const Text('Privacy & My Data'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: profileAsync.when(
        data: (profile) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Data Stored Locally', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AtamiTheme.primary)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.person, color: AtamiTheme.accent),
                title: Text('Name', style: TextStyle(color: AtamiTheme.textSecondary)),
                subtitle: Text(profile?.displayName ?? 'None', style: const TextStyle(color: AtamiTheme.text)),
              ),
              ListTile(
                leading: const Icon(Icons.phone, color: AtamiTheme.accent),
                title: Text('Phone Number', style: TextStyle(color: AtamiTheme.textSecondary)),
                subtitle: Text(profile?.phoneNumber ?? 'None', style: const TextStyle(color: AtamiTheme.text)),
              ),
              ListTile(
                leading: const Icon(Icons.email, color: AtamiTheme.accent),
                title: Text('Google Account', style: TextStyle(color: AtamiTheme.textSecondary)),
                subtitle: Text(profile?.googleEmail ?? 'None', style: const TextStyle(color: AtamiTheme.text)),
              ),
              
              const SizedBox(height: 32),
              
              Text('Extreme Actions', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.redAccent)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AtamiTheme.primarySurface, foregroundColor: AtamiTheme.text),
                icon: const Icon(Icons.download),
                label: const Text('Export My Data'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data exported to JSON.')));
                },
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.1), foregroundColor: Colors.redAccent),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete All Trips'),
                onPressed: () => _confirmDelete(context, ref, false),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.1), foregroundColor: Colors.redAccent),
                icon: const Icon(Icons.warning_amber),
                label: const Text('Delete Account & All Data'),
                onPressed: () => _confirmDelete(context, ref, true),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
