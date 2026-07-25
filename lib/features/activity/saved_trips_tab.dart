import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/atami_theme.dart';
import '../../core/state/database_service.dart';
import '../../core/models/trip.dart';
import '../../core/services/tracking_service.dart';

class SavedTripsTab extends ConsumerWidget {
  const SavedTripsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTripsAsync = ref.watch(allTripsProvider);

    return Scaffold(
      backgroundColor: AtamiTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Saved Trips'),
      ),
      body: allTripsAsync.when(
        data: (trips) {
          if (trips.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border, size: 64, color: AtamiTheme.accent.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text('No Saved Trips', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Set it once. Travel forever.', style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      final db = ref.read(databaseServiceProvider);
                      final profile = await db.getUserProfile();
                      if (profile != null && (profile.phoneNumber == null || profile.phoneNumber!.trim().isEmpty)) {
                        if (context.mounted) {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: AtamiTheme.cards,
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                            builder: (context) => _PhoneCollectionSheet(profile: profile),
                          );
                        }
                      } else {
                        if (context.mounted) context.push('/trip_wizard');
                      }
                    },
                    child: const Text('Set Your First Trip'),
                  ),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];
              return _TripCard(trip: trip);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading trips: $e')),
      ),
    );
  }
}

class _TripCard extends ConsumerWidget {
  final Trip trip;
  
  const _TripCard({required this.trip});

  String _formatDays(List<int> days) {
    if (days.isEmpty) return 'Once';
    if (days.length == 7) return 'Everyday';
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days.map((d) => dayNames[d - 1]).join(', ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(databaseServiceProvider);
    
    return Card(
      color: AtamiTheme.cards,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: trip.isActive ? AtamiTheme.primary : AtamiTheme.borders,
          width: trip.isActive ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    trip.destinationName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trip.isActive ? AtamiTheme.primary.withValues(alpha: 0.1) : AtamiTheme.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: trip.isActive ? AtamiTheme.primary : AtamiTheme.borders),
                  ),
                  child: Text(
                    trip.isActive ? 'ACTIVE' : (trip.isCompleted ? 'COMPLETED' : 'SAVED'),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: trip.isActive ? AtamiTheme.primary : AtamiTheme.accent,
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),
            _IconText(icon: Icons.my_location, text: 'From: ${trip.startLocationName}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _IconText(icon: Icons.directions_transit, text: 'Mode: ${trip.travelMode}')),
                Expanded(child: _IconText(icon: Icons.schedule, text: 'Departs: ${TimeOfDay(hour: trip.departureHour, minute: trip.departureMinute).format(context)}')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _IconText(icon: Icons.event_repeat, text: 'Repeats: ${_formatDays(trip.repeatDays)}')),
                Expanded(child: _IconText(icon: Icons.notifications_active, text: 'Radius: ${trip.wakeRadius}m')),
              ],
            ),
            if (trip.estimatedBatteryUsed != null) ...[
              const SizedBox(height: 8),
              _IconText(icon: Icons.battery_charging_full, text: 'Estimated Battery Used: ${trip.estimatedBatteryUsed!.toStringAsFixed(1)}%'),
            ],
            const SizedBox(height: 16),
            const Divider(color: AtamiTheme.primarySurface),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: trip.isActive ? Icons.stop_circle : Icons.play_circle_fill,
                  label: trip.isActive ? 'Stop' : 'Activate',
                  color: trip.isActive ? Colors.redAccent : AtamiTheme.primary,
                  onTap: () async {
                    if (trip.isActive) {
                      await ref.read(trackingServiceProvider).stopTracking();
                      db.toggleTripActive(trip.id, false);
                    } else {
                      await ref.read(trackingServiceProvider).startTracking(trip);
                      db.toggleTripActive(trip.id, true);
                    }
                  },
                ),
                _ActionButton(
                  icon: Icons.edit,
                  label: 'Edit',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit feature coming soon.')));
                  },
                ),
                _ActionButton(
                  icon: Icons.copy,
                  label: 'Duplicate',
                  onTap: () async {
                    final newTrip = Trip()
                      ..startLocationName = trip.startLocationName
                      ..startLat = trip.startLat
                      ..startLng = trip.startLng
                      ..destinationName = trip.destinationName
                      ..destinationLat = trip.destinationLat
                      ..destinationLng = trip.destinationLng
                      ..travelMode = trip.travelMode
                      ..departureHour = trip.departureHour
                      ..departureMinute = trip.departureMinute
                      ..wakeRadius = trip.wakeRadius
                      ..repeatDays = List.from(trip.repeatDays)
                      ..isActive = false
                      ..isCompleted = false;
                    await db.saveTrip(newTrip);
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip duplicated.')));
                  },
                ),
                _ActionButton(
                  icon: Icons.swap_vert,
                  label: 'Reverse',
                  onTap: () async {
                    final newTrip = Trip()
                      ..startLocationName = trip.destinationName
                      ..startLat = trip.destinationLat
                      ..startLng = trip.destinationLng
                      ..destinationName = trip.startLocationName
                      ..destinationLat = trip.startLat
                      ..destinationLng = trip.startLng
                      ..travelMode = trip.travelMode
                      ..departureHour = trip.departureHour
                      ..departureMinute = trip.departureMinute
                      ..wakeRadius = trip.wakeRadius
                      ..repeatDays = List.from(trip.repeatDays)
                      ..isActive = false
                      ..isCompleted = false;
                    await db.saveTrip(newTrip);
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip reversed and saved.')));
                  },
                ),
                _ActionButton(
                  icon: Icons.delete_outline,
                  label: 'Delete',
                  color: Colors.redAccent,
                  onTap: () => db.deleteTrip(trip.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  final IconData icon;
  final String text;
  
  const _IconText({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AtamiTheme.accent),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AtamiTheme.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color ?? AtamiTheme.text),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color ?? AtamiTheme.text, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _PhoneCollectionSheet extends ConsumerStatefulWidget {
  final dynamic profile;
  const _PhoneCollectionSheet({required this.profile});

  @override
  ConsumerState<_PhoneCollectionSheet> createState() => _PhoneCollectionSheetState();
}

class _PhoneCollectionSheetState extends ConsumerState<_PhoneCollectionSheet> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;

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
      context.push('/trip_wizard');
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
          Text('Just one more thing.', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('We need your phone number to securely associate trips with your account.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AtamiTheme.accent), textAlign: TextAlign.center),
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
            child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
