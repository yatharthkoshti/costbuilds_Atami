import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/trip.dart';
import '../state/database_service.dart';
import 'notification_service.dart';

class TripStats {
  final double distanceInMeters;
  final String eta;
  TripStats(this.distanceInMeters, this.eta);
}

final activeTripStatsProvider = StateProvider<TripStats?>((ref) => null);

final trackingServiceProvider = Provider<TrackingService>((ref) {
  return TrackingService(ref);
});

class TrackingService {
  final ProviderRef ref;
  StreamSubscription<Position>? _positionSubscription;
  final Battery _battery = Battery();
  
  Trip? _activeTrip;
  
  TrackingService(this.ref);

  Future<void> startTracking(Trip trip) async {
    _activeTrip = trip;
    
    // 1. Record Start Battery
    final startBattery = await _battery.batteryLevel;
    trip.startBatteryLevel = startBattery.toDouble();
    await ref.read(databaseServiceProvider).saveTrip(trip);
    
    // 2. Setup Foreground Notification
    await _updateNotification(trip, 0.0, 'Calculating...');

    // 3. Start Location Stream
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 50,
    );
    
    _positionSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen((Position position) {
      _processLocationUpdate(position, trip);
    });
  }

  Future<void> stopTracking() async {
    if (_activeTrip == null) return;
    
    _positionSubscription?.cancel();
    _positionSubscription = null;
    
    // Calculate final battery
    final endBattery = await _battery.batteryLevel;
    _activeTrip!.endBatteryLevel = endBattery.toDouble();
    if (_activeTrip!.startBatteryLevel != null) {
      _activeTrip!.estimatedBatteryUsed = _activeTrip!.startBatteryLevel! - _activeTrip!.endBatteryLevel!;
      if (_activeTrip!.estimatedBatteryUsed! < 0) _activeTrip!.estimatedBatteryUsed = 0; // Prevent negative if charged
    }
    
    await ref.read(databaseServiceProvider).saveTrip(_activeTrip!);
    
    // Clear Notification
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    await flutterLocalNotificationsPlugin.cancel(888);
    
    _activeTrip = null;
    ref.read(activeTripStatsProvider.notifier).state = null;
  }
  
  Future<void> _processLocationUpdate(Position position, Trip trip) async {
    // Calculate distance to destination in meters
    double distanceInMeters = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      trip.destinationLat,
      trip.destinationLng,
    );
    
    // If distance is less than wakeRadius, trigger alarm!
    if (distanceInMeters <= trip.wakeRadius) {
      await _triggerAlarm(trip);
      return;
    }
    
    // Update ETA (Basic estimation assuming 40 km/h average for MVP)
    // 40 km/h = 11.11 m/s
    double estimatedSeconds = distanceInMeters / 11.11;
    int estimatedMinutes = (estimatedSeconds / 60).round();
    String etaString = estimatedMinutes > 60 
        ? '${estimatedMinutes ~/ 60}h ${estimatedMinutes % 60}m' 
        : '${estimatedMinutes}m';
        
    ref.read(activeTripStatsProvider.notifier).state = TripStats(distanceInMeters, etaString);
    await _updateNotification(trip, distanceInMeters, etaString);
  }
  
  Future<void> _updateNotification(Trip trip, double distance, String eta) async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    
    String distanceString = distance > 1000 
        ? '${(distance / 1000).toStringAsFixed(1)} km' 
        : '${distance.toStringAsFixed(0)} m';
    
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'ATAMI_tracking',
      'ATAMI Tracking',
      channelDescription: 'Active trip tracking',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
    );
    
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
    
    await flutterLocalNotificationsPlugin.show(
      888,
      trip.destinationName,
      'Remaining: $distanceString • ETA: $eta • Monitoring...',
      platformDetails,
    );
  }
  
  Future<void> _triggerAlarm(Trip trip) async {
    await stopTracking();
    
    trip.isActive = false;
    trip.isCompleted = true;
    await ref.read(databaseServiceProvider).saveTrip(trip);
    
    await ref.read(notificationServiceProvider).showApproachingNotification(trip.destinationName);
  }
}
