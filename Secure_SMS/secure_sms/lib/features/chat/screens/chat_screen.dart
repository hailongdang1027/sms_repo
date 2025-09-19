import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/components/svg_icon.dart';
import 'package:secure_sms/core/model/partner_model.dart';
import 'package:secure_sms/features/home/screens/home_screen.dart';
import 'package:telephony/telephony.dart';

import '../../../components/my_appbar.dart';
import '../../../components/my_header.dart';
import '../../../components/my_loading.dart';
import '../../../components/my_text.dart';
import '../../../components/my_toast.dart';
import '../../../core/logic/aes_implement.dart';
import '../../../core/logic/logic_utils.dart';
import '../../../core/model/chat_model.dart';
import '../../home/providers/chat_provider.dart';
import '../../home/providers/sms_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';
import 'package:cryptography/cryptography.dart';

final Telephony telephony = Telephony.instance;

class ChatScreen extends ConsumerStatefulWidget {
  final String msisdn;

  const ChatScreen({super.key, required this.msisdn});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  String name = "";

  @override
  void initState() {
    super.initState();
    // update last time login
    hiveUserRepo.updateLastLoginTime();
    // hiveChatRepo.deleteOldChats();
  }

  @override
  Future<void> didChangeDependencies() async {
    super.didChangeDependencies();
    // get chatModel from HIVE
    // get contact

    List<ChatModel> chatModels = await hiveChatRepo.getChats(widget.msisdn);
    if (chatModels.isNotEmpty) {
      setState(() {
        name = chatModels.first.name;
      });
    } else {
      final contactName = await getContactName(widget.msisdn);
      setState(() {
        name = contactName;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatsAsync = ref.watch(chatStreamProvider(widget.msisdn));

    return Scaffold(
      appBar: MyAppbar(
        header: MyHeader(
            hasBorderBottom: true,
            hasBackLeftPosition: true,
            hasBackRightPosition: true,
            name: name,
            size: 18,
            rightWidget: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                    onPressed: () async {
                      await FlutterPhoneDirectCaller.callNumber(widget.msisdn);
                    },
                    icon: const Icon(
                      Icons.phone,
                      color: Colors.black,
                    )),
                IconButton(
                    onPressed: () {
                      // showMyDialog(context);
                      _showOptions(context);
                    },
                    icon: const SvgIcon(icon: "setting")),
              ],
            )),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: chatsAsync.when(
                  data: (chats) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_scrollController.hasClients) {
                        _scrollController.animateTo(
                          _scrollController.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                        );
                      }
                    });
                    return ListView.builder(
                      controller: _scrollController,
                      itemCount: chats.length,
                      itemBuilder: (context, index) {
                        final chat = chats[index];
                        return ChatBubble(
                          chatKey: chat.key,
                          canAutoDelete: chat.timeDelete != null,
                          text: chat.message,
                          time: formatTelegramTimeByDateTime(chat.time),
                          isMe: chat.isMine,
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, st) => Center(child: Text("Error: $err")),
                ),
              ),
            ),
            ChatInputBar(
              receiver: widget.msisdn,
              onPasswordRequired: () {
                _showMyDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text("Xoá cuộc trò chuyện"),
                onTap: () {
                  Navigator.pop(ctx);
                  _showConfirmDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.password, color: Colors.blue),
                title: const Text("Thay đổi mật khẩu"),
                onTap: () {
                  Navigator.pop(ctx);
                  _showMyDialog(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const MyText(content: "Xác nhận"),
        content: Text("Bạn muốn xoá đoạn hội thoại với $name ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // cancel
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () {
              hiveChatRepo.deleteChatsByMsisdn(widget.msisdn);

              // return to home screen
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (Route<dynamic> route) => false,
              );
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }

  void _showMyDialog(BuildContext context) {
    final TextEditingController oldPassController = TextEditingController();
    final TextEditingController newPassController = TextEditingController();

    // kiểm tra xem đã tồn tại mật khẩu chưa
    final partner = hivePartnerRepo.getPartner(widget.msisdn);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // cho phép mở rộng full
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom:
                MediaQuery.of(context).viewInsets.bottom + 16, // tránh bàn phím
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Đổi mật khẩu",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (partner != null)
                TextField(
                  controller: oldPassController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.all(Radius.circular(12)), // bo tròn góc
                    ),
                    labelText: 'Mật khẩu cũ',
                  ),
                ),
              const SizedBox(height: 16),
              TextField(
                controller: newPassController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(12)), // bo tròn góc
                  ),
                  labelText: 'Mật khẩu mới',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text("Thoát"),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (partner != null) {
                        final oldPass = oldPassController.text.trim();
                        final newPass = newPassController.text.trim();

                        if (oldPass.isNotEmpty && newPass.isNotEmpty) {
                          // Kiểm tra mật khẩu cũ
                          if (partner.keyDecrypt != oldPass) {
                            showMyToast("Mật khẩu cũ không đúng",
                                backgroundColor: Colors.red,
                                gravity: ToastGravity.TOP);
                            return;
                          }
                          await hivePartnerRepo.addPartner(
                            widget.msisdn,
                            PartnerModel(
                                msisdn: widget.msisdn, keyDecrypt: newPass),
                          );
                          showLoadingDialog(context);
                          // decrypt lại tin nhắn
                          await _decryptingMessages(widget.msisdn);
                          await _loadSms(ref);
                          hideLoadingDialog(context);

                          Navigator.of(ctx).pop();
                          showMyToast("Đã lưu mật khẩu thành công",
                              gravity: ToastGravity.TOP);
                        } else {
                          showMyToast("Mật khẩu không được để trống",
                              backgroundColor: Colors.red,
                              gravity: ToastGravity.TOP);
                        }
                      } else {
                        // chỉ cần nhập mật khẩu mới
                        final newPass = newPassController.text.trim();
                        if (newPass.isNotEmpty) {
                          await hivePartnerRepo.addPartner(
                            widget.msisdn,
                            PartnerModel(
                                msisdn: widget.msisdn, keyDecrypt: newPass),
                          );
                          showLoadingDialog(context);
                          // decrypt lại tin nhắn
                          await _decryptingMessages(widget.msisdn);
                          await _loadSms(ref);
                          hideLoadingDialog(context);

                          Navigator.of(ctx).pop();
                          showMyToast("Đã lưu mật khẩu thành công",
                              gravity: ToastGravity.TOP);
                        } else {
                          showMyToast("Mật khẩu không được để trống",
                              backgroundColor: Colors.red,
                              gravity: ToastGravity.TOP);
                        }
                      }
                    },
                    child: const Text("Đồng ý"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  _decryptingMessages(String msisdn) async {
    try {
      print("Start decrypting messages for $msisdn");
      final allChats = await hiveChatRepo.getChats(msisdn);
      for (var chat in allChats) {
        print("Processing message: ${chat.messageEncrypt}");
        if (chat.isDecrypted == false || chat.isDecrypted == null) {
          String key = defaultKey;
          final partner = hivePartnerRepo.getPartner(chat.msisdn);
          if (partner != null) {
            key = partner.keyDecrypt ?? defaultKey;
          }
          print("KEY decrypt: $key");
          try {
            final decryptedMessage = await AesImplement.decrypt(
              base64Data: chat.messageEncrypt ?? "",
              password: key,
            );
            chat.messageDecrypt = decryptedMessage;
            chat.message = decryptedMessage;
            chat.isDecrypted = true;
            await chat.save(); // Cập nhật lại trong Hive
            print("✅ Message decrypted and updated for ${chat.msisdn}");
          } catch (e) {
            print("❌ Decryption failed for ${chat.msisdn}: $e");
          }
        }
      }
    } catch (e) {
      print("❌ Decrypting messages error: $e");
    }
  }

  _loadSms(WidgetRef ref) async {
    try {
      final perms = await telephony.requestPhoneAndSmsPermissions;

      if (perms ?? false) {
        // 1️⃣ SMS nhận được
        // lấy tin nhắn cuối cùng trong hive chat theo time để chỉ load từ thời điểm đó
        DateTime lastTime = hiveConfigRepo.getLastTimeAddChat() ??
            DateTime.now().toUtc().subtract(const Duration(days: 10));
        print(
            "Last time load SMS after changing password: ${lastTime.add(const Duration(hours: 0))}");

        final receiveList = await telephony.getInboxSms(
          columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
          filter: SmsFilter.where(SmsColumn.DATE).greaterThanOrEqualTo(lastTime
              .add(const Duration(hours: 0))
              .millisecondsSinceEpoch
              .toString()),
          sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
        );
        final limitedList = receiveList.take(200).toList();
        for (var sms in limitedList) {
          debugPrint("SMS IN ${sms.address} - ${sms.body}");
          final contactName = await getContactName(sms.address ?? "");
          // only add if this message can be decrypted
          String key = defaultKey;
          final partner = hivePartnerRepo.getPartner(sms.address ?? "");
          if (partner != null) {
            key = partner.keyDecrypt ?? defaultKey;
          }
          print("KEY decrypt: $key");
          String messageDecrypt = sms.body ?? "";
          bool canDecrypt = false;

          if (sms.address == null ||
              (sms.address != null && sms.address!.length < 8)) {
            continue; // bỏ qua các tin nhắn lạ
          }
          if (normalizePhone(sms.address ?? "") != widget.msisdn) {
            // bỏ qua các tin nhắn từ số khác
            continue;
          }
          // kiểm tra xem tin nhắn đã tồn tại chưa, dựa theo thời gian lưu tin
          final existingChats = await hiveChatRepo.getChats(widget.msisdn);
          final exists = existingChats.any((chat) =>
              chat.time.millisecondsSinceEpoch == (sms.date ?? 0) &&
              chat.isMine == false);
          if (exists) {
            print("Message already exists, skipping...");
            continue; // bỏ qua tin nhắn đã tồn tại
          }
          try {
            messageDecrypt = await AesImplement.decrypt(
              base64Data: sms.body ?? "",
              password: key,
            );
            canDecrypt = true;
          } catch (e) {
            if (e is SecretBoxAuthenticationError) {
              print(
                  "❌ Authentication failed! Probably wrong key, nonce, or corrupted data. but still save the encrypted message.");
              hiveChatRepo.addChat(
                normalizePhone(sms.address ?? ""),
                ChatModel(
                    name: contactName,
                    msisdn: sms.address ?? "",
                    message: messageDecrypt,
                    time: DateTime.fromMillisecondsSinceEpoch(sms.date ?? 0)
                        .toLocal()
                        .toUtc(),
                    isMine: false,
                    isDecrypted: false,
                    // Assuming these are incoming messages
                    messageDecrypt: messageDecrypt,
                    messageEncrypt: sms.body),
              );
            } else {
              print("⚠️ Some other error: $e");
            }
            print("❌ Decryption failed: $e");
            canDecrypt = false;
          }
          if (canDecrypt) {
            hiveChatRepo.addChat(
              normalizePhone(sms.address ?? ""),
              ChatModel(
                  name: contactName,
                  msisdn: sms.address ?? "",
                  message: messageDecrypt,
                  time: DateTime.fromMillisecondsSinceEpoch(sms.date ?? 0)
                      .toLocal()
                      .toUtc(),
                  isMine: false,
                  isDecrypted: canDecrypt,
                  // Assuming these are incoming messages
                  messageDecrypt: messageDecrypt,
                  messageEncrypt: sms.body),
            );
          }
        }
        hiveConfigRepo.updateLastTimeAddChat(DateTime.now().toUtc());
      }
    } catch (Exception) {
      print("❌ Load SMS error: $Exception");
    }
  }
}
