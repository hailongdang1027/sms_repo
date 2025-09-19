import 'package:hive/hive.dart';
import 'package:secure_sms/core/model/chat_model.dart';
import 'package:secure_sms/core/model/partner_model.dart';

import '../../../common/global/global_para.dart';
import '../../../core/model/user_model.dart';

class HiveUserRepo {
  Future<void> initializeHiveUser() async {
    // Đăng ký adapter nếu chưa đăng ký
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    // Mở box
    await Hive.openBox<UserModel>(userBoxName);
  }

  Future<void> addUser(String key, UserModel value) async {
    final box = Hive.box<UserModel>(userBoxName);
    await box.put(key, value);
  }

  UserModel? getUser() {
    final box = Hive.box<UserModel>(userBoxName);
    return box.values.isNotEmpty ? box.values.first : null;
  }

  UserModel? getUserByUserAndPassword(String username, String password) {
    final box = Hive.box<UserModel>(userBoxName);
    try {
      return box.values.firstWhere(
        (user) => user.msisdn == username && user.password == password,
      );
    } catch (_) {
      return null; // nếu không có user thì trả null
    }
  }

  // counter up to wrong time
  Future<void> incrementWrongLoginCount() async {
    final box = Hive.box<UserModel>(userBoxName);
    final user = box.values.isNotEmpty ? box.values.first : null;
    if (user != null) {
      user.wrongTime++;
      await box.put(user.msisdn, user);
    }
  }

  // update last login time
  Future<void> updateLastLoginTime() async {
    final box = Hive.box<UserModel>(userBoxName);
    final user = box.values.isNotEmpty ? box.values.first : null;
    if (user != null) {
      user.lastLoginTime = DateTime.now().toUtc();
      await box.put(user.msisdn, user);
    }
  }

  // get the wrong time login
  int getWrongLoginCount() {
    final box = Hive.box<UserModel>(userBoxName);
    final user = box.values.isNotEmpty ? box.values.first : null;
    return user?.wrongTime ?? 0;
  }

  // reset wrong login count
  Future<void> resetWrongLoginCount() async {
    final box = Hive.box<UserModel>(userBoxName);
    final user = box.values.isNotEmpty ? box.values.first : null;
    if (user != null) {
      user.wrongTime = 0;
      await box.put(user.msisdn, user);
    }
  }

  List<UserModel> getAllUsers() {
    final box = Hive.box<UserModel>(userBoxName);
    return box.values.toList();
  }

  // set last login time < 15 minutes
  Future<void> resetLastLoginTime() async {
    final box = Hive.box<UserModel>(userBoxName);
    final user = box.values.isNotEmpty ? box.values.first : null;
    if (user != null) {
      user.lastLoginTime = DateTime.now().subtract(const Duration(minutes: 20));
      await box.put(user.msisdn, user);
    }
  }

  // update password
  Future<void> updatePassword(String newPassword) async {
    final box = Hive.box<UserModel>(userBoxName);
    final user = box.values.isNotEmpty ? box.values.first : null;
    if (user != null) {
      user.password = newPassword;
      await box.put(user.msisdn, user);
    }
  }

  Future<void> deleteUser(String key) async {
    final box = Hive.box<UserModel>(userBoxName);
    await box.delete(key);
  }

  Future<void> clearAll() async {
    final box = Hive.box<UserModel>(userBoxName);
    await box.clear();
  }
}
