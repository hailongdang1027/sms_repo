import 'package:secure_sms/features/home/repositories/hive_partner_repo.dart';
import 'package:secure_sms/features/home/repositories/hive_user_repo.dart';

import '../../features/home/repositories/hive_chat_repo.dart';
import '../../features/home/repositories/hive_config_repo.dart';

typedef ActionClick = void Function();

final hiveChatRepo = HiveChatRepo();
final hivePartnerRepo = HivePartnerRepo();
final hiveUserRepo = HiveUserRepo();
final hiveConfigRepo = HiveConfigRepo();

const String chatBoxName = "chatBox";
const String partnerBoxName = "partnerBox";
const String userBoxName = "userBox";
const String configBoxName = "configBox";

const String defaultKey = "123456aA@";
