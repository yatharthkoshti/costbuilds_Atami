import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/atami_theme.dart';
import '../../core/theme/map_style.dart';
import '../../core/state/database_service.dart';
import '../../core/services/tracking_service.dart';
import '../../core/models/user_profile.dart';

class HomeTab extends ConsumerStatefulWidget {
  const HomeTab({super.key});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  GoogleMapController? _mapController;
  final LatLng _initialPosition = const LatLng(23.0225, 72.5714);
  final Set<Marker> _markers = {};
  
  Map<int, Polyline> _cachedPolylines = {};
  Map<int, List<Marker>> _cachedTripMarkers = {};
  
  @override
  void initState() {
    super.initState();
  }
  
  void _handleSetTrip() async {
    final db = ref.read(databaseServiceProvider);
    var profile = await db.getUserProfile();
    
    if (profile == null) {
      // Fallback attempt to auto-create if somehow missing
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        profile = UserProfile()
          ..uid = currentUser.uid
          ..googleEmail = currentUser.email ?? ''
          ..displayName = currentUser.displayName ?? 'Explorer'
          ..phoneNumber = currentUser.phoneNumber
          ..createdAt = DateTime.now()
          ..updatedAt = DateTime.now()
          ..hasCompletedOnboarding = true;
        await db.saveUserProfile(profile);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: No active session found.')));
        }
        return;
      }
    }
    
    if (profile.phoneNumber == null || profile.phoneNumber!.trim().isEmpty) {
      if (mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AtamiTheme.cards,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (context) => _PhoneCollectionSheet(profile: profile!),
        );
      }
    } else {
      if (mounted) context.push('/trip_wizard');
    }
  }

  Future<void> _fetchPolylinesForTrips(List<dynamic> trips) async {
    const String apiKey = 'AIzaSyBgTjQQHlRJSktKziOQetiB2x9L7xyfzRU';
    final polylinePoints = PolylinePoints(apiKey: apiKey);

    bool needsUpdate = false;

    for (var trip in trips) {
      if (!trip.isActive) continue;
      
      if (_cachedPolylines.containsKey(trip.id)) continue;

      final start = LatLng(trip.startLat, trip.startLng);
      final end = LatLng(trip.destinationLat, trip.destinationLng);
      
      _cachedTripMarkers[trip.id] = [
        Marker(
          markerId: MarkerId('start_${trip.id}'),
          position: start,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Start'),
        ),
        Marker(
          markerId: MarkerId('dest_${trip.id}'),
          position: end,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: trip.destinationName),
        ),
      ];

      try {
        PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
          request: PolylineRequest(
            origin: PointLatLng(start.latitude, start.longitude),
            destination: PointLatLng(end.latitude, end.longitude),
            mode: TravelMode.driving,
          ),
        );

        if (result.points.isNotEmpty) {
          _cachedPolylines[trip.id] = Polyline(
            polylineId: PolylineId('route_${trip.id}'),
            points: result.points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
            color: AtamiTheme.primary,
            width: 4,
          );
          needsUpdate = true;
        }
      } catch (e) {
        _cachedPolylines[trip.id] = Polyline(
          polylineId: PolylineId('route_straight_${trip.id}'),
          points: [start, end],
          color: AtamiTheme.primary,
          width: 4,
        );
        needsUpdate = true;
      }
    }
    
    if (needsUpdate && mounted) {
      setState(() {});
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapController?.setMapStyle(ATAMIMapStyle);
  }

  @override
  Widget build(BuildContext context) {
    final allTripsAsync = ref.watch(allTripsProvider);
    
    Set<Marker> currentMarkers = Set.from(_markers);
    Set<Polyline> currentPolylines = Set.from(_cachedPolylines.values);

    return Scaffold(
      body: allTripsAsync.when(
        data: (trips) {
          _fetchPolylinesForTrips(trips);
          
          int activeCount = 0;
          int completedCount = 0;
          
          for (var trip in trips) {
            if (trip.isActive) activeCount++;
            if (trip.isCompleted) completedCount++;
            
            if (trip.isActive && _cachedTripMarkers.containsKey(trip.id)) {
              currentMarkers.addAll(_cachedTripMarkers[trip.id]!);
            }
          }
          
          return Stack(
            children: [
              GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(
                  target: _initialPosition,
                  zoom: 12.0,
                ),
                markers: currentMarkers,
                polylines: currentPolylines,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                compassEnabled: false,
                mapToolbarEnabled: false,
              ),
              
              // Summary Card (Top)
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AtamiTheme.cards.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AtamiTheme.borders),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatColumn(label: 'Total', value: '${trips.length}'),
                      Container(height: 30, width: 1, color: AtamiTheme.borders),
                      _StatColumn(label: 'Active', value: '$activeCount', highlight: activeCount > 0),
                      Container(height: 30, width: 1, color: AtamiTheme.borders),
                      _StatColumn(label: 'Completed', value: '$completedCount'),
                    ],
                  ),
                ),
              ),
              
              // Dynamic Action Buttons (Bottom)
              Positioned(
                bottom: 24,
                left: 20,
                right: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (activeCount > 0)
                      Consumer(
                        builder: (context, ref, child) {
                          final stats = ref.watch(activeTripStatsProvider);
                          if (stats == null) return const SizedBox.shrink();
                          
                          String distanceStr = stats.distanceInMeters > 1000 
                              ? '${(stats.distanceInMeters / 1000).toStringAsFixed(1)} km' 
                              : '${stats.distanceInMeters.toStringAsFixed(0)} m';
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: AtamiTheme.cards.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AtamiTheme.primary),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StatColumn(label: 'Remaining', value: distanceStr, highlight: true),
                                Container(height: 30, width: 1, color: AtamiTheme.borders),
                                _StatColumn(label: 'ETA', value: stats.eta, highlight: true),
                              ],
                            ),
                          );
                        },
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _handleSetTrip,
                            child: Text(trips.isEmpty ? 'Set a Trip' : 'Set Trip'),
                          ),
                        ),
                        if (trips.isNotEmpty) ...[
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _viewTrips(),
                              child: const Text('View Trips'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
  
  void _viewTrips() {
    // We can't directly change BottomNavigationBar index from a child without a controller.
    // Assuming the user navigates back to Dashboard and switches tab, or we use a GoRouter path.
    // If '/home' is the map, we need to push a path or just use an event.
    // Wait, DashboardScreen uses IndexedStack. We should probably just use Riverpod to control the tab index!
    // Since we don't have a tab controller provider right now, we can just push to /activity or handle it.
    // I will define a Global TabController Provider later if needed. For now I'll just push to '/trips' but it might break bottom nav.
    // Let's implement a simple tabProvider to control Dashboard index.
    ref.read(dashboardTabProvider.notifier).state = 1; // 1 = Saved Trips
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StatColumn({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: highlight ? AtamiTheme.text : AtamiTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: highlight ? AtamiTheme.text : AtamiTheme.accent,
          ),
        ),
      ],
    );
  }
}

final dashboardTabProvider = StateProvider<int>((ref) => 0);

class _PhoneCollectionSheet extends ConsumerStatefulWidget {
  final UserProfile profile;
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
          Text(
            'Just one more thing.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'We need your phone number to securely associate trips with your account.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AtamiTheme.accent),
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
            child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
