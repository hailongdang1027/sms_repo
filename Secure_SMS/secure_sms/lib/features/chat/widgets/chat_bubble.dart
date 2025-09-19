import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:secure_sms/common/global/global_para.dart';
import 'package:secure_sms/components/my_text.dart';
import 'package:secure_sms/components/svg_icon.dart';
import 'dart:math' as math;

class ChatBubble extends StatelessWidget {
  final String chatKey;
  final bool canAutoDelete;
  final String? text;
  final String time;
  final bool isMe;
  final String? audioDuration;

  const ChatBubble({
    super.key,
    required this.chatKey,
    required this.canAutoDelete,
    this.text,
    required this.time,
    this.isMe = false,
    this.audioDuration,
  });

  @override
  Widget build(BuildContext context) {
    final bubbleColor =
        isMe ? const Color(0xFF65a9e0) : const Color(0xFFEFEFEF);
    final align = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Row(
            mainAxisAlignment:
                isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (isMe) ...[
                // nếu là mình => icon bên trái
                _buildLeftOptions(context),
                const SizedBox(width: 0),
                _buildBubble(context),
              ] else ...[
                // nếu không phải mình => icon bên phải
                _buildBubble(context),
                const SizedBox(width: 0),
                _buildRightOptions(context),
              ]
            ]),
        Padding(
          padding: const EdgeInsets.only(right: 8, left: 8),
          child: Text(
            time,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  void _showChatOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MyText(
                  content: "Xoá tin nhắn", size: 18, weight: FontWeight.bold),
              const SizedBox(height: 16),
              ListTile(
                title: const Center(
                  child: Text("Xoá ngay"),
                ),
                onTap: () {
                  // delete message
                  hiveChatRepo.deleteChat(chatKey);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Center(
                  child: Text("15 phút"),
                ),
                onTap: () {
                  hiveChatRepo.setTimeDelete(chatKey,
                      DateTime.now().toUtc().add(const Duration(minutes: 15)));
                  // hiveChatRepo.printAllChats();
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Center(
                  child: Text("30 phút"),
                ),
                onTap: () {
                  hiveChatRepo.setTimeDelete(chatKey,
                      DateTime.now().toUtc().add(const Duration(minutes: 30)));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Center(
                  child: Text("1 giờ"),
                ),
                onTap: () {
                  hiveChatRepo.setTimeDelete(chatKey,
                      DateTime.now().toUtc().add(const Duration(hours: 1)));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Center(
                  child: Text("4 giờ"),
                ),
                onTap: () {
                  hiveChatRepo.setTimeDelete(chatKey,
                      DateTime.now().toUtc().add(const Duration(hours: 4)));
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: const Center(
                  child: Text("8 giờ"),
                ),
                onTap: () {
                  hiveChatRepo.setTimeDelete(chatKey,
                      DateTime.now().toUtc().add(const Duration(hours: 8)));
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBubble(BuildContext context) {
    final bubbleColor =
        isMe ? const Color(0xFF65a9e0) : const Color(0xFFEFEFEF);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.7,
      ),
      decoration: BoxDecoration(
        color: bubbleColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isMe ? 20 : 0),
          bottomRight: Radius.circular(isMe ? 0 : 20),
        ),
      ),
      child: MyText(
        content: text ?? "",
        color: isMe ? Colors.white : Colors.black87,
        size: 15,
      ),
    );
  }

  Widget _buildRightOptions(BuildContext context) {
    return IconButton(
      onPressed: () => _showChatOptions(context),
      icon: Row(
        children: [
          if (canAutoDelete == true)
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: SvgIcon(
                icon: "time",
                size: 18,
                color: Colors.grey,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 0),
            child: Transform.rotate(
              angle: math.pi / 2,
              child: const SvgIcon(
                icon: "3dots",
                size: 18,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftOptions(BuildContext context) {
    return IconButton(
      onPressed: () => _showChatOptions(context),
      icon: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 0),
            child: Transform.rotate(
              angle: math.pi / 2,
              child: const SvgIcon(
                icon: "3dots",
                size: 18,
                color: Colors.grey,
              ),
            ),
          ),
          if (canAutoDelete == true)
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: SvgIcon(
                icon: "time",
                size: 18,
                color: Colors.grey,
              ),
            ),
        ],
      ),
    );
  }
}
