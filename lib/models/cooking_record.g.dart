// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooking_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CookingRecordAdapter extends TypeAdapter<CookingRecord> {
  @override
  final int typeId = 5;

  @override
  CookingRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CookingRecord(
      id: fields[0] as String,
      cookedAt: fields[1] as DateTime,
      actualTime: fields[2] as int?,
      notes: fields[3] as String?,
      createdAt: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, CookingRecord obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.cookedAt)
      ..writeByte(2)
      ..write(obj.actualTime)
      ..writeByte(3)
      ..write(obj.notes)
      ..writeByte(4)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CookingRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
