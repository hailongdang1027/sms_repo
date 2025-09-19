import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/features/chat/screens/chat_screen.dart';

import '../../../components/my_drawer.dart';
import '../../../components/my_navigator.dart';
import '../../../components/my_toast.dart';
import '../../../core/model/chat_model.dart';
import '../../contact/screens/contact_screen.dart';
import '../providers/chat_provider.dart';
import '../providers/sms_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // update last time login
    hiveUserRepo.updateLastLoginTime();
    // hiveChatRepo.deleteOldChats();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final allAsync = ref.watch(allChatStreamProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('SS07'),
        actions: const [
          // Padding(
          //   padding: EdgeInsets.all(8.0),
          //   child: IconButton(
          //       onPressed: () {
          //         // show dialog to change password
          //         showMyDialog(context);
          //       },
          //       icon: Icon(Icons.search)),
          // )
        ],
      ),
      drawer: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: const Color(0xff1d2733),
        ),
        child: MyNavigator(
          onChangePassClick: () {
            // Đóng Drawer trước
            Navigator.of(context).pop();

            // Sau đó show popup
            Future.delayed(const Duration(milliseconds: 200), () {
              showMyDialog(context);
            });
          },
        ),
      ),
      body: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: allAsync.when(
            data: (map) {
              if (map.isEmpty) {
                return const Center(child: Text("Không có tin nhắn"));
              }
              return ListView(
                children: map.entries.map((e) {
                  return MyDrawer(
                    chatModel: e.value.isNotEmpty
                        ? e.value.last
                        : ChatModel(
                            name: e.key,
                            message: "Không có tin nhắn",
                            time: DateTime.now(),
                            msisdn: e.key,
                            isMine: false,
                          ),
                    onClick: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ChatScreen(
                                  msisdn: e.key,
                                )),
                      );
                    },
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, st) => Center(child: Text("Error: $err")),
          )),
      floatingActionButton: FloatingActionButton(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        backgroundColor: const Color(0xFF65a9e0),
        onPressed: () {
          // show contact screen to select a contact
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ContactScreen(),
            ),
          );
        },
        child: const Icon(Icons.create, color: Colors.white),
      ),
    );
  }

  void showMyDialog(BuildContext context) {
    final TextEditingController oldPassController = TextEditingController();
    final TextEditingController newPassController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // cho phép mở rộng khi bàn phím hiện
      // useSafeArea: true, // 👉 thêm cái này
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            // 👉 thêm cái này
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Đổi mật khẩu",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: oldPassController,
                  autofocus: true,
                  obscureText: true, // ẩn mật khẩu
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    labelText: 'Mật khẩu cũ',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: newPassController,
                  obscureText: true, // ẩn mật khẩu
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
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
                      onPressed: () {
                        final oldPass = oldPassController.text.trim();
                        final newPass = newPassController.text.trim();

                        if (oldPass.isEmpty || newPass.isEmpty) {
                          showMyToast("Mật khẩu không được để trống",
                              backgroundColor: Colors.red,
                              gravity: ToastGravity.TOP);
                          return;
                        }

                        var user = hiveUserRepo.getUser();
                        if (user == null) {
                          showMyToast("Không tìm thấy người dùng",
                              backgroundColor: Colors.red,
                              gravity: ToastGravity.TOP);
                          return;
                        }

                        if (user.password != oldPass) {
                          showMyToast("Mật khẩu cũ không đúng",
                              backgroundColor: Colors.red,
                              gravity: ToastGravity.TOP);
                          return;
                        }

                        // Cập nhật mật khẩu mới
                        hiveUserRepo.updatePassword(newPass);
                        Navigator.of(ctx).pop();
                        showMyToast("Đã lưu mật khẩu thành công",
                            gravity: ToastGravity.TOP);
                      },
                      child: const Text("Đồng ý"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
