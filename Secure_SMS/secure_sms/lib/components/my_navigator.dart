import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hive/hive.dart';
import 'package:secure_sms/features/login/screens/login_screen.dart';

import '../common/global/global_para.dart';
import '../core/model/user_model.dart';
import '../features/home/screens/home_screen.dart';
import 'my_text.dart';
import 'my_toast.dart';

class MyNavigator extends StatefulWidget {
  final ActionClick onChangePassClick;

  const MyNavigator({super.key, required this.onChangePassClick});

  @override
  _MyNavigatorState createState() => _MyNavigatorState();
}

class _MyNavigatorState extends State<MyNavigator> {
  var _icon = Icons.brightness_2;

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
          var user = hiveUserRepo.getUser();
          if (user == null) {
            return const Center(child: Text("User not found"));
          }
          return Drawer(
            child: ListView(
              children: <Widget>[
                UserAccountsDrawerHeader(
                  accountName: const MyText(
                    content: "Chào mừng!",
                    color: Colors.white,
                  ),
                  currentAccountPicture: const CircleAvatar(
                    backgroundImage: AssetImage('assets/images/no_user.jpg'),
                  ),
                  accountEmail: Text(
                    user.msisdn,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  otherAccountsPictures: [
                    IconButton(
                      icon: Icon(
                        _icon,
                        color: Colors.white,
                        size: 25,
                      ),
                      onPressed: () {
                        if (_icon == Icons.brightness_2) {
                          _icon = Icons.wb_sunny;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const HomeScreen()),
                          );
                        } else {
                          _icon = Icons.brightness_2;
                        }
                      },
                    ),
                  ],
                ),
                DrawerListTile(
                  iconData: Icons.password,
                  title: "Đổi mật khẩu",
                  onTilePressed: widget.onChangePassClick,
                ),
                const Divider(),
                DrawerListTile(
                  iconData: Icons.logout,
                  title: "Đăng xuất",
                  onTilePressed: () {
                    // to login screen
                    hiveUserRepo.resetLastLoginTime();
                    MaterialPageRoute route = MaterialPageRoute(
                        builder: (context) => const LoginScreen());
                    Navigator.pushAndRemoveUntil(
                      context,
                      route,
                      (Route<dynamic> route) => false,
                    );
                  },
                ),
              ],
            ),
          );
        });
  }
}

class DrawerListTile extends StatelessWidget {
  final IconData iconData;
  final String title;
  final VoidCallback onTilePressed;

  const DrawerListTile(
      {super.key,
      required this.iconData,
      required this.title,
      required this.onTilePressed});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTilePressed,
      dense: true,
      leading: Icon(iconData),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
        ),
      ),
    );
  }
}
