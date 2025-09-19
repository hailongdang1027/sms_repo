import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:secure_sms/core/model/config_model.dart';
import 'package:secure_sms/core/model/user_model.dart';
import 'package:secure_sms/features/signup/screens/signup_screen.dart';
import 'package:telephony/telephony.dart';
import 'common/constants/constants.dart';
import 'common/global/global_para.dart';
import 'core/logic/aes_implement.dart';
import 'core/logic/logic_utils.dart';
import 'core/model/chat_model.dart';
import 'features/home/screens/home_screen.dart';
import 'features/login/screens/login_screen.dart';
import 'package:cryptography/cryptography.dart';

final Telephony telephony = Telephony.instance;
const smsChannel = EventChannel("sms_events");
const platform = MethodChannel("sms_default_channel");

// Kiểm tra có là default SMS app chưa
Future<bool> isDefaultSmsApp() async {
  try {
    final result = await platform.invokeMethod("isDefaultSmsApp");
    return result == true;
  } on PlatformException {
    return false;
  }
}

// Yêu cầu người dùng đổi app
Future<void> requestSetDefaultSmsApp() async {
  try {
    await platform.invokeMethod("setDefaultSmsApp");
  } on PlatformException catch (e) {
    print("❌ Lỗi: ${e.message}");
  }
}

Future<void> requestContactsPermission() async {
  var status = await Permission.contacts.status;
  if (!status.isGranted) {
    status = await Permission.contacts.request();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Permission.sms.request();
  await Permission.phone.request();
  await requestContactsPermission();

  final isDefault = await isDefaultSmsApp();
  // if (!isDefault) await requestSetDefaultSmsApp();

  await Hive.initFlutter();
  hivePartnerRepo.initializeHivePartner();
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(UserModelAdapter());
  }
  await Hive.openBox<UserModel>(userBoxName);

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ChatModelAdapter());
  }
  await Hive.openBox<ChatModel>(chatBoxName);

  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(ConfigModelAdapter());
  }
  await Hive.openBox<ConfigModel>(configBoxName);

  hiveChatRepo.deleteOldChats();

// Start background service
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart, // isolate chạy riêng
      isForegroundMode: true,
      autoStart: true,
    ),
    iosConfiguration: IosConfiguration(),
  );

  await service.startService();

  runApp(
    const ProviderScope(
      child: SecureSmsApp(),
    ),
  );
}

@pragma('vm:entry-point')
Future<void> onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ChatModelAdapter());
  }
  await Hive.openBox<ChatModel>(chatBoxName);

  // Lắng nghe stop
  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  // ⏰ Xoá liên tục mỗi 10s
  Timer.periodic(const Duration(seconds: 10), (timer) async {
    print("⏰ Background service đang chạy cleanup...");
    service.invoke("deleteOldChats");
  });

  print("✅ Background service đã khởi động và sẽ xoá liên tục!");
}

class SecureSmsApp extends ConsumerStatefulWidget {
  const SecureSmsApp({super.key});

  @override
  ConsumerState<SecureSmsApp> createState() => _SecureSmsAppState();
}

