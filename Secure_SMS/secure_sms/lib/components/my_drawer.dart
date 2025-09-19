import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:secure_sms/core/model/chat_model.dart';

import '../common/global/global_para.dart';
import '../core/logic/logic_utils.dart';

class MyDrawer extends StatelessWidget {
  final ChatModel chatModel;
  final ActionClick? onClick;

  const MyDrawer({super.key, required this.chatModel, required this.onClick});

  @override
  Widget build(BuildContext context) {
    return  ListTile(
      leading: const CircleAvatar(
        radius: 22,
        backgroundImage: AssetImage("assets/images/no_user.jpg"),
      ),
      onTap: onClick,
      title: Row(
        children: [
          Text(
            chatModel.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.verified, color: Colors.blue, size: 18),
        ],
      ),
      subtitle: Text(
        chatModel.message,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            formatTelegramTimeByDateTime(chatModel.time),
            // Format time to HH:MM
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 6),
          // chatModel.messNum != null
          //     ? Container(
          //         padding:
          //             const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          //         decoration: BoxDecoration(
          //           color: Colors.grey[300],
          //           borderRadius: BorderRadius.circular(12),
          //         ),
          //         child: Text(
          //           '${chatModel.messNum}',
          //           style: const TextStyle(
          //             fontSize: 12,
          //             fontWeight: FontWeight.bold,
          //           ),
          //         ),
          //       )
          //     : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
