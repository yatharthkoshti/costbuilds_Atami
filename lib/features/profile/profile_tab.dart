import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/theme/atami_theme.dart';
import '../../core/state/database_service.dart';
import '../../core/models/user_profile.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(userProfileProvider);
    final tripsAsync = ref.watch(allTripsProvider);

    return Scaffold(
      backgroundColor: AtamiTheme.background,
      body: Stack(
        children: [
          // Background Ahmedabad Map/Illustration
          Positioned(
            bottom: -50,
            right: -50,
            child: Opacity(
              opacity: 0.05,
              child: Icon(Icons.map, size: 400, color: AtamiTheme.primary),
            ),
          ),
          
          SafeArea(
            child: userProfileAsync.when(
              data: (profile) {
                final displayName = profile?.displayName ?? 'Explorer';
                final phoneNumber = profile?.phoneNumber;
                final email = profile?.googleEmail;
                
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: AtamiTheme.primarySurface,
                        child: Icon(Icons.person, size: 50, color: AtamiTheme.primary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        displayName,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: InkWell(
                        onTap: () {
                          if (profile == null) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot edit phone. Profile missing.')));
                            return;
                          }
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: AtamiTheme.cards,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            builder: (context) => _EditPhoneSheet(profile: profile),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AtamiTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AtamiTheme.primary.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                phoneNumber != null && phoneNumber.isNotEmpty 
                                    ? '📞 $phoneNumber' 
                                    : '📞 Not added',
                                style: TextStyle(color: AtamiTheme.primary, fontSize: 12),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.edit, size: 12, color: AtamiTheme.primary),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (email != null && email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          email,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AtamiTheme.accent),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          'Email not available',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AtamiTheme.accent),
                        ),
                      ),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    // Stats Section
                    tripsAsync.when(
                      data: (trips) {
                        int active = trips.where((t) => t.isActive).length;
                        int completed = trips.where((t) => t.isCompleted).length;
                        double totalBattery = trips.fold(0.0, (sum, t) => sum + (t.estimatedBatteryUsed ?? 0.0));
                        
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AtamiTheme.cards,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AtamiTheme.borders),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _StatBox(label: 'Total Trips\nCreated', value: '${trips.length}'),
                                  _StatBox(label: 'Active\nTrips', value: '$active'),
                                  _StatBox(label: 'Trips\nCompleted', value: '$completed'),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Divider(color: AtamiTheme.borders),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Estimated Total Battery Used by ATAMI', style: Theme.of(context).textTheme.bodyMedium),
                                  Text('${totalBattery.toStringAsFixed(1)}%', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AtamiTheme.primary)),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const SizedBox(),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    _buildSettingsTile(context, Icons.info_outline, 'App Version', () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You are on the latest pilot version.')));
                    }, subtitle: '1.0.0 (Pilot)'),
                    _buildSettingsTile(context, Icons.help_outline, 'About ATAMI', () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon.')));
                    }),
                    _buildSettingsTile(context, Icons.settings, 'Settings', () => context.push('/settings')),
                    _buildSettingsTile(context, Icons.security, 'Privacy', () => context.push('/privacy')),
                    _buildSettingsTile(context, Icons.data_usage, 'My Data', () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon.')));
                    }),
                    _buildSettingsTile(context, Icons.file_download_outlined, 'Export Data', () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon.')));
                    }),
                    _buildSettingsTile(context, Icons.delete_forever, 'Delete All Data', () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon.')));
                    }, isDestructive: true),
                    _buildSettingsTile(context, Icons.logout, 'Logout', () async {
                      await FirebaseAuth.instance.signOut();
                      try {
                        await GoogleSignIn().signOut();
                      } catch (_) {}
                      await ref.read(databaseServiceProvider).clearAllData();
                      if (context.mounted) context.go('/login');
                    }, isDestructive: true),
                    
                    const SizedBox(height: 48),
                    
                    // Pilot Badge
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: AtamiTheme.accent.withValues(alpha: 0.3)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.rocket_launch, size: 16, color: AtamiTheme.accent),
                            const SizedBox(width: 8),
                            Text(
                              'Pilot Version\nCurrently available for Ahmedabad.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AtamiTheme.accent, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Built with ❤️ in Ahmedabad',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(BuildContext context, IconData icon, String title, VoidCallback onTap, {bool isDestructive = false, String? subtitle}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : AtamiTheme.text),
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.redAccent : AtamiTheme.text),
      ),
      trailing: subtitle != null
          ? Text(subtitle, style: TextStyle(color: AtamiTheme.accent))
          : (isDestructive ? null : const Icon(Icons.chevron_right, color: Colors.grey)),
      onTap: onTap,
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  
  const _StatBox({required this.label, required this.value});
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AtamiTheme.accent),
        ),
      ],
    );
  }
}

class _EditPhoneSheet extends ConsumerStatefulWidget {
  final UserProfile profile;
  const _EditPhoneSheet({required this.profile});

  @override
  ConsumerState<_EditPhoneSheet> createState() => _EditPhoneSheetState();
}

class _EditPhoneSheetState extends ConsumerState<_EditPhoneSheet> {
  late TextEditingController _phoneController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    String currentPhone = widget.profile.phoneNumber ?? '';
    if (currentPhone.startsWith('+91')) {
      currentPhone = currentPhone.substring(3);
    }
    _phoneController = TextEditingController(text: currentPhone);
  }

  void _savePhone() async {
    final phone = _phoneController.text.trim();
    if (phone.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid 10-digit mobile number.')));
      return;
    }

    setState(() => _isLoading = true);
    
    widget.profile.phoneNumber = '+91$phone';
    widget.profile.updatedAt = DateTime.now();
    
    await ref.read(databaseServiceProvider).saveUserProfile(widget.profile);
    
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Edit Phone Number',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: InputDecoration(
              prefixText: '+91 ',
              hintText: '9999999999',
              filled: true,
              fillColor: AtamiTheme.primarySurface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              counterText: '',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isLoading ? null : _savePhone,
            child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
          ),
        ],
      ),
    );
  }
}
