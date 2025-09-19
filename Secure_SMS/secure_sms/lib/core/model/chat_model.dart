import 'package:hive/hive.dart';

part 'chat_model.g.dart';

@HiveType(typeId: 0)
class ChatModel extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String msisdn;

  @HiveField(2)
  String message;

  @HiveField(3)
  final DateTime time;

  @HiveField(4)
  final bool isMine; // Default to false, can be set later if needed

  @HiveField(5)
  String? messageDecrypt;

  @HiveField(6)
  String? messageEncrypt;

  @HiveField(7)
  DateTime? timeDelete; // Optional field for deletion time

  @HiveField(8)
  bool? isDecrypted = false; // Optional field for decryption status

  ChatModel({
    required this.name,
    required this.msisdn,
    required this.message,
    required this.time,
    required this.isMine,
    this.messageDecrypt,
    this.messageEncrypt,
    this.timeDelete,
    this.isDecrypted,
  });
}
