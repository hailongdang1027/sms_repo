import 'dart:collection';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:secure_sms/core/model/chat_model.dart';

class SmsNotifier extends StateNotifier<Map<String, List<ChatModel>>> {
  SmsNotifier() : super({});

  /// Thêm 1 tin nhắn
  void add(ChatModel chat) {
    final updated = Map<String, List<ChatModel>>.from(state);

    final messages = updated[chat.msisdn] ?? [];
    updated[chat.msisdn] = [...messages, chat]
      ..sort((a, b) => a.time.compareTo(b.time)); // sort trong thread

    state = _sortThreads(updated);
  }

  /// Thêm nhiều tin nhắn (nhiều số khác nhau)
  void addAll(List<ChatModel> chats) {
    final updated = Map<String, List<ChatModel>>.from(state);

    for (final chat in chats) {
      final messages = updated[chat.msisdn] ?? [];
      updated[chat.msisdn] = [...messages, chat]
        ..sort((a, b) => a.time.compareTo(b.time)); // sort trong thread
    }

    state = _sortThreads(updated);
  }

  /// Xoá cả thread
  void removeThread(String msisdn) {
    final updated = Map<String, List<ChatModel>>.from(state);
    updated.remove(msisdn);
    state = _sortThreads(updated);
  }

  /// Xoá 1 message trong thread
  void removeMessage(String msisdn, int index) {
    final updated = Map<String, List<ChatModel>>.from(state);
    final messages = updated[msisdn];
    if (messages != null && index < messages.length) {
      final newMessages = [...messages]..removeAt(index);
      updated[msisdn] = newMessages;
    }
    state = _sortThreads(updated);
  }

  /// Sắp xếp thread theo last message time (newest → oldest)
  Map<String, List<ChatModel>> _sortThreads(
      Map<String, List<ChatModel>> input) {
    final entries = input.entries.toList();

    entries.sort((a, b) {
      final lastA = a.value.isNotEmpty ? a.value.last.time : DateTime(0);
      final lastB = b.value.isNotEmpty ? b.value.last.time : DateTime(0);
      return lastB.compareTo(lastA); // newest first
    });

    return LinkedHashMap.fromEntries(entries);
  }
}

final smsProvider =
    StateNotifierProvider<SmsNotifier, Map<String, List<ChatModel>>>(
        (ref) => SmsNotifier());
