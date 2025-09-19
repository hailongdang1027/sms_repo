import 'package:hive/hive.dart';
import 'package:secure_sms/common/global/global_para.dart';

import '../../../core/model/config_model.dart';

class HiveConfigRepo {
  static const String boxName = configBoxName;

  Future<void> initialize() async {
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(ConfigModelAdapter());
    }
    await Hive.openBox<ConfigModel>(boxName);
  }

  // update last time add chat
  Future<void> updateLastTimeAddChat(DateTime time) async {
    final box = Hive.box<ConfigModel>(boxName);
    print("Update last time add chat: $time");
    await box.put("app_config", ConfigModel(lastTimeInsertChat: time.toUtc()));
  }

  // get last time add chat
  DateTime? getLastTimeAddChat() {
    final box = Hive.box<ConfigModel>(boxName);
    final config = box.get("app_config");
    if (config == null) return null;
    return config.lastTimeInsertChat;
  }
}
