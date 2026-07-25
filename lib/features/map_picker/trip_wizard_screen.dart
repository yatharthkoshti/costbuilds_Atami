import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:isar/isar.dart';
import '../../core/theme/atami_theme.dart';
import '../../core/theme/map_style.dart';
import '../../core/models/trip.dart';
import '../../core/state/database_service.dart';
import '../../core/services/location_service.dart';

class TripWizardScreen extends ConsumerStatefulWidget {
  const TripWizardScreen({super.key});

  @override
  ConsumerState<TripWizardScreen> createState() => _TripWizardScreenState();
}

class _TripWizardScreenState extends ConsumerState<TripWizardScreen> {
  int _currentStep = 0;
  
  // Form State
  String _startLocationName = "My Current Location";
  double? _startLat;
  double? _startLng;

  String _destinationName = "";
  double? _destLat;
  double? _destLng;
  
  String _travelMode = "Driving";
  int _wakeRadius = 1000;
  String _alarmMode = "Ring + Vibrate";
  
  bool _isRecurring = false;
  List<int> _repeatDays = [];
  TimeOfDay? _departureTime;

  GoogleMapController? _mapController;

  Future<void> _openLocationSearch(bool isStart) async {
    final result = await context.push('/places_search');
    if (result != null) {
      final details = result as dynamic;
      setState(() {
        if (isStart) {
          _startLocationName = details.name;
          _startLat = details.lat;
          _startLng = details.lng;
        } else {
          _destinationName = details.name;
          _destLat = details.lat;
          _destLng = details.lng;
        }
      });
      // Move camera if applicable
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLng(LatLng(details.lat, details.lng)),
        );
      }
    }
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_destinationName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a destination.')),
        );
        return;
      }
      if (_startLocationName == _destinationName) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Start and destination cannot be the same.')),
        );
        return;
      }
    }
    
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      _saveTrip();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      context.pop(); // Go back to Home
    }
  }

  Future<void> _saveTrip() async {
    final trip = Trip()
      ..uuid = const Uuid().v4()
      ..startLocationName = _startLocationName
      ..startLat = _startLat ?? 23.0225
      ..startLng = _startLng ?? 72.5714
      ..destinationName = _destinationName
      ..destinationLat = _destLat ?? 0.0
      ..destinationLng = _destLng ?? 0.0
      ..wakeRadius = _wakeRadius
      ..alarmMode = _alarmMode
      ..travelMode = _travelMode
      ..isRecurring = _isRecurring
      ..repeatDays = _repeatDays
      ..departureHour = _departureTime?.hour ?? 8
      ..departureMinute = _departureTime?.minute ?? 30
      ..isActive = true
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    final db = ref.read(databaseServiceProvider);
    await db.saveTrip(trip);

    // DEBUGGING: Verify Data Flow as requested
    final allTrips = await db.isar.trips.where().findAll();
    print('Trip Saved Successfully');
    print('ID: ${trip.id}'); // Note: trip.id is auto-incremented by Isar
    print('Source: ${trip.startLocationName}');
    print('Destination: ${trip.destinationName}');
    print('isRecurring: ${trip.isRecurring}');
    print('Total Trips: ${allTrips.length}');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip Saved Successfully!')),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
            GoogleMap(
            onMapCreated: (controller) async {
              _mapController = controller;
              _mapController?.setMapStyle(ATAMIMapStyle);
              
              // Auto-center on current location
              final locService = ref.read(locationServiceProvider);
              final position = await locService.getCurrentLocation();
              if (position != null && _mapController != null) {
                _startLat ??= position.latitude;
                _startLng ??= position.longitude;
                _mapController!.animateCamera(
                  CameraUpdate.newLatLng(LatLng(position.latitude, position.longitude)),
                );
              }
            },
            initialCameraPosition: const CameraPosition(
              target: LatLng(23.0225, 72.5714), // Ahmedabad Default
              zoom: 13.0,
            ),
            markers: {
              if (_startLat != null && _startLng != null)
                Marker(
                  markerId: const MarkerId('start'),
                  position: LatLng(_startLat!, _startLng!),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                ),
              if (_destLat != null && _destLng != null)
                Marker(
                  markerId: const MarkerId('dest'),
                  position: LatLng(_destLat!, _destLng!),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                ),
            },
            zoomControlsEnabled: false,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
          ),
          
          // Wizard Overlay
          SafeArea(
            child: Column(
              children: [
                _buildProgressBar(),
                const Spacer(),
                _buildWizardCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: List.generate(4, (index) {
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: index <= _currentStep ? AtamiTheme.primary : AtamiTheme.cards,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWizardCard() {
    return Container(
      decoration: BoxDecoration(
        color: AtamiTheme.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 30,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStepContent(),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _prevStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_currentStep == 0 ? 'Cancel' : 'Back'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(_currentStep == 3 ? 'Save Trip' : 'Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0: return _buildRouteStep();
      case 1: return _buildPreferencesStep();
      case 2: return _buildScheduleStep();
      case 3: return _buildSummaryStep();
      default: return const SizedBox.shrink();
    }
  }

  Widget _buildRouteStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Route', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _LocationSelector(
          label: 'Start',
          value: _startLocationName,
          onTap: () => _openLocationSearch(true),
        ),
        const SizedBox(height: 16),
        _LocationSelector(
          label: 'Destination',
          value: _destinationName.isEmpty ? 'Select Destination' : _destinationName,
          onTap: () => _openLocationSearch(false),
        ),
      ],
    );
  }

  Widget _buildPreferencesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Preferences', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Text('Wake Radius', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _ChoiceChip(label: 'Very Near (500m)', selected: _wakeRadius == 500, onSelected: () => setState(() => _wakeRadius = 500)),
            _ChoiceChip(label: 'Near (1km)', selected: _wakeRadius == 1000, onSelected: () => setState(() => _wakeRadius = 1000)),
            _ChoiceChip(label: 'Early (2km)', selected: _wakeRadius == 2000, onSelected: () => setState(() => _wakeRadius = 2000)),
          ],
        ),
        const SizedBox(height: 24),
        Text('Alarm Type', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _ChoiceChip(label: 'Vibrate Only', selected: _alarmMode == 'Vibrate Only', onSelected: () => setState(() => _alarmMode = 'Vibrate Only')),
            _ChoiceChip(label: 'Ring + Vibrate', selected: _alarmMode == 'Ring + Vibrate', onSelected: () => setState(() => _alarmMode = 'Ring + Vibrate')),
          ],
        ),
      ],
    );
  }

  Widget _buildScheduleStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schedule', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Text('Will you travel this route regularly?', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _ChoiceChip(label: 'Only Once', selected: !_isRecurring, onSelected: () => setState(() => _isRecurring = false))),
            const SizedBox(width: 8),
            Expanded(child: _ChoiceChip(label: 'Repeat', selected: _isRecurring, onSelected: () => setState(() => _isRecurring = true))),
          ],
        ),
        if (_isRecurring) ...[
          const SizedBox(height: 24),
          Text('Repeat Days', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [1, 2, 3, 4, 5, 6, 7].map((day) {
              final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
              final isSelected = _repeatDays.contains(day);
              return FilterChip(
                label: Text(days[day - 1]),
                selected: isSelected,
                selectedColor: AtamiTheme.primary.withOpacity(0.2),
                checkmarkColor: AtamiTheme.primary,
                onSelected: (selected) {
                  setState(() {
                    if (selected) _repeatDays.add(day);
                    else _repeatDays.remove(day);
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Departure Time'),
            trailing: TextButton(
              onPressed: () async {
                final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                if (time != null) setState(() => _departureTime = time);
              },
              child: Text(_departureTime?.format(context) ?? 'Select Time'),
            ),
          )
        ]
      ],
    );
  }

  Widget _buildSummaryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Summary', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _SummaryRow(label: 'Route', value: '$_startLocationName ➔ $_destinationName'),
        _SummaryRow(label: 'Wake At', value: '${_wakeRadius}m ($_alarmMode)'),
        if (_isRecurring)
           _SummaryRow(label: 'Repeats', value: '${_repeatDays.length} days at ${_departureTime?.format(context) ?? "Anytime"}'),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'Set it once. Travel forever.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AtamiTheme.accent,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationSelector extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _LocationSelector({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: AtamiTheme.cards),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(label == 'Start' ? Icons.my_location : Icons.place, color: AtamiTheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(value, style: Theme.of(context).textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _ChoiceChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AtamiTheme.primary.withOpacity(0.2),
      backgroundColor: AtamiTheme.cards,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
