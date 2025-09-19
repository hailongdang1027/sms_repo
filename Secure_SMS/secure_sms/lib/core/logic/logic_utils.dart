import 'dart:convert';

import 'package:flutter_contacts/diacritics.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../model/chat_model.dart';

String formatTelegramTime(String dateStr) {
  try {
    DateTime dt = DateTime.parse(dateStr); // parse từ chuỗi

    DateTime now = DateTime.now();

    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      // Hôm nay -> hiển thị giờ phút kiểu 12h AM/PM
      return DateFormat('hh:mm a').format(dt); // ví dụ: 02:39 PM
    } else if (dt.isAfter(now.subtract(const Duration(days: 7)))) {
      // Trong vòng 7 ngày -> hiển thị thứ
      return DateFormat('EEE').format(dt); // ví dụ: Tue
    } else if (dt.year == now.year) {
      // Cùng năm -> hiển thị dd/MM
      return DateFormat('dd/MM').format(dt); // ví dụ: 13/08
    } else {
      // Năm khác -> hiển thị dd/MM/yyyy
      return DateFormat('dd/MM/yyyy').format(dt);
    }
  } catch (e) {
    // Nếu có lỗi trong quá trình parse hoặc định dạng, trả về chuỗi gốc
    print("Lỗi định dạng thời gian: $e");
    return dateStr;
  }
}

String formatTelegramTimeByDateTime(DateTime dt) {
  try {
    DateTime now = DateTime.now();
    dt = dt.add(const Duration(hours: 7));
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      // Hôm nay -> hiển thị giờ phút kiểu 12h AM/PM
      return DateFormat('hh:mm a').format(dt); // ví dụ: 02:39 PM
    } else if (dt.isAfter(now.subtract(const Duration(days: 7)))) {
      // Trong vòng 7 ngày -> hiển thị thứ
      return DateFormat('EEE').format(dt); // ví dụ: Tue
    } else if (dt.year == now.year) {
      // Cùng năm -> hiển thị dd/MM
      return DateFormat('dd/MM').format(dt); // ví dụ: 13/08
    } else {
      // Năm khác -> hiển thị dd/MM/yyyy
      return DateFormat('dd/MM/yyyy').format(dt);
    }
  } catch (e) {
    // Nếu có lỗi trong quá trình parse hoặc định dạng, trả về chuỗi gốc
    print("Lỗi định dạng thời gian: $e");
    return dt.toString();
  }
}

// Future<String> getContactName(String phoneNumber) async {
//   // Yêu cầu quyền
//   if (await Permission.contacts.request().isGranted) {
//     Iterable<Contact> contacts = await ContactsService.getContacts(
//       withThumbnails: false,
//     );
//
//     for (var contact in contacts) {
//       for (var phone in contact.phones ?? []) {
//         if (phone.value != null &&
//             phone.value!.replaceAll(RegExp(r'\D'), '') ==
//                 phoneNumber.replaceAll(RegExp(r'\D'), '')) {
//           return contact.displayName ?? phoneNumber;
//         }
//       }
//     }
//   }
//   return phoneNumber; // fallback nếu không tìm thấy
// }

Future<String> getContactName(String phoneNumber) async {
  String cleanedNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');
  String? foundName;

  if (await Permission.contacts.request().isGranted) {
    List<Contact> contacts =
        await FlutterContacts.getContacts(withProperties: true);

    for (var contact in contacts) {
      for (var phone in contact.phones) {
        if (phone.normalizedNumber.replaceAll(RegExp(r'\D'), '') ==
            cleanedNumber) {
          foundName = contact.displayName;
          break; // thoát vòng for trong contact.phones
        }
      }
      if (foundName != null) break; // thoát vòng for ngoài
    }
  }

  return foundName ?? phoneNumber; // chỉ return 1 lần
}

Map<String, ChatModel?> getFirstMessages(Map<String, List<ChatModel>> state) {
  final result = <String, ChatModel?>{};
  for (final entry in state.entries) {
    result[entry.key] = entry.value.isNotEmpty ? entry.value.first : null;
  }
  return result;
}

/// Lấy tin nhắn mới nhất (latest) của từng số
Map<String, ChatModel?> getLastMessages(Map<String, List<ChatModel>> state) {
  final result = <String, ChatModel?>{};
  for (final entry in state.entries) {
    result[entry.key] = entry.value.isNotEmpty ? entry.value.last : null;
  }
  return result;
}

String normalizePhone(String phone) {
  // Loại bỏ tất cả ký tự không phải số
  String digits = phone.replaceAll(RegExp(r'\D'), '');

  // Nếu bắt đầu bằng 0 → đổi thành +84
  if (digits.startsWith('0')) {
    digits = '+84${digits.substring(1)}';
  }
  // Nếu bắt đầu bằng 84 → thêm dấu +
  else if (digits.startsWith('84')) {
    digits = '+$digits';
  }
  // Nếu đã bắt đầu bằng +84 → giữ nguyên
  else if (digits.startsWith('+84')) {
    digits = '+84${digits.substring(3)}';
  }
  // Các trường hợp khác → giữ nguyên
  else {
    digits = '+$digits';
  }

  return digits;
}

String normalizeText(String text) {
  return removeDiacritics(text).toLowerCase();
}

bool hasNonDigit(String input) {
  return RegExp(r'\D').hasMatch(input);
}

bool isPossibleAesCipher(String base64CipherText) {
  try {
    final bytes = base64Decode(base64CipherText);

    // AES luôn tạo ra ciphertext với độ dài bội số 16 bytes (block size 128-bit)
    print("${base64CipherText} is AES : ${bytes.length % 16 == 0}");
    return bytes.length % 16 == 0;
  } catch (e) {
    // Không phải Base64 hợp lệ
    return false;
  }
}
