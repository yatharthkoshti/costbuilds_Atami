import 'package:isar/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = Isar.autoIncrement;

  late String uid; // Firebase UID
  late String googleEmail;
  late String displayName;
  String? phoneNumber;
  late DateTime createdAt;
  late DateTime updatedAt;
  
  bool hasCompletedOnboarding = false;
}
