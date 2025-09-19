import 'package:hive/hive.dart';
import 'package:secure_sms/common/global/global_para.dart';

import '../../../core/model/chat_model.dart';

class HiveChatRepo {
  static const String boxName = chatBoxName;

  Future<void> initialize() async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ChatModelAdapter());
    }
    await Hive.openBox<ChatModel>(boxName);
  }

  Future<void> addChat(String msisdn, ChatModel chat) async {
    final box = Hive.box<ChatModel>(boxName);
    await box.put("${msisdn}_${chat.time.millisecondsSinceEpoch}", chat);
  }

  Future<List<ChatModel>> getChats(String msisdn) async {
    final box = Hive.box<ChatModel>(boxName);
    final chats = box.values.where((c) => c.msisdn == msisdn).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    return chats;
  }

  Future<Map<String, List<ChatModel>>> getAllChats() async {
    final box = Hive.box<ChatModel>(boxName);
    final grouped = <String, List<ChatModel>>{};

    for (final chat in box.values) {
      grouped.putIfAbsent(chat.msisdn, () => []).add(chat);
    }

    // Sort each list by time
    for (final list in grouped.values) {
      list.sort((a, b) => a.time.compareTo(b.time));
    }

    return grouped;
  }

  bool hasChat() {
    final box = Hive.box<ChatModel>(boxName);
    return box.values.isNotEmpty;
  }

  Future<void> deleteChat(String key) async {
    final box = Hive.box<ChatModel>(boxName);
    await box.delete(key);
  }

  // delete all chats belonged to msisdn
  Future<void> deleteChatsByMsisdn(String msisdn) async {
    final box = Hive.box<ChatModel>(boxName);
    final keysToDelete = box.keys.where((key) {
      final chat = box.get(key);
      return chat != null && chat.msisdn == msisdn;
    }).toList();

    for (final key in keysToDelete) {
      await box.delete(key);
    }
  }

  Future<void> clearAll() async {
    final box = Hive.box<ChatModel>(boxName);
    await box.clear();
  }

  // delete all chats which have time delete and timeDelete < DateTime.now()
  Future<void> deleteOldChats() async {
    final box = Hive.box<ChatModel>(boxName);
    print("Deleting old chats before ${DateTime.now().toUtc()}...");
    // printAllChats();
    final keysToDelete = box.keys.where((key) {
      final chat = box.get(key);
      return chat != null &&
          chat.timeDelete != null &&
          chat.timeDelete!.isBefore(DateTime.now().toUtc());
    }).toList();

    for (final key in keysToDelete) {
      // print("Delete chat key $key");
      await box.delete(key);
    }
  }

  // set time delete for a chat
  Future<void> setTimeDelete(String key, DateTime timeDelete) async {
    final box = Hive.box<ChatModel>(boxName);
    final chat = box.get(key);
    if (chat != null) {
      chat.timeDelete = timeDelete.toUtc();
      print("Set time delete to ${chat.timeDelete}");
      await box.put(key, chat);
    }
  }

  // print all chats in the box
  void printAllChats() {
    final box = Hive.box<ChatModel>(boxName);
    print("All chats in the box:");
    for (final chat in box.values) {
      print(
          "Key: ${chat.msisdn}_${chat.time.millisecondsSinceEpoch}, Name: ${chat.name}, MSISDN: ${chat.msisdn}, Message: ${chat.message}, Time: ${chat.time}, IsMine: ${chat.isMine}, TimeDelete: ${chat.timeDelete}");
    }
  }

  List<ChatModel> getAllChatFromHive() {
    final box = Hive.box<ChatModel>(boxName);
    return box.values.toList();
  }
}
