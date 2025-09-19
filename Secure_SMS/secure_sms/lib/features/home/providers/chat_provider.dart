import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/core/model/chat_model.dart';

/// Provider mở box
final chatBoxProvider = FutureProvider<Box<ChatModel>>((ref) async {
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ChatModelAdapter());
  }
  return await Hive.openBox<ChatModel>(chatBoxName);
});

/// Stream chats theo msisdn
final chatStreamProvider =
    StreamProvider.family<List<ChatModel>, String>((ref, msisdn) async* {
  final box = await ref.watch(chatBoxProvider.future);

  // initial
  yield box.values.where((c) => c.msisdn == msisdn).toList()
    ..sort((a, b) => a.time.compareTo(b.time));

  // listen thay đổi
  yield* box.watch().map((_) {
    final chats = box.values.where((c) => c.msisdn == msisdn).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    return chats;
  });
});

/// Stream toàn bộ chats (mọi msisdn)
final allChatStreamProvider =
    StreamProvider<Map<String, List<ChatModel>>>((ref) async* {
  final box = await ref.watch(chatBoxProvider.future);

  // initial
  yield _groupByMsisdn(box);

  // listen thay đổi
  yield* box.watch().map((_) => _groupByMsisdn(box));
});

Map<String, List<ChatModel>> _groupByMsisdn(Box<ChatModel> box) {
  final Map<String, List<ChatModel>> grouped = {};
  for (final chat in box.values) {
    grouped.putIfAbsent(chat.msisdn, () => []).add(chat);
  }
  // sort từng list
  for (final list in grouped.values) {
    list.sort((a, b) => a.time.compareTo(b.time));
  }
  return grouped;
}
