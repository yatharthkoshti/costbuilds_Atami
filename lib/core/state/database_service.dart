import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/trip.dart';
import '../models/user_profile.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  throw UnimplementedError('DatabaseService must be overridden in ProviderScope');
});

class DatabaseService {
  late final Isar isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [TripSchema, UserProfileSchema],
      directory: dir.path,
    );
  }

  // --- Profile Methods ---
  
  Stream<UserProfile?> listenToUserProfile() {
    return isar.userProfiles.where().watch(fireImmediately: true).map((profiles) => profiles.isNotEmpty ? profiles.first : null);
  }

  Future<UserProfile?> getUserProfile() async {
    return await isar.userProfiles.where().findFirst();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await isar.writeTxn(() async {
      await isar.userProfiles.put(profile);
    });
  }

  Future<void> clearAllData() async {
    await isar.writeTxn(() async {
      await isar.clear();
    });
  }

  // --- Trip CRUD Operations ---

  Future<void> saveTrip(Trip trip) async {
    await isar.writeTxn(() async {
      await isar.trips.put(trip);
    });
  }

  Future<void> deleteTrip(int id) async {
    await isar.writeTxn(() async {
      await isar.trips.delete(id);
    });
  }

  Future<void> toggleTripActive(int id, bool isActive) async {
    await isar.writeTxn(() async {
      final trip = await isar.trips.get(id);
      if (trip != null) {
        trip.isActive = isActive;
        trip.updatedAt = DateTime.now();
        await isar.trips.put(trip);
      }
    });
  }

  Stream<List<Trip>> watchAllTrips() {
    return isar.trips.where().watch(fireImmediately: true);
  }

  Stream<List<Trip>> watchRecurringTrips() {
    return isar.trips.filter().isRecurringEqualTo(true).watch(fireImmediately: true);
  }

  Stream<List<Trip>> watchOneTimeTrips() {
    return isar.trips.filter().isRecurringEqualTo(false).watch(fireImmediately: true);
  }

  Stream<List<Trip>> watchRecentTrips() {
    return isar.trips
        .filter()
        .isRecurringEqualTo(false)
        .sortByUpdatedAtDesc()
        .limit(5)
        .watch(fireImmediately: true);
  }
}

final allTripsProvider = StreamProvider<List<Trip>>((ref) {
  return ref.watch(databaseServiceProvider).watchAllTrips();
});

final recentTripsProvider = StreamProvider<List<Trip>>((ref) {
  return ref.watch(databaseServiceProvider).watchRecentTrips();
});

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  return ref.watch(databaseServiceProvider).listenToUserProfile();
});
