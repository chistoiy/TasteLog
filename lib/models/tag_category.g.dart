// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_category.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TagCategoryItemAdapter extends TypeAdapter<TagCategoryItem> {
  @override
  final int typeId = 6;

  @override
  TagCategoryItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TagCategoryItem(
      id: fields[0] as String,
      name: fields[1] as String,
      sortOrder: fields[2] as int?,
      createdAt: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TagCategoryItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.sortOrder)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TagCategoryItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
