import 'package:isar/isar.dart';

part 'trip.g.dart';

@collection
class Trip {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  // Start Location
  late String startLocationName;
  late double startLat;
  late double startLng;

  // Destination Location
  late String destinationName;
  late double destinationLat;
  late double destinationLng;

  // Preferences
  /// Wake radius in meters (e.g. 500, 1000, 2000)
  late int wakeRadius;
  
  /// "vibrate", "ring", "both"
  late String alarmMode;
  
  /// "walking", "car", "bus", "train"
  late String travelMode;

  // Schedule
  late bool isRecurring;
  
  /// 1 = Monday, 7 = Sunday
  List<int> repeatDays = [];
  
  late int departureHour;
  late int departureMinute;

  // State
  late bool isActive;
  bool isCompleted = false;
  
  // Battery Tracking
  double? startBatteryLevel;
  double? endBatteryLevel;
  double? estimatedBatteryUsed;
  
  // Timestamps
  late DateTime createdAt;
  late DateTime updatedAt;
}
