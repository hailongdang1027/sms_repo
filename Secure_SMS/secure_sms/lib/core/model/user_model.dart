import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 2)
class UserModel extends HiveObject {
  @HiveField(0)
  final String msisdn;

  @HiveField(1)
  String password;

  @HiveField(2)
  final bool isFirstTime; // Default to true, can be set later if needed

  @HiveField(3)
  DateTime lastLoginTime; // Optional field for last login time

  @HiveField(4)
  int wrongTime; // Optional field for wrong login attempts

  UserModel({
    required this.msisdn,
    required this.password,
    this.isFirstTime = true,
    required this.lastLoginTime,
    required this.wrongTime,
  });
}
