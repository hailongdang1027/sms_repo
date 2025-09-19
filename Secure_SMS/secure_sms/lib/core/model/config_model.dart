import 'package:hive/hive.dart';

part 'config_model.g.dart';

@HiveType(typeId: 4)
class ConfigModel extends HiveObject {
  @HiveField(0)
  DateTime lastTimeInsertChat;

  ConfigModel({
    required this.lastTimeInsertChat,
  });
}
