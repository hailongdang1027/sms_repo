import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/components/my_toast.dart';
import 'package:secure_sms/components/svg_icon.dart';
import 'package:secure_sms/core/logic/aes_implement.dart';
import 'package:telephony/telephony.dart';
import '../../../core/logic/logic_utils.dart';
import '../../../core/model/chat_model.dart';
import '../../../main.dart';
import '../../home/providers/sms_provider.dart';

class ChatInputBar extends ConsumerStatefulWidget {
  final String receiver;
  final ActionClick? onPasswordRequired;

  const ChatInputBar(
      {super.key, required this.receiver, this.onPasswordRequired});

  @override
  ConsumerState<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends ConsumerState<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  final Telephony _telephony = Telephony.instance;
  static const _platform = MethodChannel("sms_channel");

  /// Gửi SMS thích ứng Android <10 và >=10
  Future<bool> sendSmsAdaptive(String number, String message) async {
    try {
      // encrypt message if needed
      // get key from HIVE
      String key = defaultKey;
      final partner = hivePartnerRepo.getPartner(number);
      if (partner != null) {
        key = partner.keyDecrypt ?? defaultKey;
      } else {
        // required password
        showMyToast("Bạn cần tạo mật khẩu trước khi gửi tin.");
        // show password dialog
        if (widget.onPasswordRequired != null) {
          widget.onPasswordRequired!();
        }
        return false;
      }
      print("KEY encrypt: $key");
      final messageEncrypt = await AesImplement.encrypt(
        plaintext: message,
        password: key,
      );
      final result = await _platform.invokeMethod(
        "sendSms",
        {"number": normalizePhone(number), "message": messageEncrypt},
      );
      if (result == true) {
        print("Add to HIVE $number");
        // add message to local storage
        final contactName = await getContactName(number);
        final chatModel = ChatModel(
            name: contactName,
            msisdn: normalizePhone(number),
            message: message,
            time: DateTime.now().toUtc(),
            isMine: true,
            messageEncrypt: messageEncrypt,
            messageDecrypt: message);
        hiveChatRepo.addChat(number, chatModel);

        // update last time login
        hiveUserRepo.updateLastLoginTime();

        hiveConfigRepo.updateLastTimeAddChat(DateTime.now().toUtc());
        // hiveChatRepo.printAllChats();

        // clear input field
        _controller.clear();
        print("Add to HIVE success");
      }

      return result == true;
    } on PlatformException catch (e) {
      print("❌ Gửi SMS thất bại: ${e.message}");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        color: Colors.white,
        child: Container(
          padding: const EdgeInsets.only(left: 20),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              // TextField mở rộng
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: "Message",
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      color: Color(0xFFB0B0B0),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ),
              // Icon send
              Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () {
                    final message = _controller.text.trim();
                    if (message.isNotEmpty) {
                      sendSmsAdaptive(widget.receiver, message);
                    }
                  },
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: SvgIcon(
                      icon: "send",
                      color: Color(0xFF65a9e0),
                      size: 30,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
