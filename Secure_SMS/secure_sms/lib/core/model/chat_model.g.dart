// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChatModelAdapter extends TypeAdapter<ChatModel> {
  @override
  final int typeId = 0;

  @override
  ChatModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChatModel(
      name: fields[0] as String,
      msisdn: fields[1] as String,
      message: fields[2] as String,
      time: fields[3] as DateTime,
      isMine: fields[4] as bool,
      messageDecrypt: fields[5] as String?,
      messageEncrypt: fields[6] as String?,
      timeDelete: fields[7] as DateTime?,
      isDecrypted: fields[8] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, ChatModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.msisdn)
      ..writeByte(2)
      ..write(obj.message)
      ..writeByte(3)
      ..write(obj.time)
      ..writeByte(4)
      ..write(obj.isMine)
      ..writeByte(5)
      ..write(obj.messageDecrypt)
      ..writeByte(6)
      ..write(obj.messageEncrypt)
      ..writeByte(7)
      ..write(obj.timeDelete)
      ..writeByte(8)
      ..write(obj.isDecrypted);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChatModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