class _SecureSmsAppState extends ConsumerState<SecureSmsApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    /// Lắng nghe SMS ở đây (sau khi app đã khởi động)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _listenNativeSms(ref);
      await _loadSms(ref);
      await _checkDecryptingMessages();
    });

    FlutterBackgroundService().on("deleteOldChats").listen((event) {
      print("Delete old chat on main UI");
      hiveChatRepo.deleteOldChats(); // thực hiện xoá tại đây
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // load dữ liệu từ Hive
    debugPrint("📥 Hive is empty, loading from Telephony...");
    var data = hiveChatRepo.getAllChats();
    data.then((value) {
      if (value.isNotEmpty) {
        debugPrint("📥 Loaded ${value.length} chats from Hive");
      } else {
        debugPrint("📥 No chats found in Hive");
      }
    }).catchError((error) {
      debugPrint("❌ Error loading chats from Hive: $error");
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Hive.openBox<UserModel>(userBoxName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        final user = hiveUserRepo.getUser();

        int requiredAction = MyConstants.requiredLogin; // mặc định là cần login

        if (user != null) {
          final expiredTime =
              user.lastLoginTime.add(const Duration(seconds: 1));
          if (expiredTime.isAfter(DateTime.now())) {
            requiredAction = MyConstants
                .canEnter; // vẫn còn trong hạn => không cần login lại
          }
        } else {
          debugPrint("📥 No user found in Hive, must login");
          requiredAction = MyConstants.requiredSignup;
        }

        return MaterialApp(
          title: 'SS07',
          themeMode: ThemeMode.light,
          theme: ThemeData(
            primaryColor: Colors.white,
            scaffoldBackgroundColor: Colors.white,
          ),
          debugShowCheckedModeBanner: false,
          routes: {
            "/home": (_) => const HomeScreen(),
          },
          home: requiredAction == MyConstants.requiredLogin
              ? const LoginScreen()
              : requiredAction == MyConstants.requiredSignup
                  ? const SignupScreen()
                  : const HomeScreen(),
        );
      },
    );
  }

  void _listenNativeSms(WidgetRef ref) {
    try {
      smsChannel.receiveBroadcastStream().listen((event) async {
        final Map<dynamic, dynamic> sms = event;
        final senderName = sms['sender'];
        final phoneNumber = sms['number'];
        final body = sms['body'];
        final timestamp = sms['time'];

        final receivedTime =
            DateTime.fromMillisecondsSinceEpoch(timestamp).toLocal();
        print("${sms['type']} | ${sms['sender']} | ${sms['body']}");

        // Save to Hive
        String key = defaultKey;
        final partner = hivePartnerRepo.getPartner(phoneNumber);
        if (partner != null) {
          key = partner.keyDecrypt ?? defaultKey;
        }
        print("KEY decrypt: $key");
        var messageDecrypt = body;
        try {
          messageDecrypt = await AesImplement.decrypt(
            base64Data: body,
            password: key,
          );
        } catch (e) {
          print("❌ Decryption failed: $e");
        }
        hiveChatRepo.addChat(
            normalizePhone(phoneNumber),
            ChatModel(
                name: senderName ?? phoneNumber,
                msisdn: normalizePhone(phoneNumber),
                message: messageDecrypt ?? "",
                time: receivedTime.toUtc(),
                isMine: sms['type'] == 'out' ? true : false,
                messageDecrypt: messageDecrypt,
                // Assuming no decryption needed here
                messageEncrypt: body));

        debugPrint("📥 New SMS added to provider");
      });
    } catch (e) {
      print("❌ Error listening to SMS: $e");
    }
  }

  Future<void> _loadSms(WidgetRef ref) async {
    try {
      final perms = await telephony.requestPhoneAndSmsPermissions;

      if (perms ?? false) {
        // 1️⃣ SMS nhận được
        // lấy tin nhắn cuối cùng trong hive chat theo time để chỉ load từ thời điểm đó
        DateTime lastTime = hiveConfigRepo.getLastTimeAddChat() ??
            DateTime.now().toUtc().subtract(const Duration(days: 10));
        print("Last time load SMS: ${lastTime.add(const Duration(hours: 7))}");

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

          // 2️⃣ SMS gửi đi
          //   final sentList = await telephony.getSentSms(
          //     columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
          //     sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
          //   );
          //
          //   for (var sms in sentList) {
          //     final contactName = await getContactName(sms.address ?? "");
          //     debugPrint("SMS OUT ${sms.address} - ${sms.body}");
          //     smsModels.add(
          //       ChatModel(
          //         name: contactName ?? sms.address ?? "",
          //         msisdn: sms.address ?? "",
          //         message: sms.body ?? "",
          //         time:
          //             DateTime.fromMillisecondsSinceEpoch(sms.date ?? 0).toLocal(),
          //         isMine: true, // Assuming these are sent messages
          //       ),
          //     );
          //   }
          //   ref.read(smsProvider.notifier).addAll(smsModels);
          //   // Save to Hive
          //   for (var chat in smsModels) {
          //     box.add(chat);
          //     debugPrint("Saved to Hive: ${chat.name} - ${chat.message}");
          //   }
          //   debugPrint("📥 Loaded ${smsModels.length} SMS");
        }
        hiveConfigRepo.updateLastTimeAddChat(DateTime.now().toUtc());
      }
    } catch (e) {
      print("❌ Error loading SMS from Telephony: $e");
    }
  }

  Future<void> _checkDecryptingMessages() async {
    try {
      final allChats = hiveChatRepo.getAllChatFromHive();
      for (var chat in allChats) {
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
      print("❌ Error checking decrypting messages: $e");
    }
  }
}
