// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'logbook_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LogbookModelAdapter extends TypeAdapter<LogbookModel> {
  @override
  final int typeId = 0;

  @override
  LogbookModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LogbookModel(
      id: fields[0] as String?,
      date: fields[1] as String,
      tyreStatus: fields[2] as String,
      imagePath: fields[3] as String,
      authorId: fields[4] as String,
      teamId: fields[5] as String,
      isPublic: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LogbookModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.tyreStatus)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.authorId)
      ..writeByte(5)
      ..write(obj.teamId)
      ..writeByte(6)
      ..write(obj.isPublic);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LogbookModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
