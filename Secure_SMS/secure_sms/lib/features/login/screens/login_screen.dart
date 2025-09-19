import 'package:flutter/material.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/features/signup/screens/signup_screen.dart';

import '../../../components/my_toast.dart';
import '../../home/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool showOtp = false;
  String userName = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // get user
    var user = hiveUserRepo.getUser();
    if (user != null) {
      phoneController.text = user.msisdn;
      // setState(() {
      //   userName = user.msisdn;
      //   phoneController
      // });
    } else {
      userName = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Text(
                "SS07",
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue),
                textAlign: TextAlign.center,
              ),
              const Text(
                "Đăng nhập",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Chào mừng bạn đến với Secure SMS. Vui lòng nhập số điện thoại của bạn để tiếp tục.",
                style: TextStyle(fontSize: 14, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Phone input
              if (!showOtp)
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  autofocus: true,
                  decoration: InputDecoration(
                    // prefixText: "+84 ",
                    labelText: "Sô điện thoại",
                    hintText: "Nhập số điện thoại của bạn",
                    prefixIcon: const Icon(Icons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

              // OTP input
              if (showOtp)
                TextField(
                  controller: otpController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Nhập mật khẩu",
                    hintText: "Nhập mật khẩu của bạn",
                    prefixIcon: const Icon(Icons.lock),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (!showOtp) {
                    // giả lập gửi OTP
                    setState(() => showOtp = true);
                    // set pointer to otpController
                    FocusScope.of(context).requestFocus(FocusNode());
                  } else {
                    // giả lập xác thực thành công
                    // kiểm tra xem số điện thoại và OTP có hợp lệ không
                    final phone = phoneController.text.trim();
                    final otp = otpController.text.trim();
                    if (phone.isEmpty || otp.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Vui lòng nhập đầy đủ thông tin"),
                        ),
                      );
                      showMyToast(
                        "Vui lòng nhập đầy đủ thông tin",
                        backgroundColor: Colors.red,
                      );
                    }
                    var user =
                        hiveUserRepo.getUserByUserAndPassword(phone, otp);
                    if (user == null) {
                      // check has user in hive
                      var existedUser = hiveUserRepo.getUser();
                      if (existedUser == null) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignupScreen(),
                          ),
                        );
                        showSnackbar(
                          context,
                          "Bạn chưa có tài khoản. Vui lòng tạo tài khoản trước khi đăng nhập.",
                        );
                        return;
                      }

                      int wrongTimeLogin = hiveUserRepo.getWrongLoginCount();
                      if (wrongTimeLogin >= 5) {
                        // remove all hive chat data
                        hiveChatRepo.clearAll();
                        hiveUserRepo.clearAll();
                        hivePartnerRepo.clearAll();
                        showSnackbar(
                          context,
                          "Bạn đã nhập sai quá 5 lần. Toàn bộ tin nhắn mã hoá đã bị xoá. Bạn cần tạo lại tài khoản để tiếp tục sử dụng ứng dụng.",
                        );
                      } else {
                        showSnackbar(
                          context,
                          "Số điện thoại hoặc mật khẩu không đúng. Bạn còn ${5 - hiveUserRepo.getWrongLoginCount()} lần thử nữa trước khi toàn bộ tin nhắn bị xoá.",
                        );
                        // update hive user
                        hiveUserRepo.incrementWrongLoginCount();
                      }
                      return;
                    }

                    hiveUserRepo.resetWrongLoginCount();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                    );
                  }
                },
                child: Text(showOtp ? "Đăng nhập" : "Tiếp tục"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
