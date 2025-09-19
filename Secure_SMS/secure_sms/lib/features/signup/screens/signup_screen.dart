import 'package:flutter/material.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/core/model/user_model.dart';

import '../../home/screens/home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool showOtp = false;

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
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
              const Text(
                "Tạo tài khoản",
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
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  autofocus: true,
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
                  } else {
                    // giả lập xác thực thành công
                    final phone = phoneController.text.trim();
                    final otp = otpController.text.trim();
                    if (phone.isEmpty || otp.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Vui lòng nhập đầy đủ thông tin"),
                        ),
                      );
                    }
                    // save to user hive
                    hiveUserRepo.addUser(
                        phoneController.text.trim(),
                        UserModel(
                            msisdn: phone,
                            password: otp,
                            isFirstTime: true,
                            lastLoginTime: DateTime.now().toUtc(),
                            wrongTime: 0));
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                    );
                  }
                },
                child: Text(showOtp ? "Đăng ký" : "Tiếp tục"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
