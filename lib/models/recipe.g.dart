// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecipeTimerHintAdapter extends TypeAdapter<RecipeTimerHint> {
  @override
  final int typeId = 2;

  @override
  RecipeTimerHint read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecipeTimerHint(
      step: fields[0] as String,
      minutes: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, RecipeTimerHint obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.step)
      ..writeByte(1)
      ..write(obj.minutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeTimerHintAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StepImageAdapter extends TypeAdapter<StepImage> {
  @override
  final int typeId = 7;

  @override
  StepImage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StepImage(
      stepIndex: fields[0] as int,
      imagePath: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, StepImage obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.stepIndex)
      ..writeByte(1)
      ..write(obj.imagePath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StepImageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RecipeAdapter extends TypeAdapter<Recipe> {
  @override
  final int typeId = 0;

  @override
  Recipe read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Recipe(
      id: fields[0] as String,
      name: fields[1] as String,
      status: fields[2] as RecipeStatus,
      date: fields[3] as DateTime?,
      images: (fields[4] as List?)?.cast<String>(),
      ingredients: fields[5] as String?,
      steps: fields[6] as String?,
      notes: fields[7] as String?,
      tags: (fields[8] as List?)?.cast<String>(),
      difficulty: fields[9] as String?,
      timerHints: (fields[10] as List?)?.cast<RecipeTimerHint>(),
      createdAt: fields[11] as DateTime?,
      updatedAt: fields[12] as DateTime?,
      coverIndex: fields[13] as int,
      actualTime: fields[14] as int?,
      estimatedTime: fields[15] as int?,
      cookingRecords: (fields[16] as List?)?.cast<CookingRecord>(),
      stepImages: (fields[17] as List?)?.cast<StepImage>(),
    );
  }

  @override
  void write(BinaryWriter writer, Recipe obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.status)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.images)
      ..writeByte(5)
      ..write(obj.ingredients)
      ..writeByte(6)
      ..write(obj.steps)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.tags)
      ..writeByte(9)
      ..write(obj.difficulty)
      ..writeByte(10)
      ..write(obj.timerHints)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt)
      ..writeByte(13)
      ..write(obj.coverIndex)
      ..writeByte(14)
      ..write(obj.actualTime)
      ..writeByte(15)
      ..write(obj.estimatedTime)
      ..writeByte(16)
      ..write(obj.cookingRecords)
      ..writeByte(17)
      ..write(obj.stepImages);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RecipeStatusAdapter extends TypeAdapter<RecipeStatus> {
  @override
  final int typeId = 1;

  @override
  RecipeStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RecipeStatus.completed;
      case 1:
        return RecipeStatus.pending;
      default:
        return RecipeStatus.completed;
    }
  }

  @override
  void write(BinaryWriter writer, RecipeStatus obj) {
    switch (obj) {
      case RecipeStatus.completed:
        writer.writeByte(0);
        break;
      case RecipeStatus.pending:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
